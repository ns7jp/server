# 将来構想（設計サンプル保管）

> **本ディレクトリの位置付け**
>
> 実装・実機検証がまだ無いテーマの設計サンプルを保管する。
> 未経験からの選考フェーズでは **実際に手を動かした部分（Docker Compose での基本監視、
> Molecule で検証済みの Ansible ロール、ネットワーク切り分けラボなど）を主軸に提示する**
> ため、AWS staging 環境や実運用データが前提の設計を本ディレクトリへ整理した。
> 設計を破棄したのではなく、環境や経験が揃った時点で一次導線へ戻す。

---

## 整理の判断理由

- ドキュメント一覧に実装済みのものと設計のみのものが同じ重みで並ぶと、区別がつきにくく、
  分量の多さが先に立って個々の完成度が伝わりにくい。
- ここに含めたテーマはいずれも AWS staging 環境や複数月分の運用データなど、
  現時点で用意できない前提を必要とする。今は「考えたこと」の証明にとどまる。
- この判断自体も [ns7jp/ns7jp の同様の整理](https://github.com/ns7jp/ns7jp/blob/main/archive/roadmap/README.md)
  と同じ考え方で記録し、経緯を辿れるようにする。

---

## 収録テーマ一覧

| テーマ | 1 行サマリ | 必要な前提 |
| --- | --- | --- |
| [外部 probe / 中央 telemetry 設計](./external-probe-central-telemetry.md) | ホスト外からの死活監視と、複数ノード横断のログ・メトリクス集約 | 複数ホスト環境 |
| [SLO 月次レビュー](./slo-reviews/) | 毎月のエラーバジェット消費・インシデントを振り返る運用サンプル | 数か月分の実運用データ |
| [D-2: ホスト障害 → 別ホストに復元](./D-2-host-failure.md) | EC2 ホスト障害を想定した復元演習シナリオ | AWS staging 環境 |
| [スナップショットからの復元手順](./restore-from-snapshot.md) | D-2 の正本ランブック | AWS staging 環境 |
| [lab-base01：Ansible演習の記録と次候補](./lab-base01-ansible-next-exercises.md) | ハンドラー・loop・block/rescue/always・Vault・role入門は本人VMで採録済み。実サービスへの統合は未実施 | 本人VMでの実行・画面採録 |
| [lab-base01：Git演習の記録と次候補](./lab-base01-git-next-exercises.md) | ブランチ・履歴・ignoreの一部と、Fast-forward・競合解消・abortは2026-09-10採録済み | 本人VMでの実行・画面採録 |

---

## 関連ドキュメント

- [README（本体）](../../README.md)
- [検証証跡台帳](../../docs/evidence/README.md)
- [復旧演習一覧](../../docs/drills/README.md)
