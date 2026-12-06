# server — Linux / Windows Server の構築・監視ラボ

[![Python check](https://github.com/ns7jp/server/actions/workflows/python-check.yml/badge.svg)](https://github.com/ns7jp/server/actions/workflows/python-check.yml)
[![Full-stack Ansible E2E](https://github.com/ns7jp/server/actions/workflows/full-stack-e2e.yml/badge.svg)](https://github.com/ns7jp/server/actions/workflows/full-stack-e2e.yml)

<a id="3分で説明するなら"></a><a id="30-秒で説明するなら"></a>

**Linux サーバーの構築・運用監視・障害対応を目指し、「構築 → 動作確認 → 異常検知 → 切り分け → 復旧」を一通り手を動かして学ぶ個人インフララボです。**
Ubuntu / Docker Compose 上で監視対象アプリと Prometheus / Grafana / Loki / Alertmanager を動かし、並行して Windows Server（Active Directory / WSUS）の構築・運用も学習しています。

## 1 画面で読む：できること・まだできないこと・次にやること

| | 内容 |
| --- | --- |
| **できること（手元の VM で本人が操作、AI の手順案内あり）** | ① Ubuntu の初期構築（固定 IP・SSH 鍵認証・UFW・時刻同期）と設定ミスからの復旧　② Prometheus / Grafana / Alertmanager での監視と、停止 → 通知 → 復旧の一巡　③ Docker Compose 上のアプリ・Nginx の停止と復旧、「どこまで正常か」の切り分け |
| **Windows Server でやったこと（同上）** | AD の構築（必須 31 項目 PASS）・2 台目の DC と複製・System State 復元、WSUS の構築と過剰承認の原因調査 |
| **まだできていないこと** | AI を使わない独力での再現、本人が書いたコード、ユーザー・cron・ディスク等の日常業務とネットワーク切り分けの本人実習、WSUS の通し再試験（現在 `FAIL`）、AD 復元の修正手順（`-authsysvol`）の再試験、24 時間稼働、外部環境（VPS / AWS）・HTTPS・Slack 等の実通知 |
| **次にやること** | ① AD を AI なしで作り直す（[記録用紙](docs/evidence/2026-12-06-independent-rerun-ad-rebuild.md)）　② その AD で WSUS 通し再試験と AD 復元の再試験　③ VPS で 1 日だけ動かして削除する（[最小コース](docs/real-environment-validation-plan.md#最小コースvps-で-1-日だけ動かして削除する)）　④ Linux の日常業務・ネットワークの切り分け・自作スクリプトの[実習 3 本](docs/next-practice/README.md) |
| **面接で話せること** | [想定問答と資格計画](docs/interview-qa.md)（本人の回答が記録にあるものは原文で引用） |

## 構成と稼働画面

```mermaid
flowchart LR
    Browser["利用者のブラウザ"] -->|"127.0.0.1:8080"| Nginx["nginx：入口"]
    Nginx --> App["app：状態を返す"]
    Prometheus["Prometheus：数値を集めて保存"] -->|"定期取得"| App
    Prometheus -->|"定期取得"| Node["node-exporter：Linux の数値"]
    Grafana["Grafana：グラフ表示"] -->|"問い合わせ"| Prometheus
```

![手元の Hyper-V VM（lab-base01）で稼働確認した Grafana ダッシュボード](docs/evidence/screenshots/2026-09-08-lab-base01-monitoring/E07-dashboard-normal.png)

*手元の Hyper-V VM（Ubuntu）で 5 サービスを起動し、Prometheus / Grafana で監視値と収集状態を取得した画面（2026-09-08 実測）。*

<details>
<summary>監視対象アプリ（Server Monitor UI）の画面を見る</summary>

![Server Monitor Dashboard（Linux(WSL2) 上での実行画面、2026-08-18）](docs/screenshot.png)

</details>

Linux 上のサービスを Docker Compose で起動する構成です。ログ収集・通知・Ansible / Terraform 設計を含む[詳細な構成図](docs/architecture.md)と[技術の採用理由（ADR）](docs/design-decisions.md)も公開しています。

## 採用ご担当者向け：手元の VM で確認した代表 3 事例

以下の 3 本は、本人が手元の Hyper-V VM を操作し、操作時の原画像（SHA-256 付き）を残している代表記録です。AI の利用範囲は下部の[検証範囲・AI 利用](#ai-の利用について)にまとめています。

### 1. Linux 初期構築と SSH 設定不備からの復旧（Ubuntu）

空の VM から固定 IP・SSH 鍵認証・`sudo`・UFW・時刻同期・自動更新を手作業で構築しました。意図的に起こした SSH 設定不備に対し、構文検査（`sshd -t` の終了コード **255 → 0**）と設定復元を行い、鍵認証での再接続を確認しています。
→ [初期構築の記録（全 21 項目の判定と原画像 42 枚）](docs/evidence/2026-09-08-lab-base01-initial-build.md)

### 2. メトリクス監視と異常検知・ローカル通知（Prometheus / Grafana / Alertmanager）

Prometheus / Grafana でホストとアプリの監視値を取得し、アプリの手動停止・再開に伴う収集状態の遷移 **1 → 0 → 1** を確認しました（[数値監視の記録・原画像 10 枚](docs/evidence/2026-09-08-lab-base01-monitoring-practice.md)）。
さらに別の KVM 環境では、サービス停止 → ローカル受信器への **FIRING** 通知 → 手動復旧 → **RESOLVED** 通知までの一巡も確認しています（[監視・ローカル通知の記録](docs/evidence/2026-11-05-kvm-monitoring-notification.md)）。

### 3. 障害注入からの自動再起動確認（D-1 演習）

`app` / `nginx` 構成でアプリ異常終了後の自動再起動（再起動回数 **0 → 1**）、HTTP 200 復帰（スクリプト計測 2 秒）、およびその後の `healthy` 到達を確認しました。
→ [自動再起動の記録（原画像 4 枚）](docs/evidence/2026-09-08-lab-base01-d1-practice.md)

### トラブルシュートと学び（Linux / Windows Server）

実機演習で遭遇した **SSH 公開鍵の UTF-8 BOM / CR 混入**、**AD の GPO による設定上書き・復元時の `safeboot` 解除漏れと SYSVOL 欠損**、**WSUS の自動承認ルールによる 555 件過剰承認** について、仮説・原因・再発防止を [失敗から学んだ代表事例](docs/lessons-learned.md) にまとめています（修正後の実機再試験が残る項目は未完了のまま明記しています）。

- [AD の System State 復元とインシデント記録](docs/evidence/2026-09-02-ad-restore-drill.md)（修正手順 `-authsysvol` 付きの実機再試験は未実施）
- [WSUS の過剰承認（SIT-06 / SIT-04）原因調査](docs/evidence/2026-09-08-wsus-sit04-sit06-root-cause.md)（修正後の通し再試験は未完了・判定 `FAIL` のまま）

## ドキュメント

| 読みたいこと | 開く文書 |
| --- | --- |
| 経歴・応募条件を確認する | [採用ご担当者向けページ](https://github.com/ns7jp/ns7jp/blob/main/docs/overview-for-recruiters.md) |
| 実習の結果・原資料を確かめる | [実習一覧と検証範囲](docs/validation-summary.md)・[検証証跡台帳](docs/evidence/README.md) |
| 失敗と改善の過程を読む | [失敗から学んだ代表事例](docs/lessons-learned.md) |
| 技術選定の理由・構成を読む | [設計判断記録（ADR）](docs/design-decisions.md)・[詳細な構成図](docs/architecture.md) |
| 最初の実習を進める | [初心者向け学習ガイド](docs/beginner-learning-guide.md)・[学習計画](docs/learning-path.md) |
| 設計・手順書・教材を探す | [詳細一覧](docs/project-reference.md)・[構築キーワード集](docs/server-building-keywords.md)・[作業を閉じる運用キット](docs/work-completion/README.md) |

## 学習・動作確認に使う方へ

[初心者向け学習ガイド](docs/beginner-learning-guide.md)に沿い、専用 Linux 検証環境の `app` / `nginx` の 2 サービスから始めます。**見る → 動かす → 確認する → 壊して直す（計画停止・再開）→ 説明する** の順に進めます。

前提診断は **Linux の Bash** で実行します。環境の準備、起動・終了手順、[記録用紙](docs/evidence/templates/beginner-practice-record.md)はガイドを参照してください。

```bash
git clone https://github.com/ns7jp/server.git
cd server
bash scripts/learning/check-prerequisites.sh --minimal
```

<a id="ai-の利用について"></a>

## 検証範囲・AI 利用

このリポジトリでは、**「実装が存在すること」「CI / AI が検証したこと」「本人が実機で確認したこと」を混同しない**方針で記録を分けています。

- **AI の利用範囲**: 文書・コード・テスト生成および手元 VM 操作時の手順案内に AI を利用しています。AI が直接操作した記録は本人の操作経験に含めません（内訳：[支援の内訳](docs/project-reference.md#ai-の利用について)）。
- **本人の操作記録の前提**: 代表 3 事例を含む VM 実習は、AI の手順案内を受けて本人が操作・画面確認した個人学習です。業務経験や独力再現を示すものではありません。11 月の KVM 実習は原画像・生ログ未収録で、次回からは[採録チェックリスト](docs/evidence/templates/raw-capture-checklist.md)で保存します。
- **未完了項目**は上の「1 画面で読む」の表に集約しています。独力再現は[手引き](docs/independent-rerun-guide.md)、外部環境は[実測計画](docs/real-environment-validation-plan.md)に沿って進めます。
- 実施日・環境・判定ごとの境界は [実習一覧と確認範囲](docs/validation-summary.md)、今後の実行計画は [実測計画](docs/real-environment-validation-plan.md) にまとめています。

<details>
<summary>以前の README の節から探す</summary>

<a id="手元の-vm-で私が確認したこと"></a><a id="ai-が実行した新しいラボの検証2026-09-2728"></a>

本人操作・AI 実行の一覧は[実習一覧と検証範囲](docs/validation-summary.md)へ移しました。

<a id="実装したこと"></a><a id="ダッシュボード機能"></a><a id="構成管理ansible"></a><a id="クラウド配備aws--terraform"></a><a id="slo--エラーバジェット"></a><a id="復旧演習"></a><a id="変更管理"></a><a id="ログ集約"></a><a id="セキュアな初期値"></a><a id="ディレクトリ構成"></a><a id="対応-os"></a><a id="手を動かす演習b-シリーズ"></a><a id="現在の制約と次の拡張"></a><a id="まず読む文書"></a><a id="発展的な設計将来構想"></a>

各機能・構成・演習・制約は [詳細一覧](docs/project-reference.md)へ移しました。

<a id="docker-compose-で起動"></a><a id="アプリ単体で起動"></a><a id="テスト"></a>

起動と確認は [初心者向け学習ガイド](docs/beginner-learning-guide.md)、配備方法の比較は [詳細一覧](docs/project-reference.md)を参照してください。

</details>

## License

[MIT License](LICENSE)

## Author

島田則幸 (Noriyuki Shimada)
