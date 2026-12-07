# 検証証跡台帳

このディレクトリは、設計資料や構成コードが存在することと、実環境で確認した結果を
混同しないための台帳である。実行していない検証を成功実績として記載しない。

## 主要な記録

採用ご担当者さまに最初に見ていただきたい 3 本です。いずれも AI の手順案内を受けながら、本人が手元の Hyper-V 上の VM を操作して確認しました。

3 本とも本人提供の原画像とハッシュを収録しています。連続した生ログや独力再現の記録ではなく、各記録に画面で確認できた範囲を示しています。

| 題材 | 記録 | 何を示すか |
| --- | --- | --- |
| Ubuntu の SSH 設定不備からの復旧 | [初期構築](2026-09-08-lab-base01-initial-build.md)・[原画像](screenshots/2026-09-07-08-lab-base01/README.md) | 構文検査の終了コード 255 → 0 と SSH 鍵接続の確認 |
| 数値監視と停止検知 | [数値監視](2026-09-08-lab-base01-monitoring-practice.md)・[原画像](screenshots/2026-09-08-lab-base01-monitoring/README.md) | 5 サービスの部分構成で収集状態 1 → 0 → 1。通知・自動復旧はこの回の対象外 |
| アプリの自動再起動 | [D-1](2026-09-08-lab-base01-d1-practice.md)・[原画像](screenshots/2026-09-08-lab-base01-d1/README.md) | 再起動回数 0 → 1、HTTP 復帰 2 秒、後続 healthy。1 回の限定的な計測 |

補足の失敗事例は、[AD の System State 復元](2026-09-02-ad-restore-drill.md)（翌日に SYSVOL 欠損が判明、修正手順の実機再試験は未実施）と、[WSUS の SIT-04 / SIT-06 調査](2026-09-08-wsus-sit04-sit06-root-cause.md)（過剰承認の仕組みを確認、空の絞り込みになった原因は未確定、通し再試験未実施）です。両記録の画像・生ログは未収録で、原因推論の担い手の区別も各記録の冒頭に記載しています。

そのほかの主要な記録（2 台目の DC、計画停止、WSUS 構築、Ansible 基盤構築、CI の E2E・性能試験など）は、この下に日付順で並べています。

## 2026-11-20：Codex による Nginx の停止・復旧演習

[Web の入口とアプリ内部の応答比較](2026-11-20-cloud-nginx-recovery.md)。専用の2サービス構成で、Nginx 停止中もアプリ内部が HTTP 200 を返し、再開後には同じ入口経由でトップページが再び開くことを確認しました。測定は Codex が担当しました。[本人が模擬の問い合わせで最初に確かめたいこと](2026-11-20-cloud-nginx-recovery.md#模擬の問い合わせへの本人回答)も掲載しています。

## 2026-11-10：KVM上のAD・クライアント連携と部署別アクセス制御

[本人実習の確認結果と未確認範囲](2026-11-10-kvm-ad-client-access-gpo.md)。AIの案内に沿った本人操作で、AD・クライアント連携、部署別共有の作成／読取りと他部署拒否、部署別ドライブ配布、異動後のグループ・ドライブ・共有アクセスの切替、無効化後のログイン拒否を投稿画面で確認しました。自動ロックと解除時パスワード要求は本人報告で確認し、実測時間は未計測です。ドライブ対象化の識別子修正と、異動時の明示的な再ログインも記録しました。内部識別情報・具体的な構成値・原画像・生ログは掲載せず、独力再現・全運用試験完了とは区別します。日付は記録整理日で、各操作の正確な実施日時は未採録です。

## 2026-11-06：本人操作による Nginx 停止・復旧と通信経路の確認

[Nginx の計画停止・手動復旧と確認範囲の説明](2026-11-06-nginx-guided-recovery.md)。AI の案内に沿って本人が操作し、HTTP 200→停止中の接続失敗（終了7）→再開直後の応答なし（終了52）→再確認で200・終了0を確認しました。停止中も app healthy を確認し、nginx -T の転送設定で /healthz が app:5000 へ渡ることを確認。本人の説明と AI の補足を分けて記録しています。実機日時・コード版・画像原本・生ログは未採録で、独力再現・今回の監視通知の実績とは区別します。

## 2026-11-05：KVM 本人実習でGrafana表示・Loki検索を確認

[Grafanaの数値表示とLokiのログ検索](2026-11-05-kvm-grafana-loki-practice.md)。AIの案内に沿った本人操作で、Grafanaの収集状態1・CPU/メモリ指標、目印付きNginxログの検索1件（GET・401）、各ツールの役割の回答を確認しました。最終画面はコードd4004ec・Git差分表示なし・10サービスUp・app healthy、メモリavailable 2.9 GiB・ルート空き12 GiB。画像原本・生ログ未収録。独力再現・長期稼働・復元試験とは区別します。

## 2026-11-05：KVM 本人実習で監視・通知・手動復旧を確認

[同じKVM構成での監視・ローカル通知の記録](2026-11-05-kvm-monitoring-notification.md)。本人がAIの案内に沿って監視値1→0→1、app停止に伴うFIRING受信、手動復旧後のRESOLVED受信を確認しました。最終確認はapp healthy・HTTP 200・app up=1・probe_success=1。通知履歴のVM内保存は終了0。画像原本・受信JSONはリポジトリ未収録で、外部通知・独力再現・長期稼働の実績とは区別しています。

## 2026-11-05：KVM 上で本人が停止・手動復旧を実施

[KVM 上の Ubuntu の本人操作記録](2026-11-05-kvm-guided-recovery.md)。AI の案内に沿って app / nginx を起動し、正常→nginx停止→手動復旧を確認しました。再開直後の curl 終了56も残し、再確認で HTTP 200・終了0を確認。本人は通信が通るサービス、停止中にアクセスできない理由、復旧判断の根拠を回答しました。独力再現・監視通知の実績とは区別し、原画像・生ログはリポジトリ未収録です。続けて、認証なしのトップ画面・metricsの401と、正しいBasic認証でのapi/statsの200も確認しました。

## 2026-11-05：AI による同一構成の停止・通知・復旧確認

[クラウドの独立5サービス構成での実測](2026-11-05-cloud-monitoring-cycle.md)を追加しました。
Codex が app を計画停止し、HTTP 502・収集失敗・既存ルールによる FIRING 受信を確認。
手動再開後に HTTP 200・収集復帰・RESOLVED 受信まで同じ構成で確認し、検証用リソースを撤去しました。
実測 JSON・実行ログ・設定・再実行スクリプトを収録しています。
本人の VM 操作・独力技能・Slack の実通知・監視全体の実績には加算しません。

## 2026-10-31：再起動後の app / nginx 復帰確認

[再接続後の2サービス稼働と HTTP 200](2026-10-31-ubuntu-practice01-reboot-check.md)を追加しました。
AI の手順案内を受けた本人操作で、Docker の自動起動設定・コンテナの restart policy を事前確認し、再接続後に Docker active・app healthy・nginx 稼働・curl終了0を確認しました。
IP が変わったため新しい接続先で SSH に接続した経緯も記録しています。原ログは本人の手元にあり、本文・ハッシュの独立照合、監視全体・長期稼働の確認は未実施です。

## 2026-10-31：本人操作による Nginx 停止・手動復旧の再確認

[Tera Term からの起動・停止・手動復旧と説明の確認](2026-10-31-ubuntu-practice01-guided-recovery.md)を追加しました。
AI が手順を案内し本人が操作して、HTTP 200→接続失敗（curl終了7）→HTTP 200、停止中の app healthy を確認しました。
理由は当初分からず、AI の説明後に停止対象と復旧確認の根拠を回答しました。本人の独力再現・初見障害の切り分け、ライブデモ全体の合格には数えません。
原画像・生ログはリポジトリ未収録で、本人の手元のログとの照合は未実施です。

## 2026-10-01：ubuntu-practice01のDocker準備とNginx手動復旧

[Docker導入・2サービスの認証確認・計画停止と手動再開](2026-10-01-ubuntu-practice01-nginx-manual-recovery.md)を記録しました。
本人がAIの手順案内を受けて操作し、200・401・認証付き200、Nginx停止中の接続失敗、再開後200、
終了時の両サービス停止を会話内の画像で確認しました。本人による入口の役割の説明も収録しています。
対象版は `a31c051`、支援区分は `ai-assisted`。原画像・生ログはリポジトリ未収録です。
独力再現、自動復旧D-1、監視全体・長期稼働の実績には数えません。

## 2026-09-30：新規 Ubuntu VM と SSH 鍵認証

[新規VMの準備・公開鍵登録のBOM調査・接続成功報告](2026-09-30-ubuntu-practice01-ssh-key-auth.md)を記録しました。
AIが手順と切り分けを案内し、本人が操作した実習です。権限・鍵読取りエラー・行頭BOMは会話内の画面で確認しました。
修正案内後の接続成功は本人報告で、成功画面・修正後の出力は未採録です。画像原本はリポジトリに収録していません。
独力再現、固定IP・UFW・時刻同期の設定、サーバー側のパスワード認証無効化は未完了です。

## 2026-09-27〜28：AI が実行した新 Hyper-V ラボ

[新ラボの実行記録](2026-09-28-new-hyperv-lab-operations.md)に、旧 VM が失われた後の再構築から観測終了までを採録しました。本人の承認を受けた Codex による操作・判定であり、上の「本人が VM を操作した」記録や独力実績には加算しません。

Ubuntu10サービスと OS 再起動後33項目、0・1・6時間の点検は確認済みです。12件の観測記録の間には2つの長い間隔があり、時計の不一致も確認されました。24時間前に本人の指示で終了しており、**24時間試験は未完了・未合格**です。新AD・WSUS・復元先VMの部分結果、未実施範囲、公開用に項目を選別したJSONと原記録のハッシュも同じ記録から参照できます。過去のAD・WSUSの判定は変更していません。

## 練習ログ

2026-09-09〜15 の Ansible / Git の細かな練習 51 件は、[練習ログ](practice/README.md)（`docs/evidence/practice/`）へ分けました。記録の本文と判定は変えていません。

## 2026-09-17：性能 CI 保存結果の再評価

[集計修正後の再試験](2026-09-17-performance-rerun.md)では並列4のHTTP502を正しくFAILとして検出。
続く[接続再利用の比較](2026-09-17-upstream-keepalive-comparison.md)では、測定値とDNS・認証・復旧試験を対象版に結び付けて確認できます。

[原本・測定条件・再計算・未確認範囲](2026-09-17-performance-ci-analysis.md)を保存。
HTTP 502 の集計漏れを検出し、並列4/8はHTTPを含む失敗率1%の基準でFAILと再判定した。
GitHub Actionsの当時の成功表示は履歴として維持する。AI支援による分析であり、本人の独立再現ではない。

## 2026-09-08：lab-base01のAnsible入門

[ローカルのファイル管理でchanged2→0→1を確認](2026-09-08-lab-base01-ansible-intro-practice.md)した記録を原画像4枚付きで追加。
Ansible core2.16.3で初回作成・再実行・手動変更の修正を確認した。**ホーム内の2タスクの入門演習**であり、
foundation.yml/site.yml・OS設定・リモートホスト構築・全ロールの冪等性はNOT RUN。
提示Playbookと実行ファイルの同一性、本人の独力説明は未確認として区別する。

## 2026-09-08：lab-base01のD-1アプリ自動復旧

[アプリ再起動0→1・HTTP復帰2秒・後続healthy確認](2026-09-08-lab-base01-d1-practice.md)を原画像4枚付きで追加。
本人の手元VMでPID変化とHTTP200/healthyを確認し、2コンテナ・3ネットワークを撤去した。
**2秒はスクリプトの秒単位HTTP復帰計測で、healthy到達時間や本番RTO保証ではない。**
監視通知・全構成・別ホスト復旧・反復試験はNOT RUN。実行コマンド等の画面未採録部分を明記。

## 2026-09-08：lab-base01のLokiバックアップ・別ボリューム復元

[停止中のアーカイブ取得と別名volumeからのログ2件検索](2026-09-08-lab-base01-restore-practice.md)を原画像7枚付きで記録。
元volumeをreadonlyでバックアップし、復元先を/lokiに使う確認用Lokiの3110番から過去ログ2件を取得。
確認用コンテナを撤去し、元/復元先volume・archiveを保管。**同一VM内の復元で、別ホスト災害復旧ではない。**
全データの完全性・RTO/RPO・外部保管はNOT RUN。展開コマンド等の画面未採録部分を区別する。

## 2026-09-08：lab-base01の保存ログ再読込み

[Loki/Grafanaだけの再作成と過去ログ2件の再表示](2026-09-08-lab-base01-persistence-practice.md)を原画像5枚付きで追加。
コンテナがない状態と4ボリューム残存を確認してから2サービスを作り直し、前回と同じログ2件を再表示、
終了後も4ボリュームが残ることを確認した。**同じホストのボリューム再利用であり、バックアップ復元ではない。**
全データの完全性・Prometheus/Alloyの保存データ再読込み・長期保持はNOT RUN。

## 2026-09-08：lab-base01の6サービスログ監視

[Loki・Alloy・Nginxのログ生成とGrafana検索](2026-09-08-lab-base01-loki-practice.md)を原画像7枚付きで追加。
目印loki-firstを含むGET/401ログ2件と、6コンテナ・4ネットワークの撤去を確認した。
メモリ2GiBの部分構成であり、全10サービス・保存ログ再読込み・外部通知・自動復旧はNOT RUN。
Exploreの入力欄が空だった経緯と、未採録の実行SHA・トンネル終了も区別する。

## 2026-09-08：lab-base01の5サービス数値監視

[Prometheus収集・Grafana表示・手動停止と収集復帰](2026-09-08-lab-base01-monitoring-practice.md)を原画像10枚付きで記録。
メモリ2GiBのため5サービスに限定し、up=1、メモリ指標、ダッシュボードの1→0→1、撤去を確認した。
**全10サービス・Lokiログ・外部通知・自動復旧・長期稼働はNOT RUN**。
SSHトンネル終了、クリップボード後片付け、ボリューム再読込みは未確認として区別する。

## 2026-09-08：lab-base01のDocker最小構成演習

[メモリ・LVM調整、Docker導入、app/nginxの起動・認証・停止再開](2026-09-08-lab-base01-compose-practice.md)を記録した。
本人の手元VM、教材SHA `1e5b3335cdf0d8ca7d0726b4411792be9f38c73a`でpytest 167件成功、
2サービスのHTTP確認と手動停止・再開・撤去を原画像17枚に対応付ける。
**監視全体・Ansible・D-1・Windowsブラウザ表示はNOT RUN**。本人による説明の再確認は未実施。
記録の追加基点mainやCI結果を、VMでの試験対象SHAと混同しない。

## 2026-09-07〜08：手元VMのLinux初期構築演習

[lab-base01の作業結果・21項目照合・原画像42枚](2026-09-08-lab-base01-initial-build.md)を追加した。
本人のHyper-V上で固定IP、SSH鍵認証、sudo、UFW、NTP、自動更新、設定不備からの復旧を確認。
判定はPASS 14 / PASS-ADAPTED 4 / PARTIAL 2 / NOT RUN 1と、T-14代替演習のPASS 1件。
5秒タイムアウトの定量条件は未採録、T-14の/var全体枯渇はNOT RUN、T-18はWindows ACL版。
**監視ラボのSM-LAB-001、Ansible、CI、第三者への引き渡しとは別の演習**であり、
下記の既存案件のNOT RUNや受け入れ判定をこの記録で上書きしない。

## 2026-09-04：Ansible自動化基盤構築案件（SM-ANS-001）の作業結果・引き渡し報告

[`ans-01`への`foundation.yml`初回構築の作業結果・引き渡し報告書](2026-09-04-work-result-SM-ANS-001.md)を追加。
フェーズ1必須ID（AFUT-01〜05、AFIT-01〜05、AFIT-07、AFST-01〜05）16/16すべて`PASS`
（結果票本体は[2026-09-04 Ubuntu構築結果票](2026-09-04-ansible-foundation-build.md)）。
残るBLOCKED/NOT RUNはフェーズ2項目と任意項目のみ。**ラボ範囲での引き渡しで、組織環境への引き渡しはNOT RUN。**

## 2026-09-04：DHCPサーバー案件（SM-DHCP-001）のサンドボックス代替検証・作業結果

[AI支援セッションのサンドボックスコンテナ上での`dhcp_server` role実測に基づく作業結果・引き渡し報告書](2026-09-04-work-result-SM-DHCP-001.md)を追加。
DHCPプロトコル動作とroleの機能面（DUT-01〜03/05、DIT-01〜09/11、DST-02/06、DNW-01/02/04〜06/08/09）は
22/22実測`PASS`（詳細は[結果票](2026-09-04-dhcp-build-validation.md)）。
**本パックの正本（VM/実機での実演）ではなく、それを補う追加証跡。** `common` role未適用、systemd/AppArmor/監視統合はこのサンドボックス環境の制約で`NOT RUN`／`BLOCKED`。

## 2026-09-04：Zabbix監視案件のサンドボックス代替検証

[AI支援セッションのクラウドsandboxコンテナ上での構築・試験結果票](2026-09-04-zabbix-build-validation.md)を追加。
`zbx-01`・`monitor-01`に相当する実VM・実ホストは用意していない。組織ポリシーによりDocker Hub・
`repo.zabbix.com`へのegressがブロックされ、Zabbix本体・Agent2のcontainer image/パッケージを取得できなかったため、
これに依存するZIT-01〜09の大半・ZST-01/02・ZNW-01〜09は引き続き`NOT RUN`。
Ubuntu標準aptアーカイブだけで完結する範囲（SSH強化、UFW、DOCKER-USER chain、実PostgreSQLへのbackup/restore実データ検証）
のみZUT-01〜03・ZST-03・ZST-04相当を実機で`PASS`。

## 最初に読む：証跡の範囲（2026-09-05 整理）

この台帳は、日付付きの実測を追加してきた索引です。「実装済み」「記録された環境で検証済み」
「自分が実行・習得済み」を同じ意味で使いません。過去の PASS は当該環境・commit の結果です。

| 確認したいこと | 対応する証跡と限界 |
| --- | --- |
| Linux の監視全体を自動構築・復旧・復元できたか | [2026-08-22 E2E](2026-08-22-full-stack-e2e.md)。当該 commit の使い捨て Ubuntu runner 上の結果で、最新差分・永続環境の実測ではない |
| 手元 VM に Ansible で基盤を構築したか | [2026-09-04 Ubuntu](2026-09-04-ansible-foundation-build.md)と[AlmaLinux](2026-09-04-ansible-foundation-el9-build.md)。`foundation.yml` の `common` / `docker` role が対象。監視全体の `site.yml` は別 |
| AlmaLinux は新規・最小公開で検証したか | 上の AlmaLinux 記録は再利用 VM。role 適用・冪等性を確認したが、新規構築・最小公開の受け入れ証跡には未到達 |
| AD・DHCP 等の個別案件を確認したい | 下表の各日付付き結果票で環境・対象 ID・未実施を確認。主ラボの実績と合算しない |
| 自分も同じことができるか | [初心者実習](../../archive/beginner-learning-guide.md)を実行し、[自分用の記録](templates/beginner-practice-record.md)に実結果を残して確認する |

この 2026-09-05 の整理は文書の案内更新です。新しい Linux / Docker / Ansible 実機試験を実施した記録ではありません。

## 既存検証の要約（基点 2026-08-27、追加結果は下表）

2026-08-27、現行 `main` の `b97ccbc30b6c57cbf13bc283bdf0ffbbb4313083` を基点とする
作業ツリーで、[Windows ローカル静的・単体検証](2026-08-27-local-static-validation.md)を実施しました。
pytest、Python compile、tracked shell script 15 本の構文、dashboard JSON 2 件、YAML 100 件、
追跡 secret file の境界を確認しています。この作業ツリーは文書・test追加を含む **dirty tree** であり、
Linux / Docker / Ansible / Terraform runtime は `NOT RUN` です。過去の E2E を現行差分の実測へ読み替えません。

**Ansibleロール単体だけでなく、`site.yml`によるhost全体の新規構築・冪等性、
監視stack、認証、network/UFW、D-1、backup restore、使い捨てrunner上のGit-mode
構成commitロールバックまで実測証跡があります。**
[2026-08-22 Full-stack E2E](2026-08-22-full-stack-e2e.md)では、使い捨てUbuntu 24.04 runner上で
23 IDをすべてPASSとして採録しました（[Actions run 32563104045](https://github.com/ns7jp/server/actions/runs/32563104045)）。
PR #74のmain merge commit `43d36ee674f090108153b09451e825e3383494c1`でも5 workflowを再確認し、
さらにPR #75のruntime変更最終commit `7622a9da974f694ae75e0173135923701be9e5a5`では、
[Full-stack E2E run 32572409469](https://github.com/ns7jp/server/actions/runs/32572409469)を
含む5 workflowがすべてsuccessとなりました。後者ではDocker API proxyのGET成功・POST拒否・
Loki log到達、`directory` modeのtracked archive / sync、初回適用`changed=30 / failed=0`、2回目
`changed=0 / failed=0`まで実測しています。PR #75時点では`git` modeのremote fetchから配備までが
`NOT RUN`でしたが、2026-08-23の[run 32611251044](https://github.com/ns7jp/server/actions/runs/32611251044)で
候補SHAの配備から旧SHAへのrollbackを実測しました。commitごとの区別・境界は
[2026-08-22 E2E証跡](2026-08-22-full-stack-e2e.md#pr-75-hardening後の再検証)と
[Git-mode rollback証跡](2026-08-23-change-CI-GIT-ROLLBACK.md)に記録しています。

> **履歴（2026-08-21時点）:** 当時はAnsible各ロール、WSL2上の監視stack、D-1、
> 二セグメント障害ラボまでが実測済みで、`site.yml`一括構築（IT-01/02）、runner内
> network/UFW（IT-12）、backup restoreは未採録でした。この履歴を示す
> [2026-08-19結果票](2026-08-19-build-validation.md)は後から上書きしていません。

AlertmanagerからSlackへの実配信、D-2、AWS適用、72h確認、実管理端末・組織DNS・cloud firewallを含むproduction相当のnetwork検証は、現在も `NOT RUN` です。
新しいローカルVMでの再起動は [2026-09-27〜28のAI実行記録](2026-09-28-new-hyperv-lab-operations.md)に部分実測を追加しましたが、24h試験は未完了・未合格です。使い捨てrunnerの結果と合算せず、常時稼働ホストや本人の独力再現の実績にも読み替えません。

**AlmaLinux / Rocky 9 対応（role と Molecule scenario）、B-1〜B-4 の構築演習
（LVM、3 層構成、DB 復元、L2 / L3）を追加しました。**
B-1〜B-4 は 2026-08-24 に実行し、証跡を採録済みです（下表）。
ただし**実行環境は AI 支援セッションの作業環境**で、B-1 は qemu 上の Ubuntu 24.04
ゲスト、B-2 / B-3 は Docker コンテナ、B-4 は network namespace です。
**独立した物理／VPS ホストや、本人の手元 WSL2 での再実行証跡ではありません。**
各証跡ファイルの「実施環境」欄に、採録時の `uname` をそのまま残しています。

**監視サーバー1台がN台をscrapeする実演（IT-13）と、`storage-guard-test.sh`
安全装置negative test（ST-06）の実行証跡を追加しました。**
どちらも2026-08-25、`full-stack-e2e`のephemeral VM（GitHub-hosted runner、
device-mapperあり）上で実測しています
（[run 32816412328](https://github.com/ns7jp/server/actions/runs/32816412328)、
main `774d71c`）。IDは`06-test-specification.md`の公式番号体系とは別に、
`run-full-stack.sh`内で完結する固有IDです。

現在の `python-check.yml` は追跡済み shell script 全体の `bash -n` と shellcheck、pytest 等を定義しています。
安全装置の実行テスト ST-06 は上記の Full-stack E2E に記録があります。
B-1〜B-4 の各演習実測は下表の環境で行ったもので、これらの静的検査と区別します。

AlmaLinux VM の `foundation.yml` 適用は 2026-09-04 に記録済みですが、
監視全体の `site.yml` 適用は別の範囲で `NOT RUN` です。

**Molecule `el9` シナリオは 2026-08-25 に実行証跡を採録しました**
（[run #14](https://github.com/ns7jp/server/actions/runs/32811100007)、
main `5480662`、common / docker role の el9 scenario ともに成功）。
初回実行（[run #9](https://github.com/ns7jp/server/actions/runs/32809471372)）
は 3 件の実欠陥に阻まれて失敗し、1 件ずつ実行して直しました。
[欠陥台帳](defects-found.md) に追加しています。実機の AlmaLinux / Rocky 9
ホストへの適用ではなく、コンテナ（`geerlingguy/docker-rockylinux9-ansible`）上の
検証です。

| 区分 | 状態 |
| --- | --- |
| 現行作業ツリーのローカル静的・単体検証 | ✅ [2026-08-27](2026-08-27-local-static-validation.md)：pytest 149件、compile、shell 15本、JSON 2件、YAML 100件、secret追跡境界をWindowsで確認。基点は`b97ccbc` + 未コミット差分。Linux runtimeは**NOT RUN** |
| CI による自動検証 | ✅ 継続的に実行中（構文・設定整合・依存脆弱性・秘密値混入・バックアップスクリプト） |
| 現行mainのMolecule / Backup再検証 | ✅ [2026-08-23](2026-08-23-current-main-ci-refresh.md)：4 roleとbackup archive smokeを`59aa88e`で再実行。AWS jobは設定なしでskip |
| Full-stack E2E | ✅ [2026-08-22](2026-08-22-full-stack-e2e.md)：新規構築、2回目`changed=0`、11 containers、認証、Docker API proxy、local通知、network/UFW、D-1、3-volume restoreを23/23 PASS |
| Ansible ロールの適用・冪等性・検証 | ✅ **4 ロール完走**（[2026-08-17](2026-08-17-molecule.md)、Ubuntu 22.04 コンテナ） |
| 監視スタック全体の起動（Grafana / Loki） | ✅ [2026-08-18](2026-08-18-local-observability.md)。local webhook通知は[2026-08-22 E2E](2026-08-22-full-stack-e2e.md)、Slack実配信は**NOT RUN** |
| D-1 復旧演習の実測 | ✅ [2026-08-19](../drills/logs/2026-08-19-D-1.md) RTO 13秒 / [2026-08-22 E2E](2026-08-22-full-stack-e2e.md) RTO 1秒。D-2は**NOT RUN** |
| 二セグメント障害ラボの実測 | ✅ [2026-08-19](2026-08-19-network-drill.md)（障害注入→切り分け→復旧、PASS） |
| ネットワーク切り分けの一次メモ | ✅ [2026-08-21](2026-08-21-network-firstlook.md)：公開port不成立を切り分け。2026-08-22に内部segmentを維持した`host-access`構成へ修正し、E2Eでloopback bind / namespace遮断 / SSH tunnelを確認 |
| ephemeral VM の network / UFW | ✅ [2026-08-22](2026-08-22-full-stack-e2e.md)：`NW-01〜09` / `IT-12` / `ST-01,04` PASS |
| 監視サーバー1台がN台をscrapeする実演 | ✅ [2026-08-25](https://github.com/ns7jp/server/actions/runs/32816412328)：`full-stack-e2e` の ephemeral VM 上で、2台目の node_exporter を実行時に internal network へ attach し、Prometheus が名前解決だけで `up=1` に切り替わることを `run-full-stack.sh` 内 ID `IT-13` として実測（main `774d71c`） |
| 独立した管理端末・対象hostでの network / UFW | ❌ **NOT RUN**（[手順](../../archive/build-package/09-network-validation-procedure.md)と[結果票テンプレート](templates/network-host-validation.md)のみ） |
| AD DC（`ad-dc01`）の構築・試験 AUT-01〜04 / AIT-01〜08,10,11 / AST-01〜08 | ✅ [2026-09-01〜02](2026-09-01-ad-build-validation.md)：フォレスト作成、OU/パスワードポリシー、System Stateバックアップ、ADごみ箱復元、サービス停止復旧(RTO 0.9秒)、再実行安全性、LDAP署名/SMBv1/監査/特権グループ/Firewall を実機で **22/22 PASS**。AIT-09(中央Prometheus scrape)は**BLOCKED**。AUT-01で手順書のコードブロック1件の構文誤りを発見し修正 |
| AD DC 2台目追加とレプリケーション実測 | ✅ [2026-09-03](2026-09-03-ad-second-dc-replication.md)：`ad-dc02` を追加し、NTDS 複製 5 パーティション失敗 0、SYSVOL 初期同期成功、**サイト内レプリケーション遅延 17.8 秒**を実測。**FSMO 移譲**でフォレストレベル2役割を dc02 へ分離（0.238秒、両DCの認識一致・複製双方向を確認）。dc02 を要塞化し、**GPO 化したセキュリティ設定 3 件が新規 DC へ自動継承されること**を検証（LAB-12 の是正が正しかったことの実証）。その過程で、dc01 の SYSVOL から `scripts` フォルダーと Default Domain Policy（DDP）の `gpt.ini`・`GptTmpl.inf` が欠けていたこと（**いずれも単一 DC では無症状**、`gpt.ini` の欠損は GPO が 1 件も適用されない状態）を発見（LAB-16〜22）。欠損の原因は、前日の System State 復元を唯一の DC なのに `-authsysvol`（SYSVOL の権威復元）なしで実行したことが最有力の仮説で、DFSR の退避フォルダー（`DfsrPrivate`）やイベントは確認しておらず未確定。行った対処は `scripts` の作成と `gpt.ini` の手書き再作成による**応急処置**で、GPO の適用は再開したが、パスワードポリシーの正本である DDP の `GptTmpl.inf` は**欠けたまま**（正規の復旧は `Restore-GPO` または `dcgpofix` で、未実施。2026-09-28 訂正）。日次バックアップのスケジュール実行が実際に動作していたことも確認（`LastTaskResult: 0`、ただし実行時刻は起動後キャッチアップ、所要は負荷競合で 24分→64分）。**dc02 のフェーズ1相当設定も完了**（要塞化・windows_exporter 0.31.8・System State バックアップ 27分4秒） |
| AD DC 1台停止時の可用性試験 | ✅ [2026-09-03](2026-09-03-ad-dc-outage-drill.md)：`ad-dc01`（ドメインレベル3役割の保持DC）を計画停止し、`ad-dc02` 単独での継続性を実測。**DNS・LDAP・Kerberos・GC・新規オブジェクト作成は継続**、**PDCエミュレータ/RIDマスター固有の操作（GPMC等）のみ縮退**（RPCタイムアウト27秒。`-Server`明示指定で回避可能）。dc01復帰後、**ディレクトリ完全収束まで18分31秒**（サービス復旧は4分51秒）。DNSサービス復旧だけでは複製が自然収束せず`repadmin /syncall`による強制再同期が必要だったこと（LAB-23）を発見・記録 |
| AD FSMO役割の奪取（seize）とdc01の完全喪失想定復旧 | ✅ [2026-09-04](2026-09-04-ad-fsmo-seize.md)：`ad-dc01`を復旧不能と想定し、`ad-dc02`から`-Force`でドメインレベル3役割を奪取。`ntdsutil`のメタデータクリーンアップで`ad-dc01`をADから完全除去し、単一DC（`ad-dc02`）で全役割・DNS・LDAP・Kerberosが正常稼働することを確認。`ad-dc01`のVMも削除。これにより基本設計書3.4節の発展課題（2台目DC追加・可用性試験・FSMO奪取）はすべて実施済みとなった |
| AD dc02の時刻同期元の変更 | ⚠️ [2026-09-07](2026-09-07-ad-dc02-time-sync-fix.md)：FSMO奪取でdc02自身がPDCエミュレーターになった後も、Windows Time Serviceの`Type`が`NT5DS`（存在しない上位DCを探す構成）のまま残っていたことを発見し、`Type: NTP` / `AnnounceFlags: 5`へ変更（記録上の判定は`PASS`）。原因は、PDCエミュレーターを移した後に時刻設定を手作業で付け替える手順が無かったこと（役割の移動に合わせてWindowsが自動で切り替える仕組みは無い）。`NtpServer`は未設定のままで、実効時刻源はHyper-Vホスト時刻（`VMICTimeProvider`）の既定動作が続いているだけのため、明示的に構成された状態ではなく、設計（`manualpeerlist`による外部NTP同期）から外れた**ホスト時刻に頼る暫定状態**（2026-09-28 訂正）。修正直後の一過性の退行に見えた事象（`Local CMOS Clock`）を、60秒待って再確認することで誤検知と確定した |
| AD windows_exporterの最小権限化 | ✅ [2026-09-07](2026-09-07-ad-windows-exporter-least-privilege.md)：既定`LocalSystem`で動作していたdc02のwindows_exporterを、gMSA（`CORP\svc-winexp$`）+ `Performance Monitor Users`メンバーシップへ移行。DCにローカルSAMが無いため`LocalAccounts`モジュールがBUILTINグループを扱えないこと、PowerShellがネイティブexe呼び出し時に空文字列引数を消すため`sc.exe`の`password=""`指定に`--%`が必要なことを実機で発見。`StartName`・`State`・AD系メトリクス取得を変更後も確認し、パラメータシート・詳細設計書・引き渡しチェックリストの継続課題を解消した |
| AD DC（`ad-dc01`）の System State 復元演習 | ✅ [2026-09-02](2026-09-02-ad-restore-drill.md)：バックアップ→目印作成→DSRM→`wbadmin systemstaterecovery`→目印消失を確認。唯一のDCなのに`-authsysvol`（SYSVOLの権威復元）を付けずに実行しており、翌日見つかったSYSVOLの欠損の原因として最有力の仮説（未確認。手順書は`-authsysvol`付きへ修正、実機では未検証。2026-09-28 訂正）。復元 **15分29秒**、復旧全体約40分。演習中に DC の強制停止(差分チェーン上の I/O 停止)と、GPO がレジストリ編集を上書きしていた欠陥を発見・解消(LAB-11〜15) |
| AD DC（`ad-dc01`）の作業結果・引き渡し報告 | ✅ [2026-09-02 SM-AD-001](2026-09-02-work-result-SM-AD-001.md)：計画対実績、試験集計 31/31 PASS + 1 BLOCKED、設計値と実績値の比較11項目（うち差異6項目）、障害・課題15件(LAB-01〜15)、残存リスク、引き渡し物、受領判定。ラボ範囲の引き渡しで、組織環境向けではない |
| AD DC（`ad-dc01`）の実機ネットワーク検証 ANW-01〜09 | ✅ [2026-09-01〜02](2026-09-01-network-host-validation-ad.md)：手元Hyper-V上のWindows Server 2022評価版VMと、ホストPCを管理端末として **9/9 PASS**。手順書の誤り4件（OU名衝突、pktmon構文、Firewallグループ名のロケール依存、`DefaultInboundAction`の表示）を実機で発見し同じPRで修正。LDAPS(636/3269)が設計と異なり待受した原因も特定。組織DNS・実ドメインメンバー・中央Prometheusからのscrapeは**NOT RUN** |
| WSUS サーバー（`wsus-01`）の構築・試験 SUT-01〜05 / SIT-01〜08 / SST-01〜06 | ⚠️ [2026-09-07](2026-09-07-wsus-build-validation.md)：既存ADドメイン`corp.example.test`へメンバーサーバーとして参加させ、WSUSロール（WID）を構築。フェーズ1必須28 ID中 **26 PASS / 1 FAIL（SIT-06）/ 1 期待結果未達（SIT-04）** で、フェーズ1は**未完了**。初回同期64分・557件、冪等性の全突合値一致、SUSDB復元10.2秒で内容一致を実測。実行して初めて**手順書の誤り・欠落9件**を発見（`cs`コレクター廃止、`-UpdateServer`パラメーター不在、製品名`Windows Server 2022`の不在、分類名のロケール依存、ロール自動生成Firewallルール、`TargetingMode`変更手順の欠落、8節と9節の矛盾、承認前の容量見積もり手順の欠落、`sqlcmd`不在）。**`ApplyRule()`が555件を全件承認し345GBのダウンロードを開始した事象**を検知1分で停止（依存案件への実害なし。実ダウンロード量は**最低でも約809MB以上**で正確な値は`NOT SET`。当初の「約365MB」はクリーンアップが解放した724MBと両立しないため撤回、「約2.7GB」は導出過程が未記録のため未採用）。ホストPCが管理端末・NATゲートウェイ・ハイパーバイザーを兼ねており、独立した管理端末・組織DNS・実TLS証明書での検証は**NOT RUN** |
| WSUS サーバー（`wsus-01`）の SIT-06・SIT-04 原因切り分け | ⚠️ [2026-09-08](2026-09-08-wsus-sit04-sit06-root-cause.md)：2026-09-07に積み残した2件の原因を実機で特定。**SIT-06は手順書の記述自体が誤り**で、`ApplyRule()`は分類・製品の絞り込みを正しく守る（3コホート12件で、絞り込みありは対象のみ4/4承認・対象外0/8、絞り込み空は12/12承認を実測）。過剰承認の仕組みは、ルールが**分類0件・製品0件**で保存されておりWSUSがこれを「全分類・全製品」と解釈したこと（なぜ0件になったかは下記のとおり未確定）。555件は同期済み557件から拒否済み2件を引いた数と一致（設計どおりなら87件）。**SIT-04はクライアント側ターゲティングの性質**で、クライアントが登録し直すたびに所属グループが申告値ただ1つへ置き換わり、9節の`Pilot`手動追加が失われて提示更新が0件になっていた。GPOの`TargetGroup`を`Pilot`へ変更して提示0件→1件を実測し、`Servers`向け承認が子の`Pilot`へ継承されることも確認。手順書の誤り3件（`Pilot`手動追加の非永続、`Stop-Service BITS -Force`による`WsusService`巻き添え停止、GPO操作のダブルホップ制約）を追加で発見。**絞り込みが空になった操作自体は再現できておらず**（`.Enabled`のみの`Save()`・`ApplyRule()`自身・クリーンアップは否定。**同期は否定しきれておらず、8節と9節の間に走った初回全同期が最有力候補**）、**フェーズ1の通し再試験は`NOT RUN`**で総合判定は`FAIL`のまま |
| WSUS サーバー（`wsus-01`）の実機ネットワーク検証 SNW-01〜09 | ✅ [2026-09-07](2026-09-07-network-host-validation-wsus.md)：手元Hyper-V上のWindows Server 2022評価版VMと、ホストPCを管理端末として **9/9 PASS**。5986/8530/9182の待受と3389の非待受、WIDが名前付きパイプのみでTCPポートを持たないこと、8530が内部CIDRから到達し9182が拒否されることを実測。依存案件側の`ad-dc01`が削除済みのため、DC 2台への冗長経路の同時確認は**NOT RUN** |
| WSUS サーバー（`wsus-01`）の作業結果・引き渡し報告 | ⚠️ [2026-09-07 SM-WSUS-001](2026-09-07-work-result-SM-WSUS-001.md)：計画対実績、試験集計 26 PASS / 1 FAIL / 1 期待結果未達 / 1 BLOCKED、設計差異10項目、障害3件（うち`ApplyRule()`の全件承認は重大）、手順書修正提案9件、残存リスク、受領判定。**引き渡し判定は`NOT READY`**。依存案件`SM-AD-001`側の`ad-dc02`にdefault routeとDNSフォワーダを追加する変更を行っており、AD版パック文書への反映が未了 |
| DHCPサーバー（`dhcp-01`相当）の構築・試験 DUT-01〜05 / DIT-01〜11 / DST-01,02,04,06 / DNW-01〜09（netnsラボ版） | ✅ [2026-09-04](2026-09-04-dhcp-build-validation-netns-lab.md)・[ネットワーク結果票](2026-09-04-network-host-validation-dhcp-netns-lab.md)：AI支援セッションのサンドボックスコンテナ内のnetwork namespaceラボ（[`labs/dhcp-lab/`](../../labs/dhcp-lab/)）で、commit`ebcae209`にて31 ID中27 ID `PASS`（新規構築・冪等性、DORA実測、固定予約、プール枯渇101台、RENEW(unicast)、再起動後のリース永続化、リース解放、停止復旧RTO≈11秒、バックアップ復元RTO≈16秒、rogue DHCP確認を含む）。2026-09-07に同じ種類のラボを別commit`0974872`で再構築し、DIT-10（監視統合）・DNW-03（DNS）の2 IDを実際にPrometheus/node_exporter/dnsmasqを構築して`PASS`へ切り替え（別commitのため上記27 IDとは合算しない。[追補](2026-09-07-dhcp-dit10-dnw03-followup.md)）。残るDST-03（AppArmor）・DST-05（監査ログ）はこのサンドボックスにAppArmor LSM・journald/rsyslogが無い恒久的な環境制約で`SKIP-ENV`。実行して初めて3件の欠陥・仕様ギャップを発見（`common` roleの`hwclock`パッケージ欠落、isc-dhcp-serverの300秒lease-timeクランプ、UFWがdhcpdのraw socket受信を実際には制御していない）。**独立した物理／VPSホストでの受け入れは`NOT RUN`**。同日、別の独立したセッションがコンテナ内Docker bridge構成で並行実施した記録は[`2026-09-04-dhcp-build-validation.md`](2026-09-04-dhcp-build-validation.md)（31 ID中22 ID PASS） |
| AlmaLinux / Rocky 9 の Molecule `el9` シナリオ | ✅ [2026-08-25](https://github.com/ns7jp/server/actions/runs/32811100007)：common / docker 両 role の el9 scenario が成功。コンテナ上の検証で、実機ホストへの適用ではない |
| AlmaLinux / Rocky 9 実機への `site.yml` 適用 | ❌ **NOT RUN**（role は el9 コンテナで検証済み） |
| B-1 ディスク設計・LVM 拡張演習 | ✅ [2026-08-24](../drills/logs/2026-08-24-B-1.md)：**5 PASS / 0 FAIL**。初回適用・冪等性・ENOSPC 再現・PV 追加による online 拡張（220M→457M、mount 維持）を実測。安全装置テスト（`storage-guard-test.sh`、7 ケース）は[2026-08-25](https://github.com/ns7jp/server/actions/runs/32816412328)、`full-stack-e2e` の ephemeral VM（device-mapper あり）で `run-full-stack.sh` 内 ID `ST-06` として実行し PASS。証跡本体（`storage-guard-test.log` / `*-B-1-guard.md`）は当該 run の artifact に含まれる |
| B-2 3 層構成の障害切り分け演習 | ✅ [2026-08-24](../drills/logs/2026-08-24-B-2.md)：実コンテナ（Docker 29.3.1）で **9 PASS / 0 FAIL**。層分離の遮断、DB 停止・AP 停止・経路断の切り分けを実測 |
| B-3 DB バックアップ・復元演習 | ✅ [2026-08-24](../drills/logs/2026-08-24-B-3.md)：実 PostgreSQL 16 で **7 PASS / 0 FAIL**。RTO **0.149 秒** / RPO **2.344 秒**、内容ハッシュ一致まで実測 |
| B-4 L2 / L3 切り分け演習 | ✅ [2026-08-24](../drills/logs/2026-08-24-B-4.md)：**6 PASS / 0 FAIL / 3 SKIP-ENV**。静的ルート・戻り経路の欠落・`ip_forward` を実測。VLAN 部はこの kernel が `CONFIG_VLAN_8021Q` 無効のため未検証 |
| AWS `apply` / `destroy` と実費 | ❌ **NOT RUN** |
| 構成commit / 設定rollback rehearsal | ✅ [2026-08-23](2026-08-23-change-CI-GIT-ROLLBACK.md)：使い捨てUbuntu runnerでcandidate `84e1492`からmain `59aa88e`へGit-mode rollbackを実測。永続hostでは**NOT RUN** |
| ホストの再起動・24h / 72h確認 | ⚠ [新しいローカルHyper-VラボのAI実行](2026-09-28-new-hyperv-lab-operations.md)：OS再起動後33項目成功。24h試験は欠測・時刻不一致と本人の終了指示により未完了・未合格、72hは `NOT RUN`。今回の専用点検は下記の正式な受け入れ試験全体とは別 |
| 引き渡し対象hostの受け入れ試験 | ❌ **NOT RUN**（[`acceptance-check.sh`](../../scripts/ops/acceptance-check.sh) が試験IDに対応した結果票を生成する。対象host 1台があれば実行できる） |
| [試験仕様書](../../archive/build-package/06-test-specification.md)の2026-08-19結果 | ⚠ **日付付き履歴**: [11/21 PASS、残り NOT RUN](2026-08-19-build-validation.md)。現在のcoverageは下表で別管理 |

> **この証跡が示す範囲を広げて解釈しない。** 2026-08-22 E2Eと2026-08-23 Git-mode
> rollbackはGitHub-hosted runner内の自動実測です。独立した管理端末、複数host、組織DNS、
> D-2、Slack実配信、AWS適用、永続hostの再起動・24h / 72h確認の代替にはしません。

### AI 支援セッションの作業環境（qemu 上の Ubuntu ゲスト）で B-1 を実行して見つかった欠陥（2026-08-24）

B-1 は device-mapper を持つ kernel が要る。この作業環境の kernel は
`CONFIG_BLK_DEV_DM` を持たないため、qemu で Ubuntu 24.04
（kernel 6.8.0-138-generic）を起動して実行した。**2 件の欠陥が出た。**
どちらも CI・`ansible-lint`・molecule・構文検査のいずれも捕まえていない。

| 欠陥 | 内容 |
| --- | --- |
| 対象 OS の既定 Ansible で play ごと失敗する | `meta: end_role` は ansible-core **2.18 以降**にしかない。Ubuntu 24.04 LTS が同梱するのは **2.16.3** で、`invalid meta action requested: end_role` になる。CI は pip で入れた 2.21.3 を使っていたため通っていた |
| 冪等でなかった | 1 回目の適用は完全に成功する（`ok=15 changed=5 failed=0`）。2 回目は **このロール自身が作った LV** を安全装置が子デバイスとして検出し、拒否する。`site.yml` を 2 回流せない |

2 件目は「子がいるなら通す」では安全装置の意味が無くなるため、`pvs` で
その PV が属する VG を読み、**宣言している VG のときだけ許す**形に直した。
partition や他人の VG の LV が載っているディスクは従来どおり拒否する。

修正後、同じ環境で **5 PASS / 0 FAIL** で完走し、冪等性の試験も
`changed=0` で通っている。

### B-4 を Docker の network から network namespace へ組み替えた（2026-08-24 実測）

当初は Docker の bridge network を 3 つ並べていたが、実行を試みて**成立しない**ことが分かった。

| 欠陥 | 内容 |
| --- | --- |
| 起動できない | router に各セグメントの `.1` を要求していたが、Docker は既定で bridge 自身へ `.1` を割り当てる。`Address already in use` になる。**この演習は一度も起動できていなかった** |
| 転送が落ちる | Docker は endpoint ごとに `iptables -t raw -A PREROUTING -d <IP> ! -i <その bridge> -j DROP` を入れる。別セグメントから router 宛に来たパケットは **FORWARD へ届く前に落ちる** |
| `ip_forward` を切り替えられない | コンテナ内の `/proc/sys` が read-only |

2 番目は切り分けの過程を実測で押さえた。host-a は送出しているのに router のキャプチャは 0 パケット、同一キャプチャ内で `.1` 宛だけは届く、iptables FORWARD の counter は `.1` 宛 4 pkts に対し別セグメント宛 **0 pkts**。該当 DROP を一時的に迂回すると疎通し、戻すと再び不通になった（規則は元に戻した）。環境固有の設定ではなく **Docker 自身の挙動**である。

そこで **bridge・veth・network namespace を自分で組む**形（[`labs/routing/topology.sh`](../../labs/routing/topology.sh)）へ変えた。Docker のネットワーク機能を一切使わないので上の 3 点はいずれも当てはまらず、「ネットワークを自分で組む」という演習の目的にも合う。必要な権限は privileged なコンテナ 1 台へ閉じてあり、後始末は `down` で済み、host 側には何も残らない。

VLAN 部（`B4-L2-02`〜`04`）だけは、この環境の kernel が `CONFIG_VLAN_8021Q is not set` でビルドされているため実行できない。モジュール読み込みでは解決しない kernel 設定レベルの制約なので、`SKIP-ENV`（未検証）として記録している。

### B-1 〜 B-4 について、何がどこまで確認できているか

2 つの別々の問いがあります。混ぜて読むと実態より広く見えます。

| 問い | 状態 |
| --- | --- |
| 演習の script 自体が、期待どおりの判定を出すか | **確認した** |
| 演習を実行し、その結果を証跡として持っているか | **持っている**（2026-08-24、上表） |
| その実行が、独立した物理／VPS ホスト上のものか | **違う**（AI 支援セッションの作業環境） |
| その実行が、本人の手元（WSL2）で再現されているか | **していない**（再実行を予定） |

1 つ目は、`docker` を差し替えたスタブに置き換えて script をそのまま通しで
実行し、**正常系だけでなく「壊れている」入力でも FAIL が出ること**まで
確かめています。演習が空振りで PASS しないことの検査です。

3 つ目・4 つ目が、この演習群の現在の限界です。証跡の「実施環境」欄
（B-2 / B-3 / B-4 は `Linux 6.18.44-fc-v21`）がそれを示しています。

これは実機の実行の代わりにはなりません。**スタブの応答は「実際の nginx /
PostgreSQL がこう返すはず」という想定**であり、確認できたのは script の
制御フローと判定ロジックまでです。

それでもこの検証には意味がありました。走らせて初めて次の欠陥が見つかり、
[#83](https://github.com/ns7jp/server/pull/83) 〜
[#86](https://github.com/ns7jp/server/pull/86) で修正しています。
`shellcheck` と構文チェックはいずれも通っていました。

| 見つかったもの | 影響 |
| --- | --- |
| 層分離の判定が `set -e` に巻き込まれる | **遮断できているときにだけ**演習が中断し、証跡が 1 行も残らない |
| `set +e` でも ERR trap が実行される | 完走しているのに「演習が途中で終了した」と出る |
| 実測欄が判定と無関係の固定文字列 | 「適用完了」なのに `FAIL` という行が証跡に残る |
| RTO / RPO を秒粒度で引き算 | 実測値が「0 秒」になり、測っていないのか壊れているのか読めない |
| 未検証を `FAIL` と表示 | 証跡は `SKIP-ENV` なのに、実行した人は「落ちた」と読む |
| `docker version` の 2 行出力 | 証跡の表がその行で崩れる |

## 試験IDと現在の証跡の対応

[試験仕様書](../../archive/build-package/06-test-specification.md)は未指定の引き渡し対象host向け原本なので、
初期値`NOT RUN`を上書きしません。次は、別の日付付き証跡がどの受入条件を確認したかの索引です。

| 試験ID | 現在の証跡 | 境界 |
| --- | --- | --- |
| UT-01、UT-06、ST-03 | [2026-08-27 Windowsローカル検証](2026-08-27-local-static-validation.md) | `b97ccbc`を基点とするdirty treeのPython / 成果物 / tracked secret検査。Linux runtimeやimmutable commitのCIではない |
| UT-01〜04、ST-03、ST-05 | [PR #75の5 workflow](2026-08-22-full-stack-e2e.md#pr-75-hardening後の再検証) | Python / Compose / monitoring config / Ansible / securityのCI。runtime試験の代替ではない |
| UT-05 | [2026-08-19 Terraform check](2026-08-19-ci-baseline.md) | 当時commitの`fmt / validate / static scan`。AWS applyではなく、PR #75 commitの再検証でもない |
| IT-01〜05、IT-09〜10、ST-01〜02、ST-04 | [2026-08-22 PR #75 E2E](2026-08-22-full-stack-e2e.md#pr-75-hardening後の再検証) | disposable Ubuntu runner内で実測 |
| IT-06 | [2026-08-18 WSL2実画面](2026-08-18-local-observability.md) | PR #75 E2EはGrafana API healthまで。PR #75上の対話UI再採録ではない |
| IT-07 | [PR #75 E2EのDocker log→Alloy→Loki gate](2026-08-22-full-stack-e2e.md#pr-75-hardening後の再検証) | `STACK` ID内で固有Nginx logのLogQL取得を実測。独立した`IT-07`結果IDではない |
| IT-08 | [2026-08-22 `IT-08-local`](2026-08-22-full-stack-e2e.md#判定結果feature-run-32563104045) | local webhookのFIRING / RESOLVEDのみ。Slack実配信は`NOT RUN` |
| IT-11 | [2026-08-19二セグメント障害ラボ](2026-08-19-network-drill.md) | Docker lab内の障害注入・切り分け・復旧 |
| IT-12 | [2026-08-22 `NW-01〜09`](2026-08-22-full-stack-e2e.md#判定結果feature-run-32563104045) | runner + 別Docker namespace。独立した引き渡し対象host / 管理端末は`NOT RUN` |

repository内で完結する構成commit / 設定rollback rehearsalは採録済みです。外部環境が
用意できた後は、Slack実配信、独立した対象host / 管理端末のnetwork検証、AWS短時間
`apply / destroy`、D-2、永続hostの再起動・24h / 72h確認をそれぞれ別証跡として採録します。

## 現在の証跡状態

| 対象 | リポジトリで確認できる成果物 | 実行証跡 |
| --- | --- | --- |
| アプリ/API の認証・マスキング | `tests/`、`python-check.yml` | CI 実行結果を PR で確認。[2026-08-19: 4 workflow の直近成功ログを台帳化](2026-08-19-ci-baseline.md) |
| ローカル Python / 成果物検査 | `tests/` | [2026-08-27: 149 tests PASS + 静的検査](2026-08-27-local-static-validation.md)。[2026-08-11: 14 tests PASS](2026-08-11-local-code-validation.md)は履歴 |
| Compose / Prometheus / Loki / Alloy 設定 | `compose.yaml`、`deploy/`、`python-check.yml` | [2026-08-18: Linux(WSL2)上での起動・Grafana実画面・Lokiログ検索を採録](2026-08-18-local-observability.md)。2026-09-08: 本人の手元VM `lab-base01` での部分構成（[5サービスの数値監視](2026-09-08-lab-base01-monitoring-practice.md)・[6サービスのLokiログ検索](2026-09-08-lab-base01-loki-practice.md)・[Loki単独の同一VM内の別ボリューム復元](2026-09-08-lab-base01-restore-practice.md)。本人がAIの案内で操作） |
| Ansible roles | `ansible/`、`ansible-check.yml` | 構文・lint 検証に加え、[2026-08-17: 4 ロールの `molecule test` 完走](2026-08-17-molecule.md)（create → converge → idempotence → verify）。[実行手順](molecule-via-github-actions.md) |
| Ansible full site E2E | `full-stack-e2e.yml`、`scripts/e2e/run-full-stack.sh` | [2026-08-22実測](2026-08-22-full-stack-e2e.md) / [実行・証跡採録手順](../../archive/e2e-validation.md) |
| Terraform AWS 構成 | `terraform/`、`terraform-check.yml` | `terraform plan/apply/destroy` と Cost Explorer 実測は**NOT RUN** |
| SLO / 復旧演習 | `archive/slo.md`、`docs/drills/`、`scripts/drills/` | D-1は[2026-08-19: RTO 13秒](../drills/logs/2026-08-19-D-1.md) / [2026-08-22 E2E: RTO 1秒](2026-08-22-full-stack-e2e.md) / [2026-09-08 lab-base01: HTTP復帰2秒](2026-09-08-lab-base01-d1-practice.md)（本人がAIの案内で操作、1回の計測）。D-2は**NOT RUN** |
| 外部 probe / 中央 telemetry | `archive/roadmap/external-probe-central-telemetry.md` | 外部 probe と中央保存先の実測は未収録 |
| 変更管理 | `.github/pull_request_template.md`、`.github/ISSUE_TEMPLATE/`、`archive/change-management.md` | PR ごとに検証・ロールバック・証跡リンクを残す |
| 構成commit / 設定rollback | `archive/build-package/08-change-rollback-plan.md`、`scripts/e2e/run-git-rollback-rehearsal.sh` | [2026-08-23 CI実測](2026-08-23-change-CI-GIT-ROLLBACK.md)は使い捨てrunnerで**PASS**。永続hostでは**NOT RUN**。D-1 / volume restoreの証跡を読み替えない |
| 構築工程成果物 | `archive/build-package/` | 設計・構築・試験様式を整備。実機結果は各検証ログへ記録 |
| 二セグメント障害ラボ | `labs/network-troubleshooting/` | [2026-08-19: 障害注入→切り分け→復旧を実測、PASS](2026-08-19-network-drill.md) |
| 独立した対象host/管理端末の NIC / DNS / route / listen / HTTP / packet / UFW | `archive/build-package/09-network-validation-procedure.md` | **NOT RUN**。ephemeral runner内のPASSは[別証跡](2026-08-22-full-stack-e2e.md)として区別 |

## 記録ルール

実行した検証は次の情報を残し、秘密値、アカウント ID、公開 IP はマスクする。

| 項目 | 必須内容 |
| --- | --- |
| 日時 | JST の実行日時 |
| 対象 | commit SHA、環境名、使用ツールのバージョン |
| コマンド | 再現できる実行コマンド |
| 結果 | PASS / FAIL、所要時間、主要ログまたはスクリーンショット |
| 費用 | AWS を使った場合のみ Cost Explorer の期間と実費 |
| 後続対応 | 見つかった課題の Issue / PR リンク |
| 支援区分 | AI 支援の有無。`ai-assisted`（AI アシスタントを使った）／`independent`（AI 不使用。自分の手順書・`man`・公式ドキュメントのみ）を明記する |

## 予定する記録ファイル

| 検証 | 記録先 |
| --- | --- |
| D-1 プロセスダウン | `docs/drills/logs/YYYY-MM-DD-D-1.md` |
| D-2 AWS 復元 | `docs/drills/logs/YYYY-MM-DD-D-2.md` |
| AWS 短時間 apply/destroy | `docs/evidence/YYYY-MM-DD-aws-validation.md` |
| Grafana / Loki / Alertmanager ローカル採録 | `docs/evidence/YYYY-MM-DD-local-observability.md` |
| Alertmanager → Slack 実配信 | `docs/evidence/YYYY-MM-DD-slack-delivery.md` |
| Linux 新規構築・試験 | `docs/evidence/YYYY-MM-DD-build-validation.md` |
| ローカル静的・単体検証 | `docs/evidence/YYYY-MM-DD-local-static-validation.md` |
| 作業結果・引き渡し報告 | `docs/evidence/YYYY-MM-DD-work-result-<change-id>.md` |
| 永続host再起動・24h / 72h確認 | `docs/evidence/YYYY-MM-DD-host-reboot-72h.md` |
| 二セグメント通信障害 | `docs/evidence/YYYY-MM-DD-network-drill.md` |
| Linux 実ホスト network / UFW | `docs/evidence/YYYY-MM-DD-network-host-validation.md` |
| AD DC 実ホスト network / Firewall | `docs/evidence/YYYY-MM-DD-network-host-validation-ad.md` |
| DHCPサーバー実ホスト network / Firewall | `docs/evidence/YYYY-MM-DD-network-host-validation-dhcp.md` |
| 構成commit / 設定rollback rehearsal | `docs/evidence/YYYY-MM-DD-change-<ID>.md` |
| 仮説検証を含む一次切り分け | `docs/evidence/YYYY-MM-DD-troubleshooting-<slug>.md` |
| スクリーンショット | `docs/evidence/screenshots/<kind>_<commit>_<yyyymmdd>.png` |

## 採録テンプレート

| 用途 | テンプレート |
| --- | --- |
| ローカル Grafana / Loki / Alertmanager | [templates/local-observability.md](templates/local-observability.md) |
| Alertmanager → Slack 実配信 | [templates/slack-delivery.md](templates/slack-delivery.md) |
| 永続host再起動・24h / 72h確認 | [templates/host-reboot-72h.md](templates/host-reboot-72h.md) |
| AWS 短時間検証 | [templates/aws-validation.md](templates/aws-validation.md) |
| Molecule フル実行 | [templates/molecule.md](templates/molecule.md) |
| Linux 実ホスト network / UFW | [templates/network-host-validation.md](templates/network-host-validation.md) |
| AD DC 実ホスト network / Firewall | [templates/network-host-validation-ad.md](templates/network-host-validation-ad.md)（[記入済み例: 2026-09-01](2026-09-01-network-host-validation-ad.md)） |
| DHCPサーバー実ホスト network / Firewall | [templates/network-host-validation-dhcp.md](templates/network-host-validation-dhcp.md)（記入済み例: [2026-09-04（コンテナ内bridge版）](2026-09-04-network-host-validation-dhcp.md)、[2026-09-04（netnsラボ版）](2026-09-04-network-host-validation-dhcp-netns-lab.md)） |
| 仮説 → コマンド → 結果 → 学び | [templates/troubleshooting-worklog.md](templates/troubleshooting-worklog.md)（[記入例](templates/troubleshooting-worklog-example.md)あり） |
| 独立再現（支援区分 `independent`） | [templates/independent-rerun.md](templates/independent-rerun.md)（進め方は[独立再現の手引き](../../archive/independent-rerun-guide.md)。記入済み記録は現時点で **0 件**） |
| 作業結果・引き渡し報告 | [../build-package/11-work-result-report.md](../../archive/build-package/11-work-result-report.md) |
| D-1 プロセスダウン | [../drills/logs/TEMPLATE-D-1-process-down.md](../drills/logs/TEMPLATE-D-1-process-down.md) |
| D-2 ホスト障害復旧 | [../drills/logs/TEMPLATE-D-2-host-failure.md](../drills/logs/TEMPLATE-D-2-host-failure.md) |

## 採録手順

**必要な環境が軽い順**に進める。

1. **[Full-stack Ansible E2Eを実行する](../../archive/e2e-validation.md)** — ブラウザのみ・使い捨てUbuntu runner。
   新規構築、冪等性、runtime/network、D-1、restoreを一つのartifactへまとめる。
2. **[Molecule を GitHub Actions で実行する](molecule-via-github-actions.md)** — ブラウザのみ・15 分。
   手元に Linux も Docker も要らない。現時点で最も着手コストが低い実行証跡。
3. **既存 CI の成功ログを本台帳へ記録する** — ブラウザのみ・30 分。
   `Backup verify` は毎日自動実行されて成功が蓄積しており（[2026-08-19 時点で 102 回](2026-08-19-ci-baseline.md)）、
   その実績が本台帳に反映されていないことがある。**新しく実行するのではなく、既にある結果を拾う作業**。
4. **[ローカル証跡採録ガイド](local-evidence-quickstart.md)** — Linux + Docker（WSL2 可）・1 晩。
   Grafana dashboard、Loki / Alloy ログ検索、Alertmanager 通知、D-1 復旧演習を採録する。
5. 動画化する場合は [2〜3 分デモ収録ガイド](../../archive/demo-capture-guide.md) を使う。

> 1 は使い捨てhost上で起動・疎通・復旧時間まで測る自動実測ですが、GitHub-hosted
> runner内に範囲を限定した証跡です。長期稼働host、実管理端末、組織DNS、cloud firewallの
> 代替にはしません。2 と 3 は構文・設定整合などのCI記録、4 は手元Linux環境の実測です。
> 台帳には実行環境と対象commitを併記します。

外部 probe と中央 telemetry の設計は
[外部 probe / 中央 telemetry 設計](../../archive/roadmap/external-probe-central-telemetry.md) にまとめる。

現時点で空の欄があるのは未検証を意味する。実測値は、実際に実行した PR でのみ追加する。
