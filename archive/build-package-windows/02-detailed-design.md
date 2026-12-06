# 詳細設計書

本書は[基本設計書](01-basic-design.md)を受けて、monitor-win-01(Windows Server 2022 Standard、Desktop Experience基準)側のコンポーネント構成・配備手順・アクセス制御・ログ監視・バックアップ/ロールバックを定義します。中央監視host(論理名 monitor-01)側の構成は変更しません。フェーズ1(ホスト単体構築)とフェーズ2(中央監視統合)の区分は[要件定義書](00-requirements.md)のとおりで、フェーズ2は「未実装」2点((1)Dockerホストと対象Windowsホスト間の実L3到達性・windows_exporter側Firewall許可が未確立、(2)`ansible/roles/common_windows`としてコードは追加済みだが実機Windows Serverへの実行実績がゼロ件)が解消するまで`BLOCKED`です。ログ集約経路(FR-05)はWindows側・中央側ともコード追加済みですが、実機Windows Server・実機Lokiへの実行実績はゼロ件で、`WIT-06`は上記(1)と同じ理由で`BLOCKED`のままです(詳細は本書「配備設計」5・7節、[要件定義書](00-requirements.md)参照)。

## コンポーネント設計

| コンポーネント | 実装 | 依存先 | 正常性確認 |
| --- | --- | --- | --- |
| IIS | Windows付属のWeb-Server機能(`Web-Common-Http`, `Web-Mgmt-Console`)。検証用サイトとhealth用エンドポイントを公開 | Windows Defender Firewall(80/443許可、内部/管理ネットワークのみ)、host OS | フェーズ1: health用エンドポイントが200(WIT-04) |
| windows_exporter | 署名付きMSI導入、Windowsサービス(既定LocalSystem)。`--collectors.enabled`でcpu, cs, logical_disk, net, os, service, system, iisを有効化 | Windows Defender Firewall(9182許可、中央Prometheus hostのIPのみ)、host OS | フェーズ1: `curl.exe http://localhost:9182/metrics`がローカルで200。フェーズ2: 中央Prometheus Targets画面で`up{job="linux-node", host="monitor-win-01"}=1`(WIT-03、`BLOCKED`: 実L3到達・windows_exporter側Firewall許可(Dockerホストの実IP向け)の確立まで) |
| Grafana Alloy for Windows | Windows側(`ansible/roles/common_windows`)の導入タスク(`tasks/log_collection.yml`)と設定テンプレート(`templates/config.windows.alloy.j2`、既存`compose.yaml`のAlloyと合わせv1.16.1系を基準にする想定)、中央側の`compose.loki-push.yaml.example`(opt-inオーバーレイ)+`deploy/nginx/loki-push.conf.example`(専用ポート・Bearer token認証・送信元IP許可リスト)は、いずれもコードとして追加済み。ただし実機Windows Server・実機Lokiへの実行実績はゼロ件で、バージョン・SHA256・ダウンロードURLは実機決定時に確認する`NOT SET`のまま | 中央Loki(専用の`loki-push-proxy`経由。認証・送信元IP許可は導入済み)、Windows Event Log、IISログファイル | Windows側・中央側ともコードは揃ったが実機実行実績ゼロ件。導入後はGrafanaでLogQL検索できること(WIT-06、現状`BLOCKED`: `WIT-03`と同じ実L3到達性の未確立が理由) |
| Windows Defender Firewall | `netsh advfirewall`または`New-NetFirewallRule`によるinbound rule管理。Default Inbound Block | host OS標準機能(追加依存なし) | フェーズ1: `Get-NetFirewallRule \| Where Enabled`で許可Portと送信元が設計と一致(WST-04) |
| WinRMリスナー | HTTPSリスナー+証明書(自己署名または内部CA)。Basic/Negotiateの平文相当は無効化 | 証明書ストア、Windows Defender Firewall(5986許可) | フェーズ1: `winrm enumerate winrm/config/listener`でHTTPSのみ、Basic無効を確認(WST-01) |
| 中央Prometheus | 既存Compose上のPrometheus(コード変更なし)。scrape対象は`ansible/roles/app/defaults/main.yml`の`app_node_exporter_targets`変数で管理 | `app_node_exporter_targets`変数、windows_exporter(9182到達にはDockerホスト↔対象ネットワーク間の実接続・Firewall許可が必要) | フェーズ2: `up{job="linux-node", host="monitor-win-01"}=1`(WIT-03、`BLOCKED`: 実L3到達・windows_exporter側Firewall許可(Dockerホストの実IP向け)の確立まで) |
| 中央Grafana | 既存provisioning(変更なし) | 中央Prometheus、中央Loki | 既存のまま`/api/health`が正常(Windows追加による変更なし) |
| 中央Alertmanager | 既存route/inhibit設定(変更なし) | 中央Prometheus | 既存のまま`/-/ready`が200(Windows追加による変更なし) |
| 中央Loki | 既存filesystem store(変更なし) | Alloy(Linux側は既存稼働、Windows側の導入タスクと中央側の`loki-push-proxy`はコード追加済みだが実機Windows Server・実機Lokiへの実行実績はゼロ件) | 既存のまま`/ready`が200。Windows側ログ検索はWIT-06、`BLOCKED`(実機未検証と、`WIT-03`と同じ実L3到達性の未確立が理由) |

## 配備設計

フェーズ1は、`ansible/roles/common_windows`としてAnsible role化はされているものの実機Windows Serverへの実行実績がゼロ件(Molecule等のCI検証も無し)のため、[構築手順書](05-build-procedure.md)のPowerShell手順による「済(手動)」が引き続き正本です。対象ホストの初回コンピューター名設定・WinRM HTTPSリスナー有効化は、WinRM経由のAnsibleでは接続できない新規VMに対する作業であるためこのroleでは自動化できず、コンソールからの手動作業が前提のままです(05-build-procedure.md 0〜2節)。系統A(ワークグループ)/系統B(ADドメイン参加)の差分は[基本設計書](01-basic-design.md)および[パラメータシート](03-parameter-sheet.md)を正本とし、本書では手順の位置づけのみ示します。

1. **OS初期設定(済・手動)**: コンピューター名(monitor-win-01相当)、timezone(Asia/Tokyo)、ローカルAdministratorの既定名からの変更、PowerShell 7.4系の追加導入、Windows Updateの設定を行います。系統Aはローカルアカウント運用、系統Bは既存ADドメインへの参加が前提です(ADドメイン自体の構築は対象外)。
2. **Firewall設定(済・手動)**: Windows Defender FirewallをDefault Inbound Blockで確認し、WinRM(5986/tcp、管理元CIDR限定)、IIS(80/443/tcp、内部/管理ネットワークのみ)、windows_exporter(9182/tcp、中央Prometheus hostのIPのみ)を個別に許可します。RDP(3389/tcp)は既定Disableのままとします。WinRM HTTPSリスナー用証明書もこの段階で作成・バインドします。
3. **IIS導入(済・手動)**: `Web-Common-Http`、`Web-Mgmt-Console`を含むWeb-Server機能を有効化し、検証用サイトとhealth用エンドポイントを構成します。
4. **windows_exporter導入(済・手動)**: GitHub Releasesの署名付きMSIをダウンロードし、公開SHA256とのハッシュ一致(WUT-03)を確認したうえでインストールします。バージョンは実機決定時に固定するため現時点では`NOT SET`です。`--collectors.enabled`にcpu, cs, logical_disk, net, os, service, system, iisを指定し、サービスが起動することを確認します(既定LocalSystem、最小権限化はWST-03で残存課題として記録)。
5. **ログ収集(コード追加済み・実機未検証)**: Windows側(`ansible/roles/common_windows`)の導入タスク(`tasks/log_collection.yml`)とGrafana Alloy for Windows設定テンプレート(`templates/config.windows.alloy.j2`)、および中央側の`compose.loki-push.yaml.example`(opt-inオーバーレイ)+`deploy/nginx/loki-push.conf.example`(専用ポート・Bearer token認証・送信元IP許可リスト)は、いずれもコードとして追加済みです。ダウンロードURL・SHA256・中央Lokiのpushエンドポイント等の変数がいずれも`NOT SET`の間はWindows側のタスク一式を安全にskipする作りです。中央側のnginxプロキシは実際にnginxプロセスを起動し、401(トークン無し/不一致)・403(許可IP外)・404(未知パス)・204(正しいトークン・許可IPで到達)の各挙動を確認済みですが、実機Windows Server・実機Lokiに対する実行実績はゼロ件です。したがって現時点では実施しません(FR-05、WIT-06、`BLOCKED`: `WIT-03`と同じ実L3到達性の未確立が理由)。
6. **バックアップ設定(済・手動)**: Windows Server Backup機能を導入し、Task Schedulerへ毎日03:30(Asia/Tokyo)実行のタスクを登録します。保持世代は14日です。詳細は本書「バックアップ・ロールバック」を参照してください。
7. **中央監視統合(フェーズ2・大部分が未実装、`BLOCKED`)**: `app_node_exporter_targets`へのWindowsホスト1行追加とcentral host側での`site.yml`再適用は「済(自動)」で今すぐ実行できます。Prometheusコンテナは`compose.yaml`上で`monitoring`(`internal: true`)に加えて`host-access`(`internal: true`を付けない通常のbridge network)にも接続されており、nftablesルールの実機検証でも`host-access`側にはMASQUERADEと`DOCKER-FORWARD`chainでのacceptが生成されていることを確認しています。したがって`monitoring`の`internal: true`単体がDockerホスト外への egress を塞いでいるわけではありません。実際にscrapeを成立させるうえで未確立なのは、(a)中央監視host(monitor-01)のDockerホスト自身とWindows Serverが稼働するネットワークセグメントとの実L3到達性(本ラボの各ホストはRFC 5737の例示用アドレス`192.0.2.0/24`を使っており、実ネットワーク上での到達は一度も検証されていません)、(b)windows_exporter側Firewallルールが、`host-access`のMASQUERADEによりWindows Serverから見える送信元がPrometheusコンテナの内部アドレスではなくDockerホスト自身の実IPになる点を踏まえて許可設定されているか、の2点であり、いずれも`NOT SET`です。また、Windowsを既存job名`linux-node`に混ぜること自体が名前と実態の不一致を生む点も残存課題です。blackbox probeの汎用化(FR-04)は`prometheus.yml.j2`の`app_blackbox_probe_targets`変数で解消済みで、IISのhealthエンドポイント等をnode_exporter targetsと同じ「1行追加」の形でprobe対象へ加えられます(WIT-05は対象ホスト未構築に加え、blackbox-exporterから対象Windowsホストへ到達する経路がWIT-03と同じ方向であるため、上記(a)の実L3到達性の未確立にも影響され`BLOCKED`です。同日訂正)。Alloy for Windows導入(FR-05)は、Windows側(`ansible/roles/common_windows`のAlloy導入タスク・設定テンプレート)・中央側(`compose.loki-push.yaml.example`+`deploy/nginx/loki-push.conf.example`)の両方がコードとして追加済みですが、実機Windows Server・実機Lokiへの実行実績はゼロ件で、この経路が実際に機能するには(a)の実L3到達性が別途確立している必要があります。したがって`WIT-06`は「経路が無い」ことによる`BLOCKED`ではなく、`WIT-03`と同じ「実L3到達性が未確立」による`BLOCKED`として扱います。これにより本項目で残る条件は(a)(b)の2点のみとなり、これが解消するまでフェーズ2全体(Ansible role実機実行実績とあわせた「未実装」2点全体としては、本書冒頭および[要件定義書](00-requirements.md)参照)が`BLOCKED`です。
8. **動作確認**: フェーズ1はWIT-01, WIT-02, WIT-04, WIT-08, WIT-09, WIT-10、WST-01〜WST-06、WNW-01〜WNW-09を実施します。フェーズ2はWIT-03, WIT-05, WIT-06, WIT-07, WIT-11を実施しますが、いずれも上記7の実L3到達性の解消(およびAnsible role実機実行実績)までは`BLOCKED`です。WIT-05はコード側の制約(blackbox probe対象の汎用化)は解消済みですが、対象ホスト構築だけでなく実L3到達性の確立も揃って初めて実施可能になるため、`WIT-03`と同じ理由で`BLOCKED`のまま`NOT RUN`です(同日訂正)。判定基準は[試験仕様書・結果票](06-test-specification.md)を正本とします。

## アクセス制御

WinRM/IIS/windows_exporterのFirewallルールは、許可送信元を管理元CIDRまたは中央Prometheus hostのIPに限定します。既定はDefault Inbound Blockであり、明示的に許可した通信のみを通します。Firewallプロファイルは系統A(ワークグループ)ではPublic(検証用途に応じてPrivateへ変更可)、系統B(ADドメイン参加)ではDomainです。SELinuxに相当する追加の強制アクセス制御機構は既定では使用しません(該当なし)。

| 経路 | 公開範囲 | 認証 |
| --- | --- | --- |
| WinRM(HTTPS) | 管理元CIDR限定 | 証明書 または Kerberos/Negotiate(Basic無効) |
| RDP | 既定Disable。一時許可時のみ管理元CIDR | Windowsログオン資格情報 + NLA必須 |
| IIS | 内部/管理ネットワークのみ | 検証用は匿名 or Windows認証(用途に応じて設計) |
| windows_exporter | 中央Prometheus hostのIPのみ | 認証なし、ネットワーク制限のみ(Linuxのnode-exporterと同じ思想) |
| 中央Prometheus/Grafana/Alertmanager/Loki | 既存Linux版設計のまま変更なし | [../build-package/02-detailed-design.md](../build-package/02-detailed-design.md)参照 |

## ログ・監視設計

現時点ではWindows Event Log/IISログは中央Lokiへ送られていません。Windows側(`ansible/roles/common_windows`)のAlloy導入タスク・設定テンプレート、中央側(`compose.loki-push.yaml.example`+`deploy/nginx/loki-push.conf.example`)ともコードとして追加済みですが、実機Windows Server・実機Lokiへの実行実績はゼロ件で、`WIT-03`と同じ実L3到達性の確立も別途必要なため、経路としてはまだ機能していません(FR-05はフェーズ2、`WIT-06`は`WIT-03`と同じ理由で`BLOCKED`)。導入後の設計方針はLinux版を踏襲します。

- 固定値だけをLokiラベルにし、IP、URL、ユーザーIDは本文へ残します。
- アラートにはseverity、summary、description、runbook URLを持たせます(中央Alertmanager側、変更なし)。
- アラート通知先の秘密値は中央側の既存の仕組み(`compose.slack.yaml.example`とローカルsecret)のまま注入し、Windows側で新たな秘密値の注入経路は追加しません。

アラート確認時の切り分け順「メトリクス → 直近変更 → ログ → プロセス」はLinux版と共通ですが、Windows側はログ集約(フェーズ2、コードは追加済みですが実機未検証のため`BLOCKED`)がまだ使えないため、フェーズ1時点では次の代替手順で一次切り分けを行います。

- メトリクス: windows_exporterのメトリクスを`curl.exe http://localhost:9182/metrics`でローカルから直接確認します(中央Prometheusが未到達のため、フェーズ2実装までは実機ログイン/WinRM経由の直接確認に限定されます)。
- 直近変更: [変更・ロールバック計画](08-change-rollback-plan.md)の記録を確認します。
- ログ: `Get-WinEvent`またはイベントビューアーでWindows Event Logを直接参照し、IISログは既定パス(`C:\inetpub\logs\LogFiles`)をWinRM/RDP経由で直接参照します。Lokiでの横断検索は未対応です。
- プロセス: `Get-Process`、`Get-Service`で確認します。

一次切り分けの記録様式は[トラブルシュート一次記録テンプレート](../../docs/evidence/templates/troubleshooting-worklog.md)を共用します。

## バックアップ・ロールバック

- Windows Server Backup機能(`wbadmin`)を導入し、IISサイトの内容・設定(`web.config`等)、Firewallルールのエクスポート(`netsh advfirewall export`)、windows_exporterのサービス定義をバックアップ対象とします。
- スケジュールは毎日03:30(Asia/Tokyo)、Task Schedulerに登録します。保持世代は14日(Linux版の`backup_retention_days`と同じ値)です。
- 復元試験(WIT-09)は別ボリューム/別ホストへ復元し、内容が一致することを確認する試験です。バックアップの日次取得設定そのものとは別に管理し、現時点でWIT-09は`NOT RUN`です([検証証跡台帳](../../docs/evidence/README.md)参照)。
- Windows対応Ansible role(`ansible/roles/common_windows`)はコードとして存在しますが、実機Windows Serverへの実行実績がゼロ件で自動ロールバック経路としての実証もまだ無いため、構成変更のロールバックは優先順位順に次の手段を使います。
  1. VM/ハイパーバイザーのスナップショット復元(Hyper-Vの`Checkpoint-VM`/`Restore-VMCheckpoint`、VMware等)を最優先の手段とします。取得タイミングは変更直前です。
  2. スナップショットが無い場合は、変更前に取得したFirewallルールのエクスポート(`netsh advfirewall export`)、レジストリの該当キーのエクスポート、IIS設定のエクスポート(`appcmd add backup`)を個別に戻します。
  3. データ破損時はWindows Server Backupからの復元(上記バックアップ設計を参照)を使用します。
- Go/No-Go条件、実施結果記録の様式は[変更・ロールバック計画](08-change-rollback-plan.md)にLinux版[08-change-rollback-plan.md](../build-package/08-change-rollback-plan.md)と同じ構造で定義します。
- D-1相当のサービス停止復旧演習(WIT-08)と、上記ロールバック手段の実施結果(スナップショット復元/個別エクスポート復元/Windows Server Backup復元)は別試験として扱い、それぞれ日付付きのevidenceへ記録するまで`NOT RUN`です。
