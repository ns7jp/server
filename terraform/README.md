# Server Monitor on AWS (Terraform)

> **状態：未実行（NOT RUN）**
>
> このディレクトリのコード（`*.tf` 約 2,900 行。2026-09-28 時点で 2,925 行）は、AWS へ一度も `apply` していません。確認済みなのは CI での `fmt` / `validate` / tfsec / checkov までです。実際に作成・削除したリソース、疎通、実費の記録はありません。コードの生成には AI 支援を使っています。

| 対象 | 使う環境 | 状態 |
| --- | --- | --- |
| `modules/network`・`compute`・`alb`・`monitoring`・`backup` | dev / staging | 未実行（NOT RUN） |
| `environments/dev`・`staging` | — | 未実行（NOT RUN） |

外部 probe（`synthetics-probe`）と metrics 中央化（`central-metrics`）の module は、一度も実行しないまま staging で既定無効になっていたため、2026-09-27 に削除しました。設計は [archive/roadmap/external-probe-central-telemetry.md](../archive/roadmap/external-probe-central-telemetry.md) に残しています。

最初の実行は、dev の最小構成で `plan → apply → 疎通 → destroy` を 1 回行い、実費とともに[検証証跡台帳](../docs/evidence/README.md)へ記録する予定です（テンプレートは [aws-validation.md](../docs/evidence/templates/aws-validation.md)）。

`server-monitor` を AWS 上で再構築する Terraform 構成。設計の根拠は
[archive/aws-architecture.md](../archive/aws-architecture.md)、コスト計画は
[archive/cost-report.md](../archive/cost-report.md) を参照する。

## ディレクトリ

```text
terraform/
├── versions.tf          # provider / Terraform バージョンピン
├── modules/
│   ├── network/         # VPC / Subnet / IGW / NAT / Route / VPC Flow Logs
│   ├── compute/         # EC2 (IMDSv2 強制) / IAM / EBS / SG
│   ├── alb/             # ALB / Target Group / Listener / ACM / Access Log
│   ├── monitoring/      # CloudWatch Alarms / SNS / CloudTrail / GuardDuty / Budgets
│   └── backup/          # AWS Backup vault / plan / S3 archive
└── environments/
    ├── dev/             # ALB用2 AZ・EC2 1台（account-wide GuardDuty / CloudTrailは作らない）
    └── staging/         # D-2専用・ALB用2 AZ・EC2 1台（GuardDuty / CloudTrailは作らない）
```

GuardDuty detectorはaccount / regionごとに1個で、CloudTrailもaccount全体の設定です。
dev・stagingはどちらも短時間の検証用のため、これらを作りません（`modules/monitoring` の
`enable_guardduty` / `enable_cloudtrail` を両環境で `false` にしています。module 側の既定値は `true`）。必要な場合は、account
baselineとして別stateで1回だけ管理します（このリポジトリの対象外）。

以前はマルチ AZ・EC2 2 台の `environments/prod` があり、GuardDuty / CloudTrail を所有していましたが、
一度も `apply` しないままだったため 2026-09-27 に削除しました。

すべて Tokyo (`ap-northeast-1`) を既定とする。

## State 管理

`backend.tf` は環境ごとに `key` を分けて S3 にリモート保存し、DynamoDB
テーブルでロックを取る。S3 バケットと DynamoDB テーブルは Terraform の
管理対象外（先に手動 / 別 stack で作る）として扱う。

> **ロック方式の現状（2026-09-28 追記）**: 実装しているロック方式は、上のとおり DynamoDB テーブル
> （`backend.hcl.example` の `dynamodb_table`）です。S3 ネイティブロック（`use_lockfile = true`。
> DynamoDB を使わず、S3 上のロックファイルで排他する方式）への切り替えは**予定であり、未実施**です。
> `use_lockfile` は Terraform 1.10 以降でしか使えず、CI（`.github/workflows/terraform-check.yml`）が
> 1.9.8 を使っているため、切り替えるときは `required_version`（現在 `>= 1.6.0`）と CI の版を
> 同じ変更で上げます。改善設計の文書に「切り替えた」と書かれている場合は、このコードの状態が正です。

```bash
# 例: dev 環境
cd terraform/environments/dev
terraform init -backend-config=backend.hcl
terraform plan -var-file=terraform.tfvars
terraform apply -var-file=terraform.tfvars
```

`backend.hcl` と `terraform.tfvars` は `.example` を雛形にして実値を入れる。
実値は git に含めない（`.gitignore` で `*.tfvars`、`backend.hcl` を除外）。

## EC2 への Ansible 適用

Terraform で作成された EC2 のプライベート IP に対し、SSM Session Manager
経由（または承認済みの管理経路）で`ansible-playbook -i ... site.yml`
を実行する。Ansible 側は`ansible/inventory/aws_ec2.yml.example`を
`ansible/inventory/aws_ec2.yml`へコピーし、Environmentを対象環境へ限定してから
SSM用bucketなどの実値をGit管理外で設定する。D-2 stagingは、versioning無効・1日expire・
SSE-S3・public blockを持つ専用transfer bucketとcontroller用最小権限policyを作成し、outputする。
既存controller roleへ自動attachする場合だけ`ssm_controller_role_name`を指定する。

Backup selectionはenvironmentごとの明示的なEC2 ARNだけを対象とし、広いApplication tagとのunionを
作らない。devのVault policyはrecovery pointの直接削除・lifecycle短縮・policy除去を拒否し、
自動retentionを行うAWS Backup roleと、tfvarsで指定した実在break-glass principalだけを例外にする。
Vault policy更新時もbreak-glass principalを利用する。stagingは承認済みdestroyを可能にするためこの
保護を無効化する。初回apply後のdev Terraform更新・destroyは、tfvarsへ列挙した実在
break-glass/deploy roleを必ずassumeして実行する。通常deploy roleを列挙せずに適用すると自己ロックする。

## 検証

- `terraform fmt -recursive -check`
- `terraform init -backend=false && terraform validate`（環境ごと）
- `tfsec` / `checkov`：High 以上 0 件
- CI（`.github/workflows/terraform-check.yml`）で上記を毎回実行する

## コスト

この構成は NAT Gateway と ALB を含むため、dev であっても常時作成した場合の
月額は **少なくとも約 7,000 円** となる。dev の 3,000 円は短時間検証で削除忘れを
検知する警戒値であり、月額見積ではない。実 AWS での適用・費用の証跡は未収録である。
詳細試算と記録ルールは [archive/cost-report.md](../archive/cost-report.md) および
[docs/evidence/README.md](../docs/evidence/README.md) を参照。
