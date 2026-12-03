# 脚本小説 - プロット置き場

作品・プロット・設定資料を管理するWebアプリです。

## 構成
- GitHub Pages: 静的Webアプリの公開
- Supabase Auth: メールアドレス/パスワード認証
- Supabase Database: 作品データのクラウド保存
- Row Level Security: ユーザー単位のデータ分離

## 公開
GitHub の Settings → Pages → Build and deployment → Source を「GitHub Actions」に設定してください。main ブランチへの push で公開ワークフローが実行されます。

## Supabase
このアプリは既存のSupabaseプロジェクトを利用します。テーブル定義は `supabase/schema.sql` を参照してください。
フロントエンドに含まれるのは publishable key のみです。secret/service_role key は絶対に配置しないでください。

## 認証
初回は「新規登録」から4桁のログイン番号と4桁の数字パスワードを登録します。以後はSupabase Authのセッションを端末に保持し、自動ログインします。ログアウトすると再認証が必要です。パスワードを5回間違えると、その番号は15分間ロックされます。
