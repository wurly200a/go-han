# アーキテクチャ概要

## システム概要

自宅での食事（昼・夕）の予定を家族単位で管理するWebアプリケーション。
各ユーザーが日付ごとに「なし／家／弁当」を登録し、家族全員の予定を一覧で確認できる。

## 技術スタック

| レイヤー | 技術 |
|--------|------|
| フロントエンド | Node.js 18 + Express（静的ファイル配信 + APIプロキシ） |
| クライアント | jQuery 3.6.0（SPA不使用、シンプルなDOM操作） |
| バックエンド | Go + Gin |
| データベース | PostgreSQL 17 |
| リバースプロキシ | Caddy（HTTPS・認証） |
| インフラ | Docker Compose |

## コンポーネント構成

```mermaid
graph LR
    Browser["ブラウザ"]
    Device["表示デバイス"]
    Caddy["Caddy\n:80 / :443"]
    Frontend["Frontend\nNode.js/Express\n:3000"]
    Backend["Backend\nGo/Gin\n:8080"]
    DB[("PostgreSQL\n:5432")]
    Slack["Slack\n(webhook)"]

    Browser -->|"HTTPS + Basic認証"| Caddy
    Device -->|"HTTPS + トークン\nGET /api/meals のみ"| Caddy
    Caddy --> Frontend
    Frontend -->|"/api/* をプロキシ"| Backend
    Backend --> DB
    Backend -.->|"当日変更時のみ通知"| Slack
```

フロントエンドはAPIプロキシとしても機能し、バックエンドを直接ブラウザに露出しない構成。

## 設定・環境変数

設定は `.env` ファイルで管理。`.env.example` を参照。

| 変数名 | 用途 |
|--------|------|
| `POSTGRES_USER` / `POSTGRES_PASSWORD` / `POSTGRES_DB` | DB接続情報 |
| `DATABASE_URL` | バックエンドからDB接続に使用 |
| `FRONTEND_EXTERNAL_PORT` | フロントエンドのポート（ホスト自身からのみ接続可。外部からはCaddy経由） |
| `SITE_ADDRESS` | Caddyが受けるホスト名 |
| `FAMILY_USER` / `FAMILY_PASSWORD_HASH` | 画面のログイン情報（パスワードはハッシュ） |
| `DEVICE_TOKEN` | 表示デバイス用の読み取り専用トークン |
| `SLACK_WEBHOOK_URL` | Slack通知用（未設定時は通知しない） |
