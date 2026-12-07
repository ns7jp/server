# server — Linux / Windows Server の構築・監視ラボ

[![Python check](https://github.com/ns7jp/server/actions/workflows/python-check.yml/badge.svg)](https://github.com/ns7jp/server/actions/workflows/python-check.yml)
[![Full-stack Ansible E2E](https://github.com/ns7jp/server/actions/workflows/full-stack-e2e.yml/badge.svg)](https://github.com/ns7jp/server/actions/workflows/full-stack-e2e.yml)

Linux サーバーの「構築 → 動作確認 → 異常検知 → 切り分け → 復旧」を、手元の VM で一通り手を動かして学んだ個人ラボです。Windows Server（Active Directory / WSUS）の構築も学習しています。

![手元の Hyper-V VM（lab-base01）で稼働確認した Grafana ダッシュボード](docs/evidence/screenshots/2026-09-08-lab-base01-monitoring/E07-dashboard-normal.png)

## 手元の VM で確認した代表 3 事例

AI の手順案内を受けて本人が操作し、原画像（SHA-256 付き）を残した記録です。

1. **SSH 設定不備からの復旧（Ubuntu）**：構文検査の終了コード 255 → 0 と鍵認証での再接続を確認（[記録](docs/evidence/2026-09-08-lab-base01-initial-build.md)）
2. **監視と異常検知（Prometheus / Grafana）**：アプリ停止・再開に伴う収集状態 1 → 0 → 1 を確認（[記録](docs/evidence/2026-09-08-lab-base01-monitoring-practice.md)）
3. **アプリの自動再起動**：再起動回数 0 → 1 と HTTP 200 への復帰を確認（[記録](docs/evidence/2026-09-08-lab-base01-d1-practice.md)）

**まだできていないこと**：AI を使わない独力での再現、WSUS の通し再試験（現在 `FAIL`）、AD 復元の修正手順の再試験、外部環境（VPS など）での稼働。

## 主な文書

| 読みたいこと | 文書 |
| --- | --- |
| 実習の一覧と確認範囲 | [実習一覧](docs/validation-summary.md)・[検証証跡台帳](docs/evidence/README.md) |
| 失敗から学んだこと | [代表事例](docs/lessons-learned.md) |
| 構成と技術の選定理由 | [構成図](docs/architecture.md)・[設計判断記録（ADR）](docs/design-decisions.md) |
| 応募条件・経歴 | [採用ご担当者さまへ](https://github.com/ns7jp/ns7jp/blob/main/docs/overview-for-recruiters.md) |

学習用の教材（[初心者向け学習ガイド](archive/beginner-learning-guide.md)：見る → 動かす → 確認する → 壊して直す → 説明する、[学習計画](archive/learning-path.md)、前提診断 `scripts/learning/check-prerequisites.sh`、[構築キーワード集](archive/server-building-keywords.md)）や、構築手順パッケージ・SLO・AWS 設計などの資料は [archive](archive/README.md) にまとめています。

<a id="ai-の利用について"></a>

## 検証範囲・AI 利用

文書・コード・テストの作成と、VM 操作時の手順案内に AI を利用しています。「実装が存在すること」「CI / AI が検証したこと」「本人が実機で確認したこと」を分けて記録し、AI が直接操作した記録は本人の操作経験に含めません。外部環境での確認は[実測計画](archive/real-environment-validation-plan.md)に沿って進めます。

<!-- 以前の README の節へのリンクを保つためのアンカー -->
<a id="3分で説明するなら"></a><a id="30-秒で説明するなら"></a><a id="手元の-vm-で私が確認したこと"></a><a id="ai-が実行した新しいラボの検証2026-09-2728"></a><a id="実装したこと"></a><a id="ダッシュボード機能"></a><a id="構成管理ansible"></a><a id="クラウド配備aws--terraform"></a><a id="slo--エラーバジェット"></a><a id="復旧演習"></a><a id="変更管理"></a><a id="ログ集約"></a><a id="セキュアな初期値"></a><a id="ディレクトリ構成"></a><a id="対応-os"></a><a id="手を動かす演習b-シリーズ"></a><a id="現在の制約と次の拡張"></a><a id="まず読む文書"></a><a id="発展的な設計将来構想"></a><a id="docker-compose-で起動"></a><a id="アプリ単体で起動"></a><a id="テスト"></a>

## License

[MIT License](LICENSE)

## Author

島田則幸 (Noriyuki Shimada)
