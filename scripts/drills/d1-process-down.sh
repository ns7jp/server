#!/usr/bin/env bash
# D-1: プロセスダウン → 自動復旧演習
#
# 指定したサービスのコンテナを SIGKILL し、`/healthz` 200 が復活するまでの
# 所要時間を計測する。月次演習の自動ランナー。
#
# 使い方:
#   scripts/drills/d1-process-down.sh [--service app] [--healthz URL] [--timeout 300]
#                                      [--project-dir /opt/server-monitor]
#
# 出力:
#   人間向けサマリーを stdout、機械可読 JSON を最終行に "RESULT_JSON=" で出力。
#   Slack 演習チャンネルへのコピペとログ作成の双方に使える。

set -euo pipefail

SERVICE="app"
HEALTHZ_URL="http://127.0.0.1:8080/healthz"
TIMEOUT_SECONDS=300
PROJECT_DIR="."

usage() {
  cat <<EOF
Usage: $0 [--service SERVICE] [--healthz URL] [--timeout SECONDS] [--project-dir DIR]

  --service   compose サービス名 (default: app)
  --healthz   復旧判定用の URL (default: http://127.0.0.1:8080/healthz)
  --timeout   復旧待ち上限秒 (default: 300)
  --project-dir  compose.yaml がある directory (default: current directory)
  --help      このヘルプ
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --service)  SERVICE="$2"; shift 2 ;;
    --healthz)  HEALTHZ_URL="$2"; shift 2 ;;
    --timeout)  TIMEOUT_SECONDS="$2"; shift 2 ;;
    --project-dir) PROJECT_DIR="$2"; shift 2 ;;
    --help|-h)  usage; exit 0 ;;
    *) echo "unknown arg: $1" >&2; usage; exit 1 ;;
  esac
done

log() {
  printf '[%s] %s\n' "$(date -u '+%Y-%m-%dT%H:%M:%SZ')" "$*"
}

require_cmd() {
  command -v "$1" >/dev/null 2>&1 || { echo "missing command: $1" >&2; exit 1; }
}

require_cmd docker
require_cmd curl
require_cmd sudo

health_ok() {
  local status
  status=$(curl -sS -o /dev/null --max-time "$1" -w '%{http_code}' "$HEALTHZ_URL") || return 1
  [[ "$status" == "200" ]]
}

# Reject ambiguous targets and invalid Docker observations before sending a signal.
valid_count() { [[ "$1" =~ ^[0-9]{1,9}$ ]]; }
[[ "$TIMEOUT_SECONDS" =~ ^[1-9][0-9]{0,8}$ ]] || { echo "invalid timeout" >&2; exit 2; }

# docker compose v2 plugin を想定（v1 docker-compose も後方互換）
if docker compose version >/dev/null 2>&1; then
  COMPOSE=(docker compose --project-directory "$PROJECT_DIR")
elif command -v docker-compose >/dev/null 2>&1; then
  COMPOSE=(docker-compose --project-directory "$PROJECT_DIR")
else
  echo "docker compose plugin が見つからない" >&2
  exit 1
fi

log "サービス: $SERVICE  healthz: $HEALTHZ_URL  timeout: ${TIMEOUT_SECONDS}s"

# 0. 事前確認: サービスが稼働しており healthz が 200 を返すこと
log "事前確認: ${HEALTHZ_URL}"
if ! health_ok 5; then
  log "事前確認 NG: ${HEALTHZ_URL} が 200 を返さない。compose を起動してから再実行する。"
  exit 2
fi

CID=$("${COMPOSE[@]}" ps -q "$SERVICE")
if [[ -z "$CID" || "$CID" == *$'\n'* ]]; then
  echo "コンテナが見つからない: ${SERVICE}" >&2
  exit 2
fi

restart_count() {
  docker inspect -f '{{.RestartCount}}' "$CID"
}

BEFORE_RESTART=$(restart_count)
valid_count "$BEFORE_RESTART" || { echo "invalid restart count" >&2; exit 2; }
AFTER_RESTART="$BEFORE_RESTART"

recovery_proven() {
  local current_cid running
  current_cid=$("${COMPOSE[@]}" ps -q "$SERVICE") || return 1
  [[ "$current_cid" == "$CID" ]] || return 1
  AFTER_RESTART=$(restart_count) || return 1
  valid_count "$AFTER_RESTART" || return 1
  running=$(docker inspect -f '{{.State.Running}}' "$CID") || return 1
  [[ "$running" == "true" ]] && (( 10#$AFTER_RESTART > 10#$BEFORE_RESTART ))
}
log "事前 restart_count(${SERVICE})=${BEFORE_RESTART}"

# 1. 障害発生: コンテナ内部の PID 1 を、ホスト側の名前空間から直接 kill する。
#
# `docker compose kill` / `docker kill` は Docker Engine の kill API を経由するため
# 実際にプロセスは死ぬが、デーモン内部で「手動停止」フラグが立ち、unless-stopped に
# よる自動復旧が無効化されてしまう（Docker の仕様。再起動ポリシーは「明示的に
# stop/kill された」場合と「予期せず落ちた」場合を区別しており、Engine の kill/stop
# API を通ったものはすべて前者として扱われる）。
# 代わりに `docker exec <container> kill -9 1` のように PID 名前空間の内側から送っても、
# カーネルが「同一名前空間内から init(PID 1) へ送られた、ハンドラ未設定のシグナル」を
# 黙って破棄するため、そもそも届かない（man 7 pid_namespaces）。
# 両方を回避するため、コンテナプロセスのホスト側 PID に対して直接 kill(1) を実行する。
HOST_PID=$(docker inspect -f '{{.State.Pid}}' "$CID")
if ! [[ "$HOST_PID" =~ ^[0-9]{1,9}$ ]] || (( 10#$HOST_PID <= 1 )); then
  echo "invalid or unsafe host PID" >&2
  exit 2
fi
KILL_TS_EPOCH=$(date -u +%s)
log "障害発生: kill -9 ${HOST_PID} (${SERVICE} のホスト側 PID)"
sudo kill -9 "$HOST_PID"

# 2. 復旧待ち
ATTEMPT=0
SUCCESS=0
RECOVER_TS_EPOCH=0
while :; do
  ATTEMPT=$((ATTEMPT + 1))
  if health_ok 3 2>/dev/null && recovery_proven 2>/dev/null; then
    SUCCESS=1
    RECOVER_TS_EPOCH=$(date -u +%s)
    break
  fi
  NOW_EPOCH=$(date -u +%s)
  ELAPSED=$((NOW_EPOCH - KILL_TS_EPOCH))
  if [[ "$ELAPSED" -ge "$TIMEOUT_SECONDS" ]]; then
    log "タイムアウト: ${TIMEOUT_SECONDS} 秒以内に復旧しなかった"
    break
  fi
  if (( ATTEMPT % 5 == 0 )); then
    log "復旧待ち... ${ELAPSED}s 経過 (attempts=${ATTEMPT})"
  fi
  sleep 1
done

# 3. 計測結果
if [[ "$SUCCESS" -eq 1 ]]; then
  RECOVER_SECONDS=$((RECOVER_TS_EPOCH - KILL_TS_EPOCH))
  log "復旧完了: ${RECOVER_SECONDS} 秒"
else
  RECOVER_SECONDS=-1
fi

# 4. ポストチェック: restart count とコンテナ状態
RECOVERY_PROVEN=0
if recovery_proven 2>/dev/null; then RECOVERY_PROVEN=1; fi
log "事後 restart_count(${SERVICE})=${AFTER_RESTART}"

# 5. 評価
RTO_TARGET=300   # 設計書: RTO 5 分以内
if [[ "$SUCCESS" -eq 1 && "$RECOVERY_PROVEN" -eq 1 && "$RECOVER_SECONDS" -ge 0 && "$RECOVER_SECONDS" -le "$RTO_TARGET" ]]; then
  VERDICT="PASS"
else
  VERDICT="FAIL"
fi

# 6. サマリー
KILL_TS_ISO=$(date -u -d "@$KILL_TS_EPOCH" '+%Y-%m-%dT%H:%M:%SZ' 2>/dev/null \
  || date -u -r "$KILL_TS_EPOCH" '+%Y-%m-%dT%H:%M:%SZ')
RECOVER_TS_ISO="n/a"
if [[ "$RECOVER_TS_EPOCH" -gt 0 ]]; then
  RECOVER_TS_ISO=$(date -u -d "@$RECOVER_TS_EPOCH" '+%Y-%m-%dT%H:%M:%SZ' 2>/dev/null \
    || date -u -r "$RECOVER_TS_EPOCH" '+%Y-%m-%dT%H:%M:%SZ')
fi

cat <<SUMMARY

================ D-1 drill summary ================
service           : $SERVICE
healthz           : $HEALTHZ_URL
kill_at           : $KILL_TS_ISO
recover_at        : $RECOVER_TS_ISO
recover_seconds   : $RECOVER_SECONDS
rto_target_seconds: $RTO_TARGET
restart_count     : $BEFORE_RESTART -> $AFTER_RESTART
recovery_proven   : $RECOVERY_PROVEN (same container, running, restart count increased)
verdict           : $VERDICT
===================================================

次の手順:
1. このサマリーを Slack 演習チャンネルに貼る (archive/incident-comms.md)
2. docs/drill-template.md をコピーして docs/drills/logs/$(date -u +%Y-%m-%d)-D-1.md を作る
3. 発見事項と改善アクションを記入して PR

SUMMARY

printf 'RESULT_JSON={"service":"%s","verdict":"%s","recover_seconds":%s,"rto_target_seconds":%s,"restart_count_before":"%s","restart_count_after":"%s","kill_at":"%s","recover_at":"%s"}\n' \
  "$SERVICE" "$VERDICT" "$RECOVER_SECONDS" "$RTO_TARGET" "$BEFORE_RESTART" "$AFTER_RESTART" "$KILL_TS_ISO" "$RECOVER_TS_ISO"

[[ "$VERDICT" == "PASS" ]]
