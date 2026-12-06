# 実装・設計・教材の詳細一覧

[入口へ戻る](../README.md) / [最初の実習](beginner-learning-guide.md) / [検証証跡台帳](../docs/evidence/README.md)

機能や発展教材を探すための参照用文書です。初回の起動は上の「最初の実習」に沿って進めます。以下のコマンドの実行場所はすべてリポジトリ直下です。実装の存在と日付付きの実測結果を分け、検証範囲は証跡の環境・日時・対象 commit で確認してください。

## 実装したこと

**一言でいうと**: 作ったものの一覧です。監視画面、認証、コンテナ配備、構成の自動化、障害対応の手順までが入っています。

| 分野 | 実装・成果物 |
| --- | --- |
| アプリ監視 UI | Flask + psutil + Chart.js による CPU、メモリ、ディスク、ネットワーク、プロセス表示 |
| アクセス制御 | UI / JSON API の Basic 認証、Prometheus metrics の Bearer token 認証 |
| 情報保護 | ホスト名と OS ユーザー名を既定でマスク、秘密値を Docker secrets ファイルで管理 |
| 稼働監視 | 情報を露出しない `/healthz`、保護された `/metrics` |
| 配備 | 非 root `Dockerfile`、Nginx、Docker Compose、native Linux 用 systemd / TLS 設定例 |
| 標準監視基盤 | Prometheus + node-exporter + Grafana + Alertmanager |
| ログ集約 | Loki + Grafana Alloy でコンテナログとホスト `/var/log` を収集。AlloyはDocker socketを直接持たず、専用proxyのGET/HEAD限定APIを使用 |
| 障害対応 | アラートルール、停止ランブック、CPU 高負荷の模擬インシデント記録 |
| 構成管理 | Ansible roles で OS / Docker / TLS / 監視設定 / アプリ配備 / バックアップを宣言的に管理 |
| OS ファミリー | Ubuntu 22.04 / 24.04 に加えて **AlmaLinux / Rocky 9** に対応（`dnf`、firewalld、SELinux、dnf-automatic、sshd drop-in 検査） |
| ディスク設計 | `storage` role で LVM の VG / LV / ファイルシステム / fstab を管理。既存署名のあるディスクは `wipefs` の実読みで拒否 |
| 3 層構成 | [Web / AP / DB ラボ](../labs/three-tier/README.md)。層別 health endpoint、層の分離、PostgreSQL の復元試験 |
| L2 / L3 | [ルーティングラボ](../labs/routing/README.md)。静的ルート、`ip_forward`、802.1Q VLAN の切り分け |
| クラウド配備 | Terraform で AWS 上に同等構成をコード化（[詳細](aws-architecture.md)。apply 未実施） |
| SLO 運用 | `/healthz` の定期チェックと、しきい値を超えたときのアラート通知（[詳細](slo.md)） |
| 復旧演習 | D-1 はローカル実測RTO（復旧目標時間。壊れてから直るまでの目標）13秒（[2026-08-19](../docs/drills/logs/2026-08-19-D-1.md)）とE2E実測RTO 1秒（[2026-08-22](../docs/evidence/2026-08-22-full-stack-e2e.md)）。D-2 はランブック・テンプレートのみで未実測 |
| 変更管理 | PR ごとに目的・影響範囲・ロールバック手順を書いて残す運用（[詳細](change-management.md)） |
| 品質確認 | pytest、構成検証、ansible-lint、Molecule 構文検証、任意実行の完全 Molecule、Terraform 検証、Trivy / pip-audit、Dependabot |
| 一気通貫 E2E | disposable Ubuntuへ`site.yml`を2回適用し、runtime/network/通知/障害/restoreを[2026-08-22に全項目PASS](../docs/evidence/2026-08-22-full-stack-e2e.md)。raw logと判定表をartifact化 |

## 構成

**一言でいうと**: 誰が何を担当しているかの全体図です。人はNginx越しに画面を見て、Prometheusが数値を、Alloy と Loki がログを集めます。

```mermaid
flowchart LR
    Operator["運用担当者"] -->|"Basic 認証"| Nginx["Nginx / loopback 公開"]
    Nginx --> App["Flask + Gunicorn / non-root"]
    Prometheus -->|"Bearer token /metrics"| App
    Prometheus --> Exporter["node-exporter"]
    Exporter --> Host["Linux host"]
    Prometheus --> Grafana
    Prometheus --> Alertmanager
    Alertmanager -.->|"秘密値設定後"| Slack["Slack"]
    Alloy["Grafana Alloy / ログ収集"] -->|"/var/log"| Host
    Alloy -->|"GET/HEADのみ"| DockerProxy["Docker API proxy"]
    DockerProxy -->|"socket / private network"| Host
    Alloy --> Loki["Loki / ログ保存"]
    Loki -->|"LogQL"| Grafana
```

重要な点として、コンテナ化した Flask アプリの `psutil` が返す CPU・メモリの値は、**アプリコンテナの使用量ではなく、Linux ホスト(VM)全体の値**です。`psutil` はこれらを `/proc/stat`・`/proc/meminfo` から読みますが、この2つはコンテナの名前空間(プロセスごとに見える範囲を分ける Linux の仕組み)で分離されないためです。一方、ネットワーク(`/proc/net/dev`)やプロセス一覧はコンテナの名前空間ごとに分かれるので、コンテナから見える範囲の値になります。コンテナ単位の CPU・メモリ使用量が必要な場合は、cgroup(コンテナごとの資源制限・計測の仕組み)の値(`memory.current` など)や cAdvisor を使います。Linux ホスト全体の監視の正本は `node-exporter` と Grafana 側で扱います。

## ドキュメント

**一言でいうと**: 読む順に並べた文書の一覧です。難易度（🟢 初心者 / 🟡 中級 / 🔴 発展）と所要時間の目安を付けています。

### まず読む文書

初心者が最初に開くのは[一本道ラーニングパス](learning-path.md)、[初心者向け学習ガイド](beginner-learning-guide.md)、[案件パック 初心者ガイド](build-package/beginner-guide.md)の3本です。残りは必要になったときに引きます。

| 文書 | 対象 | 目安 | 内容 |
| --- | --- | ---: | --- |
| [一本道ラーニングパス](learning-path.md) | 🟢 初心者 | まず15分 | 必修Level 0〜5と選択式Level 6、各段階の完了条件 |
| [初心者向け学習ガイド](beginner-learning-guide.md) | 🟢 初心者 | 90分 | 最小構成を確認し、動かし、一次切り分けし、説明する |
| [案件パック 初心者ガイド](build-package/beginner-guide.md) | 🟢 初心者 | 20分 | 案件パックとは何か、12文書の役割、読む順とかかる時間の目安 |
| [Linux サーバー構築案件パック](build-package/README.md) | 🟡 中級 | 半日〜 | 要件から設計、パラメータ、構築、試験、作業結果、引き渡しまでの標準成果物一式 |
| [インフラ監視ラボ設計](../docs/architecture.md) | 🟡 中級 | 30分 | 構成図、設計判断、監視条件 |
| [設計判断記録](../docs/design-decisions.md) | 🟡 中級 | 20分 | 比較案、採用理由、欠点、見直し条件をADR形式で説明 |
| [失敗から学んだ代表事例](../docs/lessons-learned.md) | 🟢 初心者 | 15分 | 実行時欠陥3件の切り分け、修正、再発防止 |
| [セキュリティ設計](security.md) | 🟡 中級 | 30分 | 認証、秘密管理、公開範囲、残存リスク |
| [構築・配備手順](deployment.md) | 🟢 初心者 | 60分〜 | Docker Compose と native Linux 配備例 |
| [Ansible 配備手順](deployment-ansible.md) | 🟡 中級 | 半日〜 | Ubuntu host向け一括構築playbook、roles 構成、Vault、Molecule |
| [新規host一気通貫E2E](e2e-validation.md) | 🔴 発展 | 30分 | `site.yml`適用、冪等性（べきとうせい。何度実行しても同じ状態に落ち着く性質）、network、D-1、backup restoreの自動検証と証跡境界 |
| [バックアップ・復旧設計](backup-restore.md) | 🟡 中級 | 30分 | 永続データ、復元試験、復旧目標 |
| [運用ランブック索引](../docs/runbooks/README.md) | 🟡 中級 | 30分〜 | 停止・遅延・disk・memory・監視停止時の切り分け |
| [CPU 高負荷演習記録](incidents/cpu-high-drill.md) | 🟡 中級 | 15分 | 模擬障害の再現、確認、復旧、再発防止 |
| [演習一覧](../docs/drills/README.md) | 🟡 中級 | 15分 | 構築演習 B-1〜B-4 と復旧演習 D-1・D-2・D-6〜D-9（実施済みは D-1 のみ。D-3〜D-5 は未実装） |
| [Web / AP / DB 3 層ラボ](../labs/three-tier/README.md) | 🔴 発展 | 半日 | 層別 health、層の分離、DB のバックアップ・復元試験 |
| [L2 / L3 切り分けラボ](../labs/routing/README.md) | 🔴 発展 | 半日 | 静的routing、転送設定、802.1Q VLAN |
| [LogQL クエリ集](loki-queries.md) | 🟡 中級 | 20分 | dashboardと運用で使うLogQLの例 |
| [検証証跡台帳](../docs/evidence/README.md) | 全員 | 20分 | コード実装と実環境での実測を区別する検証状況 |
| [ローカル証跡採録ガイド](../docs/evidence/local-evidence-quickstart.md) | 🟡 中級 | 60分〜 | Grafana / Loki / Alertmanager / D-1を実測証跡にする手順 |
| [2〜3 分デモ収録ガイド](demo-capture-guide.md) | 🟡 中級 | 30分 | 配備、故障注入、通知、復旧の短尺収録手順 |

### 発展的な設計・将来構想

まだ実機で試していない、実機で試したのが一部の範囲にとどまる、または個人ラボの規模を
超えた設計。コードや文書は用意しているが、実務経験として語れる段階ではないものとして
区別している。実機での実測がどこまであるかは、各行の説明に書いている。

| 文書 | 内容 |
| --- | --- |
| [Ansible自動化基盤構築案件パック](build-package-ansible/README.md) | 監視アプリではなく、`common` / `docker` roleと新設した`ansible/playbooks/foundation.yml`（既存roleの組み合わせ）自体を案件の成果物として設計・試験・引き渡しする一式（[初心者ガイド](build-package-ansible/beginner-guide.md)付き）。role設計・変数の優先順位・冪等性・複数OS対応が主題。2026-09-04に手元Hyper-VのVM 2台（Ubuntu・AlmaLinux 9.7）でフェーズ1・フェーズ2の構築・冪等性を実測PASS（[フェーズ1](../docs/evidence/2026-09-04-ansible-foundation-build.md) / [フェーズ2](../docs/evidence/2026-09-04-ansible-foundation-el9-build.md)）。実行して見つけた欠陥2件は[欠陥台帳](../docs/evidence/defects-found.md)#30・#31に記録。フェーズ2のVMは再利用環境のため、最小公開の証跡は専用新規VMでの再実施が必要 |
| [Windows サーバー構築案件パック](build-package-windows/README.md) | 既存監視基盤へ Windows Server を監視対象ホストとして追加する設計・パラメータ・手順一式（[初心者ガイド](build-package-windows/beginner-guide.md)付き）。フェーズ2（中央監視統合）は、Windows対応Ansible role（`ansible/roles/common_windows`）、Grafana Alloy for WindowsのWindows側導入タスク・設定テンプレート、中央側のログpush経路（`compose.loki-push.yaml.example`+`deploy/nginx/loki-push.conf.example`、Bearer token認証・送信元IP許可リスト）をいずれもコードとして追加済みだが、これらのフェーズ2のコードを実機Windows Server・実機Lokiへ適用した実績はまだない（AD・WSUS パックでの Windows Server の手作業構築とは別）。Dockerホスト↔対象Windowsホスト間の実L3到達性・Firewall許可の未確立とあわせ2点の解消待ちで`BLOCKED` |
| [AD (Active Directory) サーバー構築案件パック](build-package-ad/README.md) | 新規フォレスト・単一ドメインコントローラーを構築する設計・パラメータ・手順一式（[初心者ガイド](build-package-ad/beginner-guide.md)付き）。2026-09 に手元 Hyper-V の VM で フェーズ1 を通しで実施し、必須 31 ID を PASS（[構築・試験](../docs/evidence/2026-09-01-ad-build-validation.md) / [ネットワーク](../docs/evidence/2026-09-01-network-host-validation-ad.md) / [引き渡し報告](../docs/evidence/2026-09-02-work-result-SM-AD-001.md)）。実機で見つけた手順書の誤り 6 件は修正済み。続けて [System State 復元](../docs/evidence/2026-09-02-ad-restore-drill.md)、[2 台目の DC と複製](../docs/evidence/2026-09-03-ad-second-dc-replication.md)、[DC 1 台の計画停止](../docs/evidence/2026-09-03-ad-dc-outage-drill.md)、[FSMO 役割の奪取](../docs/evidence/2026-09-04-ad-fsmo-seize.md)も実機で行った。中央監視統合はWindows版と同じ理由で未実装 |
| [Zabbix 監視基盤構築案件パック](build-package-zabbix/README.md) | 既存の Prometheus / Grafana スタックとは別に、新規ホストへ Zabbix 7.0 LTS（Server / Frontend / PostgreSQL）を構築し、既存の監視対象ホストを Zabbix Agent2 で追加監視する設計・パラメータ・手順一式（[初心者ガイド](build-package-zabbix/beginner-guide.md)付き）。`compose.zabbix.yaml` はCIで構文検証済み。2026-09-04、クラウドsandboxコンテナ上で ZUT-01〜03・ZST-03 と backup/restoreスクリプトの中核ロジック（実PostgreSQL、flock直列化、restore後の件数一致）を実測PASS（[構築・試験結果票](../docs/evidence/2026-09-04-zabbix-build-validation.md)）。Docker Hub・`repo.zabbix.com`へのegressが同環境の組織ポリシーでブロックされており、Zabbix Server/Frontend/Agent2本体を含む構築・試験（ZIT-01〜09大半、ZST-01/02、ZNW-01〜09）とAnsible role化は未実装 |
| [DHCP サーバー構築案件パック](build-package-dhcp/README.md) | 検証用LANセグメント（`192.168.50.0/24`）へIPv4アドレスを払い出す isc-dhcp-server を新規ホスト `dhcp-01` へ構築する設計・パラメータ・手順一式（[初心者ガイド](build-package-dhcp/beginner-guide.md)付き）。新規Ansible role `dhcp_server` と専用playbook `ansible/playbooks/dhcp.yml` を追加し、`ansible-lint --offline`（production profile、0 failure）と `--syntax-check` をローカルでPASS済み。中央Prometheusへのnode_exporter登録はLinuxホストのため未実装ブロッカーなし。2026-09-04に2つの独立したAI支援セッションがそれぞれサンドボックスコンテナ上で実機検証を実施（(1) network namespace + vethラボで`common` role込みの構築を含め、commit`ebcae209`にて必須31 ID中27 ID PASS、(2) コンテナ自身をDocker bridge越しに使う構成で31 ID中22 ID PASS、[結果票](../docs/evidence/2026-09-04-dhcp-build-validation.md)）。2026-09-07には(1)と同じ種類のnetnsラボを別commit`0974872`で再構築し、監視統合（実Prometheus/node_exporterで`up{host="dhcp-01"}=1`を実測）とDNS名前解決の2 IDを追加でPASSへ切り替え（別commitのため上記27 IDとは合算しない。[結果票](../docs/evidence/2026-09-04-dhcp-build-validation-netns-lab.md) / [追補](../docs/evidence/2026-09-07-dhcp-dit10-dnw03-followup.md)）。残るSKIP-ENVはAppArmor・監査ログの2件のみ（サンドボックスの恒久的な環境制約）。VM/実機での正本実演はまだ未実施 |
| [WSUS サーバー構築案件パック](build-package-wsus/README.md) | 既存の AD ドメイン（`corp.example.test`）へ WSUS（Windows Server Update Services）サーバーを 1 台追加し、グループポリシーによる更新プログラムの集中管理を実現する設計・パラメータ・手順一式（[初心者ガイド](build-package-wsus/beginner-guide.md)付き）。Windows 版・AD 版パックで「実務では推奨だが対象外」としていた WSUS/グループポリシー集中管理を埋める案件パック。2026-09-07に手元Hyper-VのWindows Server 2022評価版VMでフェーズ1必須28 ID中26 IDを実測PASS（[結果票](../docs/evidence/2026-09-07-wsus-build-validation.md)）。`ApplyRule()`の実行で555件が承認され約345GBのダウンロードが始まった事象を検知1分で停止するなど（原因は、承認ルールの分類・製品が0件で保存され「絞り込みなし」と解釈されたこと。[原因切り分け](../docs/evidence/2026-09-08-wsus-sit04-sit06-root-cause.md)）、実行して見つけた手順書の誤り・欠落9件は[欠陥台帳](../docs/evidence/defects-found.md)#37〜45に記録。SIT-06(自動承認)がFAIL、SIT-04(自己登録先グループ)が期待結果未達のため引き渡し判定は`NOT READY`。中央監視統合は他パックと同じ理由で未実装 |
| [AWS / Terraform 設計](aws-architecture.md) | VPC / ALB / EC2 などの構成コード（apply 未実施） |
| [AWS コスト計画](cost-report.md) | 月額試算、Budgets |
| [SLO / SLI / エラーバジェット設計](slo.md) | サービス品質目標の決め方とアラート条件 |
| [変更管理ミニ運用](change-management.md) | PR / Issue で目的、影響範囲、ロールバックを記録する運用 |
| [latency-spike ランブック](../docs/runbooks/latency-spike.md) | `/healthz` p95 が 500ms を越えた際の切り分け |
| [監視の監視ランブック](../docs/runbooks/alertmanager-down.md) | Alertmanager / blackbox-exporter 停止時の対応 |
| [ディスク逼迫ランブック](../docs/runbooks/disk-full.md) | ファイルシステム使用率 85% 超過時の切り分け |
| [メモリ逼迫ランブック](../docs/runbooks/memory-pressure.md) | メモリ使用率 90% 超過時の切り分け |
| [スナップショット命名規則](backup-naming.md) | バックアップアーティファクトのタグと命名 |
| [インシデント周知テンプレ](incident-comms.md) | Slack へ流す状態遷移ごとの定型文 |

## ダッシュボード機能

**一言でいうと**: 画面に何が出るかの一覧です。CPU、メモリ、ディスク、ネットワーク、実行中のプロセスを1画面で見られます。

![Server Monitor Dashboard（Linux(WSL2) 上での実行画面、2026-08-18）](../docs/screenshot.png)

> **この画像について**: 上の画面は **Linux(WSL2) 上で実際に起動して撮影したもの**（[実測証跡](../docs/evidence/2026-08-18-local-observability.md)）。
> 実測済みと未実測の境界は [検証証跡台帳](../docs/evidence/README.md) を参照。

| 機能 | 概要 |
| --- | --- |
| System Info | OS、論理ノード名、アーキテクチャ、起動時刻、稼働時間、Load Average、プロセス数 |
| CPU | 使用率、コア別表示、周波数 |
| Memory / Swap | 使用率、使用量、空き容量 |
| Disk | パーティション使用率と閾値表示 |
| Network I/O | 累積送受信量と画面更新間隔内の速度 |
| History | CPU / メモリの直近60秒グラフ |
| Top Processes | CPU 使用率上位15件。ユーザー名は既定で非表示 |

## 構成管理（Ansible）

**一言でいうと**: サーバーの設定を手作業ではなくコードで行う仕組みです。同じ手順を何度でも同じ結果で再現できます。

新規ホストの構築と運用変更は `ansible/` 配下の playbook と roles に統一している。
配備手順書（[archive/deployment.md](deployment.md)）は **Ansible 版（[archive/deployment-ansible.md](deployment-ansible.md)）へ移行済み** で、リファレンス扱い。

| ロール | 役割 |
| --- | --- |
| `common` | timezone / UFW / SSH hardening / unattended-upgrades / アプリ用ユーザー作成 |
| `docker` | Docker CE + Compose plugin の導入、`daemon.json` でログローテーション |
| `nginx` | ホスト側 TLS（Let's Encrypt / 自己署名）。Nginx 本体は compose スタック内 |
| `monitoring` | app が配備した Prometheus / Loki / Alertmanager 設定を実コンテナで構文検証 |
| `app` | リポジトリ同期、Vault由来の秘密値と環境別Alertmanager設定の生成、`docker compose up -d` |
| `backup` | systemd timer で日次の Prometheus / Grafana / Loki volume スナップショット |

```bash
cd ansible
ansible-galaxy collection install -r requirements.yml
cp inventory/staging.local.yml.example inventory/staging.local.yml
$EDITOR inventory/staging.local.yml  # 対象IP、SSH user、40桁commit SHAへ置換
umask 077
cp inventory/group_vars/monitor/vault.yml.example inventory/group_vars/monitor/vault.yml
$EDITOR inventory/group_vars/monitor/vault.yml  # 3種類の秘密値を設定
openssl rand -base64 48 > .vault_pass
chmod 600 .vault_pass inventory/group_vars/monitor/vault.yml
ansible-vault encrypt inventory/group_vars/monitor/vault.yml --vault-password-file .vault_pass
export ANSIBLE_VAULT_PASSWORD_FILE="$PWD/.vault_pass"
ansible-playbook -i inventory/staging.local.yml playbooks/site.yml --check --diff
ansible-playbook -i inventory/staging.local.yml playbooks/site.yml
```

実hostへ適用する前に、[完全なAnsible配備手順](deployment-ansible.md)の前提、
fresh hostでのcheck modeの限界、実行後確認、rollback条件を確認する。

監視アプリを含む一式ではなく、OSハードニングとコンテナランタイムだけの共通基盤を
構築したい場合は`ansible-playbook -i inventory/foundation.local.yml playbooks/foundation.yml`
（`common` + `docker` role）を使う。この基盤構築そのものを1つの案件と見立てた設計・試験・
引き渡し文書は[Ansible自動化基盤構築案件パック](build-package-ansible/README.md)にまとめている。

CI では `ansible-lint` と Molecule scenario の構文検証を常時実行する。完全な
`molecule test` は `ansible-integration.yml`、host全体の構築・冪等性・復旧は
`full-stack-e2e.yml`で実行し、後者はraw log、結果TSV、terminal castをartifactへ残す。

## クラウド配備（AWS / Terraform）

**一言でいうと**: 同じ構成をAWS上にも作れるよう、コードで書いてあります。ただしAWSへ実際に適用した実績はありません。

`terraform/` 配下に AWS 上の同等構成を IaC（Infrastructure as Code。基盤の設定をコードで書き、同じ環境を再現する考え方）として用意した。
VPC からアラート通知までを 5 モジュール（`network` / `compute` / `alb` / `monitoring` / `backup`）に分けた。
環境別（`dev` / `staging`）の `terraform/environments/<env>/` がそれらを呼び出すパターンである。

```bash
cd terraform/environments/dev
cp backend.hcl.example backend.hcl       # 実値を入れる（コミット禁止）
cp terraform.tfvars.example terraform.tfvars
terraform init -backend-config=backend.hcl
terraform plan
terraform apply
```

通信の暗号化、アクセス範囲の制限、監査ログの有効化など、基本的なセキュリティ初期値を
コードに含めている。CI では `terraform fmt / validate` に加えて静的スキャンを毎回実行する。
個々の設定内容は [archive/aws-architecture.md](aws-architecture.md) を参照。

このコードが AWS で稼働した実績や実費を意味するものではない。
ALB 配下の各 EC2 に同居するローカル監視データは、中央の正本としない。
本番相当では外部 probe（外から定期的に叩いて応答を確かめること）と中央保存を追加する。詳細は [archive/aws-architecture.md](aws-architecture.md)、
[archive/cost-report.md](cost-report.md)、[docs/evidence/README.md](../docs/evidence/README.md) を参照。

## SLO / エラーバジェット

**一言でいうと**: 「どのくらい止まらなければ合格か」を数字で決め、危なくなったら知らせる仕組みです。

`server-monitor` のサービス品質の目標値を数値で定義した。
計測query、recording rule、dashboard、burn-rate alertを実装している。
ラボ内の blackbox-exporter は Nginx 経由で `/healthz` を 30 秒間隔でprobeする。
これによりPrometheusが30日窓の成功率を計算できる。
起動時点のprobeとE2Eは実測済みだが、同一hostを30日連続稼働させた達成率の証跡は未採録である。

| 項目 | 目標 | 期間 |
| --- | --- | --- |
| 可用性 | 99.5% | 30 日（許容ダウンタイム 216 分 / 月） |
| `/healthz` p95 | < 500ms | 28 日 |
| アラート到達時間 | < 2 分 | 月次手動テスト |

目標を下回りそうなペースになったらアラートで知らせる仕組みを Prometheus / Alertmanager
に実装している。仕組みの詳細（アラートの条件設計や参考にした考え方）は
[archive/slo.md](slo.md) にまとめた。

Grafana `Server Monitor SLO` ダッシュボード (`uid=slo-overview`) で可用性、目標消費の
残量、`/healthz` のレイテンシを 1 画面で見られる。

## 復旧演習

**一言でいうと**: 壊れたときに本当に戻せるかを、日を決めて試す練習です。

「バックアップではなく、リストアが運用できることが価値」と考えている。
そのため演習を月次・四半期で回し、実時間の RTO / RPO（復旧目標時点。どこまで戻せるかの目標）を実測する設計である。
D-1 はローカルでRTO 13秒（[2026-08-19](../docs/drills/logs/2026-08-19-D-1.md)）、
使い捨て環境のE2E（ephemeral runner）でRTO 1秒（[2026-08-22](../docs/evidence/2026-08-22-full-stack-e2e.md)）を実測した。
D-2は実行ログがないため、演習手順と自動化コードが整備済みという範囲で提示する。

| 演習 | 頻度 | 想定時間 | 環境 | 自動化 |
| --- | --- | --- | --- | --- |
| **D-1** プロセスダウン → 自動復旧 | 月次 | 15 分 | ローカル Docker / ephemeral runner | 実測済み（RTO 13秒 / 1秒） / `scripts/drills/d1-process-down.sh` |
| **D-2** ホスト障害 → 別ホストに復元 | 四半期 | 2 時間 | AWS staging | 未実測 / 手動（ランブック化） |

```bash
# D-1 を実行
./scripts/drills/d1-process-down.sh
```

人手の演習を補うため、`.github/workflows/backup-verify.yml` が毎日 04:00 UTC に：

- Ansible が生成するバックアップシェルスクリプトを **shellcheck** で検査
- ダミー volume を tar 圧縮し、展開可能性まで **smoke test**
- （任意）AWS Backup の最新 recovery point の鮮度を OIDC 経由で確認

実施計画と振り返りテンプレは [docs/drills/](../docs/drills/) を、演習由来の改善履歴は
[archive/backup-restore.md](backup-restore.md) を参照。

## 変更管理

**一言でいうと**: 「いつ・何を・なぜ変えて、どう戻すか」を必ず書き残す運用です。

運用変更は PR と Issue に、目的、影響範囲、検証、ロールバック、証跡リンクを残す。
個人ラボでも「いつ、何を、なぜ変え、どう戻せるか」を追えるよう、
[PR テンプレート](../.github/pull_request_template.md) と
[Change request Issue](../.github/ISSUE_TEMPLATE/change-request.yml) を用意した。

監視、通知、Nginx、Ansible、Terraform、AWS 費用に影響する変更は、実装前に
[変更管理ミニ運用](change-management.md) のチェック項目を使う。証跡採録は
[Evidence capture Issue](../.github/ISSUE_TEMPLATE/evidence-capture.yml) と
[ローカル証跡採録ガイド](../docs/evidence/local-evidence-quickstart.md) に沿って記録する。

## ログ集約

**一言でいうと**: サーバーとコンテナが書き出す記録（ログ）を1か所に集め、グラフと同じ画面から検索できるようにします。

`Loki + Grafana Alloy` でメトリクスと同じ Grafana 画面からログを参照する。Promtail は
2026 年 3 月 2 日に EOL となったため、収集エージェントは Alloy に移行した。

| 要素 | 役割 | 公開範囲 |
| --- | --- | --- |
| Grafana Alloy | コンテナログ（Docker discovery）と `/var/log/{syslog,auth.log,messages,secure}` を Loki に転送 | `monitoring` + 専用`docker-api`内部ネットワーク |
| Docker API proxy | Alloyにcontainer/network discoveryとログ取得のGET/HEADだけを提供。host portは非公開 | Alloyだけが参加する`docker-api`内部ネットワーク |
| Loki | ログの保存とクエリ。リテンション 30 日、ファイルシステムストレージ | `127.0.0.1:3100`（API のみ、ブラウザ用 UI はない） |
| Grafana | Loki データソースとして登録。Server Monitor ダッシュボードに Logs パネルを内蔵 | `127.0.0.1:3000` |

ラベル設計は **「集計に使う固定値だけラベル化、それ以外は本文に残す」** としている。
ラベルの種類が増えすぎると（カーディナリティの爆発）、検索も保存も重くなるからである。
クエリ例は [LogQL クエリ集](loki-queries.md) に整理した。

- Docker socketを直接マウントするのは専用proxyだけで、Alloyはprivate network越しに
  `CONTAINERS=1` / `NETWORKS=1` / `POST=0`のAPIを利用する。socketの`:ro`だけでは
  API操作を制限できないため、固有Nginx logのLoki到達とPOST拒否をE2Eで検査する。
  hostの`monitor`ユーザーにもdocker groupを付与しない。詳細は
  [セキュリティ設計](security.md)を参照。
- Loki のポート 3100 は loopback のみに公開する。Loki 自体には認証がないため、外部公開しない設計である。
- ログ量が増えた場合は `deploy/loki/loki-config.yml` の `limits_config.retention_period` と `compactor` で調整する。

## セキュアな初期値

**一言でいうと**: 何も設定していない状態が、いちばん安全な状態になるようにしてあります。

| エンドポイント | 認証 | 内容 |
| --- | --- | --- |
| `/healthz` | 不要 | 稼働確認のみ。ホスト情報は含まない |
| `/`、`/api/stats`、`/api/processes` | Basic 認証 | ダッシュボードと表示用データ |
| `/metrics` | Bearer token | Prometheus 収集専用 |

- 資格情報が未設定の場合、ダッシュボードと metrics は `503` で応答し、意図せず公開されません。
- `MONITOR_SHOW_HOSTNAME=false` と `MONITOR_SHOW_USERNAMES=false` が既定です。
- Compose 構成でブラウザ向けに公開するポートは `127.0.0.1` に限定しています。

## Docker Compose で起動

対象は Linux 検証ホストです。`node-exporter` が Linux のホスト情報を読み取るため、Windows / macOS 上の Docker Desktop ではホスト監視結果が同一になりません。

```bash
git clone https://github.com/ns7jp/server.git
cd server
cp .env.example .env
openssl rand -base64 32 > deploy/secrets/dashboard_password.txt
openssl rand -base64 32 > deploy/secrets/metrics_token.txt
openssl rand -base64 32 > deploy/secrets/grafana_admin_password.txt
chmod 700 deploy/secrets
chmod 644 deploy/secrets/*.txt
docker compose up -d --build
```

| 画面 | URL |
| --- | --- |
| Server Monitor UI | `http://127.0.0.1:8080/` |
| Grafana | `http://127.0.0.1:3000/` |
| Prometheus | `http://127.0.0.1:9090/` |
| Alertmanager | `http://127.0.0.1:9093/` |
| Loki (内部 API) | `http://127.0.0.1:3100/` |

詳細は [構築・配備手順](deployment.md) を参照してください。

## アプリ単体で起動

開発時も既定では認証が必要です。

```bash
python -m venv .venv
source .venv/bin/activate
pip install -r requirements-dev.txt
export MONITOR_USERNAME=monitor
export MONITOR_PASSWORD='replace-with-a-long-random-password'
export MONITOR_METRICS_TOKEN='replace-with-a-long-random-token'
export MONITOR_NODE_NAME='local-test-node'
python app.py
```

loopback での短時間の UI 開発に限り、`MONITOR_AUTH_DISABLED=true` で UI 認証を無効にできます。`0.0.0.0`（そのマシンの全てのネットワーク宛先で待ち受ける指定。`127.0.0.1` の対義）で待ち受ける環境では使用しません。

## テスト

```bash
pip install -r requirements-dev.txt
python -m compileall app.py tests
pytest
```

GitHub Actions では、API の認証・マスキング・metrics テストに加えて、Grafana dashboard JSON、Docker Compose、Prometheus / Alertmanager / Loki / Alloy 設定、非 root アプリイメージの build を検証します。依存・秘密値・構成のスキャンは `security-scan.yml`、更新提案は Dependabot が担います。

## ディレクトリ構成

```text
server/
|-- app.py
|-- Dockerfile
|-- compose.yaml
|-- deploy/
|   |-- alloy/
|   |-- alertmanager/
|   |-- grafana/provisioning/
|   |-- nginx/
|   |-- prometheus/
|   |-- secrets/
|   `-- systemd/
|-- docs/
|   |-- architecture.md
|   |-- security.md
|   |-- deployment.md
|   |-- backup-restore.md
|   |-- incidents/
|   `-- runbooks/
|-- static/
|-- templates/
`-- tests/
```

## 対応 OS

**一言でいうと**: Ubuntu系とRHEL系（AlmaLinux / Rocky）の両方に、同じ role で対応できます。

国内の商用環境は RHEL 系が多い一方、手元のラボは Ubuntu で組んでいた。
そのため、OS ごとの差分を role 側に閉じ込めた。

| 項目 | Ubuntu 22.04 / 24.04 | AlmaLinux / Rocky 9 |
| --- | --- | --- |
| パッケージ | `apt` | `dnf`（+ EPEL） |
| firewall | UFW（`limit` で SSH を抑止） | firewalld（rich rule の `limit`、既定 ssh service は削除） |
| 時刻同期 | chrony（unit `chrony`） | chrony（unit `chronyd`） |
| 自動更新 | unattended-upgrades | dnf-automatic（`upgrade_type = security`） |
| SELinux | 該当なし | `enforcing` を維持 |
| SSH | `sshd_config` | `sshd_config` + `sshd_config.d/*.conf` の上書き検査 |
| Docker | apt keyring + repo | `rpm_key` + `yum_repository`（CentOS チャネル） |

OS ファミリーごとの値は `ansible/roles/*/vars/<family>.yml` に集約し、
tasks 側は変数だけを見る。未対応の OS ではパッケージを 1 つも入れる前に
`assert` で停止する。

Molecule は `default`（Ubuntu 22.04）と `el9`（Rocky 9）の 2 scenario を持ち、
`ansible-integration.yml` が両方を実コンテナで回す。

```bash
cd ansible/roles/common
molecule test -s default   # Ubuntu
molecule test -s el9       # AlmaLinux / Rocky
```

## 手を動かす演習（B シリーズ）

**一言でいうと**: 監視の外側にある「構築の基礎」を、自分の手で動かして確かめる練習問題です。

監視基盤の外側にある「構築の基礎」を実測するためのラボ。
すべてスクリプトが**実行結果から証跡を自動生成**する
（`docs/drills/logs/<日付>-B-<n>.md`）。判定は期待値との比較結果で、
手で PASS を書き込む余地は無い。1 件でも FAIL があれば終了コードが 0 にならない。

| 演習 | 内容 | 実行 |
| --- | --- | --- |
| B-1 | LVM で VG / LV を作り、容量を使い切り、PV を足して online 拡張する | `sudo ./scripts/labs/lvm-drill.sh` |
| B-2 | Web / AP / DB のどの層で止まっているかを層別 health で絞り込む | `./labs/three-tier/run-drill.sh` |
| B-3 | `pg_dump` / `pg_restore` で復元し、RTO / RPO と内容ハッシュを実測する | `./labs/three-tier/run-restore-drill.sh` |
| B-4 | 静的ルート、`ip_forward`、VLAN ID 不一致を切り分ける | `./labs/routing/run-drill.sh` |

> **B-1 〜 B-4 はすべて実行済み**です。
> [B-1](../docs/drills/logs/2026-08-24-B-1.md) 5 PASS（220M→457M の online 拡張）、
> [B-2](../docs/drills/logs/2026-08-24-B-2.md) 9 PASS、
> [B-3](../docs/drills/logs/2026-08-24-B-3.md) 7 PASS・RTO 0.149 秒、
> [B-4](../docs/drills/logs/2026-08-24-B-4.md) 6 PASS / 3 SKIP-ENV（VLAN 部のみ kernel 都合で未検証）。
> B-1 と B-4 は実行を試みた結果、それぞれ Ansible の版依存と Docker の
> ネットワーク制約で**そのままでは動かない**ことが分かり、直したうえで通しています。
> 経緯は[証跡の索引](../docs/evidence/README.md)に書いています。

`storage` role の安全装置そのものは、専用の negative test が検証する。

```bash
sudo ./scripts/labs/storage-guard-test.sh
```

存在しないデバイス、`/` への mount、既存 filesystem のあるディスクなどを与えて、
**LVM 操作の手前で止まること**を 7 ケースで確認する。

## 手作業でのOS初期構築演習（lab-base01）

**一言でいうと**: 上の B シリーズがスクリプトで自動判定するのに対し、こちらは
**私が空の VM から手作業で Linux を立ち上げ、壊して直した**記録です。

2026-09-07〜08、Hyper-V 上の Ubuntu Server 24.04.4 LTS（論理ホスト名 `lab-base01`）へ、
固定 IP・SSH 鍵認証・sudo・UFW・時刻同期・自動更新を手作業で設定しました。そのうえで
設定不備をわざと起こし、クライアント側の拒否表示とサーバー側のログを照合して復旧させています。
記録は[作業結果・21項目照合・原画像42枚](../docs/evidence/2026-09-08-lab-base01-initial-build.md)にあります。

| 項目 | 内容 |
| --- | --- |
| 判定 | **PASS 14 / PASS-ADAPTED 4 / PARTIAL 2 / NOT RUN 1**、ほかに T-14 代替演習 1 件 PASS |
| 一次資料 | 操作中に私が残したスクリーンショット 42 枚（原画像を無加工で保存、SHA-256 付き） |
| 主な確認内容 | SSH の socket 起動と service 表示の違い、ホスト鍵不一致の警告と指紋照合、鍵登録の失敗と再試行、再起動直後の NTP 未同期、SSH 設定復元後の接続タイムアウトからの復旧 |

**この演習の境界**（記録本体にも同じ内容を明記しています）:

- Ansible も本リポジトリのコードも使っていません。`site.yml` / `foundation.yml` の適用とは別です
- 監視ラボの構築案件 `SM-LAB-001` の受け入れではありません
- AI が手順案内・画像の読取り・記録の編集を支援しました。AI が VM へ接続して試験を代行した記録ではありません
- **「教材どおり 21/21 PASS」ではありません。** 代替演習の PASS を元の項目へ加算していません
- 5 秒タイムアウトの定量条件、ISO のハッシュ一致、初期 OS 導入の全過程は未採録です
- 独力での再現、第三者への引き渡し、長期稼働は `NOT RUN` です

同じ VM ではこの後、**Docker 最小構成の起動演習**（2026-09-08）を実施しています。
Docker Engine / Compose を導入し、指定 SHA の作業ツリーで pytest 167 件、app と nginx の 2 サービス起動、
未認証 401 と Basic 認証つき 200、Nginx の計画停止と手動再開、撤去までを確認しました。記録は
[Docker 最小構成の起動・認証・停止再開](../docs/evidence/2026-09-08-lab-base01-compose-practice.md)にあります。
**起動したのは app と nginx の 2 つだけ**で、Prometheus / Grafana / Alloy / Loki / Alertmanager の起動、
Ansible 適用、D-1、AWS は `NOT RUN` です。

Ansible を使った手元 VM への基盤構築は、これとは別に
[2026-09-04 の Ubuntu](../docs/evidence/2026-09-04-ansible-foundation-build.md)・
[AlmaLinux](../docs/evidence/2026-09-04-ansible-foundation-el9-build.md)の記録があります。
Windows Server の手作業構築（AD・WSUS、2026-09-01〜08）の記録は、上の
[AD 構築案件パック](build-package-ad/README.md)・[WSUS 構築案件パック](build-package-wsus/README.md)の行と
[検証証跡台帳](../docs/evidence/README.md)にあります。

## AI の利用について

このリポジトリの文書とコードには AI 支援を使っています。範囲は次のとおりです。

| 使っている範囲 | 具体例 |
| --- | --- |
| 文書の構成・整形・調査 | README、設計書、ランブックの下書きと推敲 |
| **実装コードの生成** | Ansible role、Terraform module、CI workflow、テスト、ラボの雛形 |
| コードレビュー、リンク・表記の確認 | PR 上でのレビューと修正提案 |

`git log --no-merges` で数えると、作者名または本文（Co-Authored-By など）に Claude か Codex が入っているコミットは
**355 件中 285 件**（Claude 220、Codex 84。両方が入ったコミットがあるため内訳の合計は一致しません）です（2026-09-28 時点）。
プロフィール側は 211 件中 133 件、サイト側は 171 件中 53 件で、
**AI 支援はこのリポジトリに限りません**（ポートフォリオ全体の前提は
[プロフィール README](https://github.com/ns7jp/ns7jp/blob/main/README.md#3-つの前提ai-の利用を含む)に書いています）。

**AI が生成した手順や説明は、私が実行・理解するまで実績にしません。**
機密情報のマスク、技術選定の最終判断、面接での説明は私が担当します。

**証跡の実行環境は、次のように区別しています。** B-1〜B-4（2026-08-24）は
AI 支援セッションの作業環境上で実行しました。独立した物理／VPS ホストでも、
私の手元の WSL2 でもありません。各証跡ファイルの「実施環境」欄には、採録時の `uname` を
そのまま残しています。2026-08-18 の可観測性の記録と 2026-08-19 の試験仕様書・結果票には、実行者を明記しています。
同じ時期の WSL2 上の [D-1 の記録](../docs/drills/logs/2026-08-19-D-1.md)と[二セグメント障害ラボの記録](../docs/evidence/2026-08-19-network-drill.md)には、実行者の記載がありません。

仮説を外した経緯を含む一次記録は、プロフィール側の
[学習の一次記録](https://github.com/ns7jp/ns7jp/blob/main/LEARNINGS.md)にあります
（**私だけが編集するファイル**）。実行して見つかった欠陥は
[欠陥台帳](../docs/evidence/defects-found.md)に 1 件ずつ記録しています。

## 2026-09-27〜28の新ラボ記録

[新しいHyper-Vラボ](../docs/evidence/2026-09-28-new-hyperv-lab-operations.md)では、本人の承認を受けたCodexがUbuntu10サービスの起動とOS再起動後33項目を確認しました。0・1・6時間の点検はありますが、欠測・時刻不一致があり、24時間前に本人の指示で終了したため24時間試験は未完了・未合格です。新AD・WSUS・復元先VMの準備段階と未確認範囲も記録しています。このAI実行記録を、前節の本人による実習・独力再現には加算しません。

## 現在の制約と次の拡張

**一言でいうと**: いまできていないことと、その理由を正直に並べています。

- 単一ホストの検証構成であり、監視基盤の冗長化は対象外です。
- **常時稼働の実績はまだ確立していません。** 新しいローカルVMで再起動後の確認は行いましたが、24時間試験は未完了・未合格です。72時間確認、Slack実配信、実DNS/TLS、インターネット越しのfirewallは未実施です。対象ホストの正式な受け入れ手順と、結果票を自動生成する仕組みは
  [10 立ち上げと受け入れ試験](build-package/10-host-bringup-and-acceptance.md)
  に用意しています。
- AlmaLinux / Rocky 9 対応は role と Molecule scenario です。**Molecule `el9`
  は 2026-08-25 に [実行証跡](https://github.com/ns7jp/server/actions/runs/32811100007)
  を採録しました**（common / docker 両 role、コンテナ上での検証）。実機の
  AlmaLinux ホストへ `site.yml` を適用した証跡はまだありません。
- **B-1 〜 B-4 は実行した証跡がありますが、実行環境は AI 支援セッションの
  作業環境です**（B-1 は qemu 上の Ubuntu 24.04 ゲスト、B-2 / B-3 は Docker
  コンテナ、B-4 は network namespace）。独立した物理／VPS ホストや、
  私の手元の WSL2 での再実行証跡ではありません。ラボ環境の演習なので、
  物理ディスク、物理スイッチ、VLAN 対応スイッチの設定は対象外です。B-4 の VLAN 部は kernel が `CONFIG_VLAN_8021Q`
  を有効にしている環境でのみ実行でき、証跡を採った環境では未検証（`SKIP-ENV`）
  です。
- AWS Terraform は構成コードを実装済みですが、AWS上のapply / destroy、費用、復元試験の実測証跡はまだありません。
- `site.yml`一括構築・冪等性、runner内network/UFW/待受、backup restoreは[2026-08-22の自動E2E](../docs/evidence/2026-08-22-full-stack-e2e.md)でPASSです。
  ただしGitHub runner imageにはDocker等が事前導入されていました。そのため、最小OSからの導入証跡とはしません。
  実管理端末・組織DNS・cloud firewallを含むproduction相当のnetwork証跡とも区別します。
- Slack 通知は Webhook 秘密値をコミットしないため、`compose.slack.yaml.example` を重ねて利用環境で有効化する方式です。
- 次の拡張候補は、外部 probe、中央 telemetry、SSO / VPN 連携、リモートストレージへの長期 metrics 保存です。

## License

MIT License

## Author

島田則幸 (Noriyuki Shimada)
