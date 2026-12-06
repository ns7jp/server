# バックアップ・復旧設計

## 対象データ

| 対象 | 永続化方法 | バックアップ要否 |
| --- | --- | --- |
| アプリコード、Nginx、監視ルール、Grafana dashboard、Loki / Grafana Alloy 設定 | Git リポジトリ | GitHub を正として復元 |
| Prometheus 履歴 | `prometheus_data` volume、既定35日保持 | 学習環境では任意。本番相当では必要 |
| Loki 履歴 | `loki_data` volume、既定30日保持 | 学習環境では任意。インシデント記録を保全する場合は対象 |
| Alloy 読み込み位置 | `alloy_data` volume の positions data | 復元不要（喪失時は古いログを再送し重複が出るが運用継続可） |
| Grafana 設定 | dashboard / datasource はプロビジョニング | 手動変更を禁止すれば volume 復元不要 |
| 資格情報、Slack Webhook | `deploy/secrets/*.txt` または OS の秘密管理 | Git 外の安全な保管先へバックアップ |

## Ansible標準backup

`backup` roleが導入する`server-monitor-backup.service`は、Prometheus / Grafana / Lokiを
短時間停止して3 volumesを取得し、成功・失敗にかかわらずtrapで再開する。archiveは
一時directoryへ生成し、`SHA256SUMS`を作ってからtimestamp directoryへrenameする。

```bash
sudo systemctl start server-monitor-backup.service
sudo journalctl -u server-monitor-backup.service --no-pager
sudo find /var/backups/server-monitor -maxdepth 2 -type f
```

別名volumesへ破壊せずにrestore testする例:

```bash
sudo bash scripts/ops/restore-volumes.sh \
  --backup-dir /var/backups/server-monitor/<UTC_TIMESTAMP> \
  --target-project server-monitor-restore-test
```

既存target volumeがある場合は既定で停止する。`--force`は対象servicesを停止し、
置換対象volume名を再確認したdisaster recovery時だけ使う。一気通貫の自動実測は
[Full-stack E2E](e2e-validation.md)を参照。

> **実測（2026-08-22）:** 使い捨てUbuntu 24.04 runnerで3 volumeのbackup、
> SHA-256検証、別名volumeへのrestore、marker一致までPASSしました
> （[Full-stack E2E証跡](../docs/evidence/2026-08-22-full-stack-e2e.md)）。これは同一runner内の
> volume restore試験であり、別hostへ復元するD-2やAWS snapshot復元の実績ではありません。

## 手動バックアップ例

検証環境で履歴を残す必要がある場合は、サービス停止時間を確保した上で volume をアーカイブする。

```bash
docker compose stop prometheus grafana loki
docker run --rm -v server-monitor-lab_prometheus_data:/data -v "$PWD/backup:/backup" alpine \
  tar czf /backup/prometheus-data.tgz -C /data .
docker run --rm -v server-monitor-lab_grafana_data:/data -v "$PWD/backup:/backup" alpine \
  tar czf /backup/grafana-data.tgz -C /data .
docker run --rm -v server-monitor-lab_loki_data:/data -v "$PWD/backup:/backup" alpine \
  tar czf /backup/loki-data.tgz -C /data .
docker compose start prometheus grafana loki
```

秘密値は別の秘密管理先に保存し、バックアップアーカイブや Git へ混入させない。

## 復旧試験

1. 新しい Linux ホストへリポジトリを取得する。
2. 秘密管理先から `deploy/secrets/*.txt` を復元し、親 directory は `chmod 700 deploy/secrets`、file は `chmod 644 deploy/secrets/*.txt` を設定する（file が `600` だとコンテナ内の別 UID から読めず起動しないコンテナがある。実機で確認済み）。
3. 必要な volume を作り、バックアップを展開する。
4. `docker compose up -d --build` を実行する。
5. `/healthz`、Prometheus targets、Grafana dashboard、Alertmanager の順に確認する。

## 復旧目標

このラボでの目標は、設定が Git に存在し秘密値を復元できる前提で、監視 UI と収集を60分以内に再構築できることである。履歴喪失を許容しない業務要件では、外部ストレージまたはリモート write を別途設計する。

## RTO / RPO 目標

| 障害種別 | RTO | RPO | 関連ランブック / 演習 |
| --- | --- | --- | --- |
| プロセスダウン | 5 分 | 0 | [docs/drills/D-1-process-down.md](../docs/drills/D-1-process-down.md) |
| ホスト障害（OS 起動不能） | 60 分 | 24 時間 | [復元ランブック](roadmap/restore-from-snapshot.md) / [D-2 演習シナリオ](roadmap/D-2-host-failure.md)（いずれも AWS staging 環境待ち） |
| AZ 障害（v2.x 以降の冗長化前提）| 15 分 | 0 | （未演習）|
| リージョン障害 | 24 時間 | 24 時間 | （未演習・Terraform 別リージョン適用）|
| 操作ミスでデータ削除 | 30 分 | 24 時間 | （D-3 別 PR で追加予定）|

## 復旧演習

「バックアップではなく、リストアが運用できることが価値」。手順書だけでは
**いざというときに動かない** ため、定期的な演習で実証する。

| 演習 | 頻度 | 想定時間 | 環境 |
| --- | --- | --- | --- |
| D-1: プロセスダウン → 自動復旧 | 月次 | 15 分 | ローカル Docker / ephemeral runner |
| D-2: ホスト障害 → 別ホストに復元 | 四半期 | 2 時間 | AWS staging |

一覧は [docs/drills/README.md](../docs/drills/README.md)、テンプレートは
[docs/drill-template.md](../docs/drill-template.md)、Slack 周知例は
[archive/incident-comms.md](incident-comms.md) を参照。命名規則は
[archive/backup-naming.md](backup-naming.md) で統一する。

### D-1 自動ランナー

```bash
./scripts/drills/d1-process-down.sh
```

`app` コンテナを SIGKILL し、`restart: unless-stopped` による自動復旧までの時間を
計測する。Slack 演習チャンネルにそのまま貼れるサマリーと、機械可読 JSON を出力する。

### CI による日次バックアップ検証

`.github/workflows/backup-verify.yml` で以下を毎日 04:00 UTC に検証する。

| ジョブ | 内容 |
| --- | --- |
| `backup-script-syntax` | Ansible テンプレートをレンダリングし、`bash -n` + `shellcheck` |
| `backup-archive-smoke-test` | ダミー volume を作って tar 圧縮、展開可能性まで確認 |
| `cloud-snapshot-age` | （任意）AWS Backup の最新 recovery point の鮮度を OIDC 経由で確認 |

`cloud-snapshot-age` は GitHub Variable `ENABLE_AWS_BACKUP_VERIFY=true` と
GitHub Secret `AWS_BACKUP_VERIFY_ROLE_ARN` が設定された環境でのみ動く。

## 演習履歴

D-1 と同一runner内の3-volume restoreは実施済み。D-2 はまだ収録されていない
（下表の該当行は記録先の形式であり、実績値ではない）。
実施後は [検証証跡台帳](../docs/evidence/README.md) の記録ルールに従って追加する。

| 日付 | 演習 | RTO 実績 | 結果 | 記録 |
| --- | --- | --- | --- | --- |
| 2026-08-19 | D-1 | 13 秒（目標 5 分以内） | PASS | [docs/drills/logs/2026-08-19-D-1.md](../docs/drills/logs/2026-08-19-D-1.md) |
| 2026-08-22 | D-1（ephemeral runner） | 1 秒（目標 5 分以内） | PASS | [Full-stack E2E](../docs/evidence/2026-08-22-full-stack-e2e.md) |
| 2026-08-22 | 3-volume backup / restore（同一runner内） | RTO対象外 | PASS | [Full-stack E2E](../docs/evidence/2026-08-22-full-stack-e2e.md) |
| 未実施 | D-2 | 未測定 | 未実施 | `docs/drills/logs/YYYY-MM-DD-D-2.md` |
