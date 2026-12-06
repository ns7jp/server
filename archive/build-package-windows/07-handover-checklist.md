# 引き渡しチェックリスト

## 引き渡し判定

| 項目 | 状態 |
| --- | --- |
| 文書パック | 作成済み |
| フェーズ1: 新規構築 WIT-01 / 冪等性 WIT-02 | `NOT RUN`（対象host未指定） |
| フェーズ1: IIS site health WIT-04 | `NOT RUN` |
| フェーズ1: 対象host/管理端末の network WNW-01〜09（WIT-10） | `NOT RUN` |
| フェーズ1: サービス停止復旧演習 WIT-08（D-1相当） | `NOT RUN` |
| フェーズ1: backup restore WIT-09 | `NOT RUN` |
| フェーズ1: セキュリティ試験 WST-01〜06 | `NOT RUN` |
| フェーズ1: 構成commit相当の記録 / 設定rollback rehearsal | `NOT RUN`（対象host未指定。Windows対応Ansible role(`ansible/roles/common_windows`)はコードは存在するが実機実行実績ゼロ件のため[変更・ロールバック計画兼記録票](08-change-rollback-plan.md)の手動手順で実施） |
| フェーズ2: host metrics scrape WIT-03 | `BLOCKED`（Dockerホスト↔対象ネットワーク間の実L3到達性、およびwindows_exporter側Firewall許可(Dockerホストの実IP向け)が確立するまで解除不可。[試験仕様書・結果票](06-test-specification.md)参照） |
| フェーズ2: blackbox probe WIT-05 | `BLOCKED`（`prometheus.yml.j2`のprobe対象汎用化はコード実装済みだが、対象ホスト未構築に加え、WIT-03と同じDockerホスト↔対象ネットワーク間の実L3到達性が未確立のため） |
| フェーズ2: ログ集約 WIT-06 | `BLOCKED`（Windows側(`ansible/roles/common_windows`のAlloy導入タスク・設定テンプレート)・中央側(`compose.loki-push.yaml.example`+`deploy/nginx/loki-push.conf.example`)ともコード追加済みだが実機Windows Server・実機Lokiへの実行実績はゼロ件で、WIT-03と同じ実L3到達性が未確立のため） |
| フェーズ2: alert通知 WIT-07 | `BLOCKED`（WIT-03が前提のためBLOCKED） |
| フェーズ2: 複数ターゲットscrape WIT-11 | `BLOCKED`（WIT-03解消後に有効） |
| 作業結果報告書 | 原本作成済み。対象ホストの報告は `NOT SET` |
| 必須試験完了（フェーズ1） | `NOT READY` |
| 必須試験完了（フェーズ2） | `BLOCKED`（[要件定義書](00-requirements.md)記載の「未実装」2点の解消が前提） |
| 受領 | `NOT SET` |

文書が存在するだけでは、未指定の引き渡し対象host（monitor-win-01に相当する実機）を受領可能と判定しません。[試験仕様書・結果票](06-test-specification.md)を対象hostで実施した日付付き結果票を確認してから更新します。

フェーズ2の行は、未実装2点が解消されるまで恒久的に `BLOCKED` です。前提が揃っていないことを理由に安易に `PASS` や `NOT RUN` へ書き換えないでください。`BLOCKED` のままであること自体は、フェーズ1（ホスト単体構築）の受領判定を妨げません。

## 構成と状態

- [ ] 対象ホスト（monitor-win-01）、環境名、Windows Serverのビルド番号（`winver` または `Get-ComputerInfo` の `OsBuildNumber`）を記録した
- [ ] [基本設計書](01-basic-design.md)の構成図と[パラメータシート](03-parameter-sheet.md)を実機値へ更新した
- [ ] フェーズ1の必須試験がすべて `PASS` した（フェーズ2は[試験仕様書・結果票](06-test-specification.md)の終了判定に従い `BLOCKED` のまま明記する）
- [ ] 未解決Issue、制約、残存リスク（「未実装」2点、windows_exporterサービスアカウントの最小権限化(WST-03)を含む）を説明した
- [ ] 監視対象（IIS検証用サイト、windows_exporterによるhost metrics）、閾値、通知先、対応時間帯を説明した（フェーズ2区間はBLOCKEDである旨を併記する）
- [ ] [作業結果・引き渡し報告書](11-work-result-report.md)を日付付きevidenceへ複製し、計画対実績と試験集計を記入した

## 運用

- [ ] サービス起動・停止・状態確認コマンド（windows_exporter、IIS(W3SVC)）を引き渡した
- [ ] [運用runbook索引](../../docs/runbooks/README.md)を確認した（Windows固有の手順は本パックの[構築手順書](05-build-procedure.md)を正本とする）
- [ ] サービス停止復旧演習（WIT-08、D-1相当）を実施し、RTOを記録した
- [ ] バックアップ日時（毎日03:30 Asia/Tokyo）、保持世代（14日）、復元手順（WIT-09）を確認した
- [ ] [変更・ロールバック計画兼記録票](08-change-rollback-plan.md)（一般ルールは[`archive/change-management.md`](../change-management.md)を正本とする）の流れを説明した

## 運用クイックリファレンス

詳細は各文書を正本とし、引き渡し時は実ホストで一度ずつ実行して出力を運用ログへ残します。Linux版のbashコマンドに相当する部分はPowerShellコマンドへ置き換えています。

| 目的 | コマンド / 正本 |
| --- | --- |
| サービス状態一括確認 | `Get-Service windows_exporter, W3SVC \| Format-Table -AutoSize` |
| 停止中サービス抽出 | `Get-Service \| Where-Object Status -ne 'Running'` |
| IIS site状態 | `Get-Website \| Select-Object Name, State, PhysicalPath`（WebAdministrationモジュール） |
| windows_exporter smoke test | `Invoke-WebRequest -Uri http://localhost:9182/metrics -UseBasicParsing \| Select-Object StatusCode` |
| Firewallプロファイル状態 | `Get-NetFirewallProfile \| Select-Object Name, Enabled, DefaultInboundAction` |
| Firewall許可ルール確認 | `Get-NetFirewallRule \| Where-Object Enabled -eq 'True' \| Select-Object DisplayName, Direction, Action` |
| WinRM listener確認 | `winrm enumerate winrm/config/listener` |
| 直近エラーログ（System） | `Get-WinEvent -LogName System -MaxEvents 20 \| Where-Object LevelDisplayName -eq 'Error'` |
| 直近エラーログ（Application/IIS） | `Get-WinEvent -LogName Application -MaxEvents 20 \| Where-Object LevelDisplayName -eq 'Error'` |
| バックアップ実行状況 | `Get-WBSummary`（Windows Server Backup） |
| バックアップ直近ジョブ確認 | `Get-WBJob -Previous 1` |
| バックアップTask Scheduler登録確認 | `Get-ScheduledTask -TaskName "*Backup*" \| Select-Object TaskName, State` |
| 構築手順 | [構築手順書](05-build-procedure.md) |
| 試験仕様・結果票 | [試験仕様書・結果票](06-test-specification.md) |
| runbook一覧 / 共通前提 | [運用runbook索引](../../docs/runbooks/README.md) |
| backup / restore一般ルール | [`archive/backup-restore.md`](../backup-restore.md) |
| 変更 / rollback | [変更・ロールバック計画兼記録票](08-change-rollback-plan.md) |
| network 調査 | [ネットワーク実機検証手順](09-network-validation-procedure.md) |

フェーズ2（中央監視統合）に属するコマンド（中央Prometheus/Grafana側の確認）は、既存Linux監視host側の運用に含まれるため[Linux版運用クイックリファレンス](../build-package/07-handover-checklist.md)を参照してください。本表はWindows Server単体（フェーズ1）で完結するコマンドのみを掲載しています。

## 連絡・エスカレーション記入欄

| 条件 | 一次対応 | エスカレーション先 / 期限 |
| --- | --- | --- |
| IISサイト停止 / health endpoint失敗 | 運用runbook索引に沿って一次切り分け | `NOT SET` |
| windows_exporterサービス停止（フェーズ2有効化後はalert相当） | サービス再起動、直近変更確認 | `NOT SET` |
| RDP一時許可の消し忘れ、Firewall許可事故 | 該当ルールを直ちに削除し記録 | `NOT SET` |
| 証明書秘密鍵・ローカルAdministratorパスワード等の漏えい | 外部公開を止め、秘密値を再発行 | `NOT SET` |
| host障害（VM / ハイパーバイザー障害） | スナップショット復元判断、RPOの確認 | `NOT SET` |
| 復旧見込みがRTO超過 | 状況、影響、次回報告時刻を共有 | `NOT SET` |

## セキュリティ

- [ ] 秘密値（WinRM証明書の秘密鍵、ローカルAdministratorパスワード等）そのものではなく、安全な受け渡し・再発行方法を共有した
- [ ] 不要な一時アカウント、テストデータ、Firewall許可（特にRDPの一時許可(WST-02)）を削除した
- [ ] WinRM、Firewall、公開port(WST-01, WST-04)を確認し、WinRM許可元が管理元CIDR限定で管理されていることを採録した
- [ ] windows_exporterサービスの実行アカウント(WST-03、現状LocalSystem)を記録し、最小権限化が残存課題であることを明記した
- [ ] 実ログとスクリーンショットからIP、account ID、秘密値をマスクした

## 定期作業

| 頻度 | 作業 | 記録先 |
| --- | --- | --- |
| 日次 | windows_exporter / IISサービス状態、Firewall許可ルール、直近エラーログ確認 | 運用ログ |
| 週次 | disk使用量増加、未処理alert（フェーズ2有効化後）、Windows Update適用状況 | 週次レビュー |
| 月次 | サービス停止復旧演習（WIT-08）、通知試験（フェーズ2有効化後） | drill記録 |
| 四半期 | バックアップ復元試験（WIT-09）、アクセス棚卸し（ローカルAdministrator / ドメイングループ） | 記録 |

## 受領記録

| 項目 | 値 |
| --- | --- |
| 引き渡し日時 | `NOT SET` |
| 引き渡し元 / 先 | `NOT SET` |
| 対象環境 | `NOT SET` |
| 対象フェーズ（フェーズ1のみ / フェーズ1+2） | `NOT SET` |
| 未解決事項 | `NOT SET` |
| 関連 Issue / PR | `NOT SET` |
| 対象ホストのビルド番号（`OsBuildNumber`） | `NOT SET` |
| windows_exporter バージョン / SHA256 | `NOT SET` |
| 中央inventory適用commit SHA（フェーズ2有効化時、`app_node_exporter_targets` 追記分） | `NOT SET` |
| 試験結果票 | `NOT SET` |
| network 結果票 | `NOT SET` |
| 変更 / rollback 記録 | `NOT SET` |
| 作業結果報告書 | `NOT SET` |
| 秘密値受け渡し完了（値は記載しない） | `NOT SET` |
