# 原画像・生ログ採録チェックリスト

[検証証跡台帳](../README.md) / [実習記録テンプレート](beginner-practice-record.md) / [独立再現テンプレート](independent-rerun.md)

11 月の KVM 実習は、チャットの画面と本人報告を整理した記録で、原画像・生ログがリポジトリにありません。
次の実習からは、**作業を始める前に**このチェックリストを開き、端末の出力と画面をそのまま残します。
記録を後から書き直すのではなく、残した原本から記録を書く順番にします。

## 1. 始める前

- [ ] 原本はまず Git の外（下の `~/capture` など）に保存する。リポジトリへは 3 節で秘密値を確認したものだけを入れる
- [ ] 開始時刻を書く（Linux：`date -Is`、Windows：`Get-Date -Format o`）
- [ ] 対象の版を書く（`git rev-parse HEAD`、`git status --short` が空かどうか）
- [ ] 端末の記録を始める
  - Linux：`mkdir -p ~/capture && ts=$(date +%Y%m%d-%H%M%S) && script -q -T ~/capture/$ts.timing ~/capture/$ts.log`
  - Windows PowerShell：`New-Item -ItemType Directory -Force "$HOME\capture" | Out-Null; Start-Transcript -Path "$HOME\capture\$(Get-Date -Format yyyyMMdd-HHmmss).txt"`
- [ ] 画面録画を使う場合は、録画を始めてから最初のコマンドを打つ

## 2. 作業中

- [ ] 判定に使うコマンドの直後に、終了コードを表示する（Linux：`echo "exit=$?"`、PowerShell：`$LASTEXITCODE` または `$?`）
- [ ] 判定に使う画面は、時刻（タスクバーの時計や `date` の出力）が写る状態で撮る
- [ ] 画像の名前は `E01-<内容>.png` のように番号を付け、撮った順に並ぶようにする
- [ ] 失敗した操作・打ち間違いも消さずに残す

## 3. 終わったら

- [ ] 端末の記録を止める（Linux：`exit`、PowerShell：`Stop-Transcript`）
- [ ] 終了時刻を書く
- [ ] 秘密値を消す。パスワード・トークン・公開 IP・個人のメールアドレスが写っていないか、**画像も 1 枚ずつ目で見る**（検索で 0 件でも安全とは限りません）
- [ ] 消した箇所は `<REDACTED>` に置き換え、記録に「何を伏せたか」を書く
- [ ] 確認済みのものを `docs/evidence/screenshots/YYYY-MM-DD-<題名>/` へコピーする
- [ ] ハッシュを取る
  - Linux：`sha256sum docs/evidence/screenshots/YYYY-MM-DD-<題名>/* > docs/evidence/screenshots/YYYY-MM-DD-<題名>/SHA256SUMS`
  - Windows：`Get-FileHash docs/evidence/screenshots/YYYY-MM-DD-<題名>\* -Algorithm SHA256 | Format-Table -AutoSize | Out-File docs/evidence/screenshots/YYYY-MM-DD-<題名>\SHA256SUMS.txt`
- [ ] 記録の本文から、判定に使った画像・ログの行を指す（「E03 の 12 行目」など）
- [ ] [検証証跡台帳](../README.md) に日付付きで登録する

## 4. 残せなかったとき

残せなかった画面やログは、残せなかったと書きます。後から別の画面や記憶で埋めず、
その範囲は `NOT RUN`（未採録）として、次回の実施で新しい日付の証跡にします。
