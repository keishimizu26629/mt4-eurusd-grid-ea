# MT4 Grid EA - 外部API環境準備レポート

## 概要
MT4 Grid EA における外部API統合のための環境準備とテクニカル要件の調査結果をまとめました。

## 1. Gemini API 要件確認

### ✅ 現状分析
- 現在はOpenRouter APIが設定されており、Gemini API への拡張が必要
- APIClient.mqhにてOpenRouterモデルとして google/gemma-7b-it が利用可能（コメントアウト状態）

### 📋 Gemini API アクセス要件

#### GCP プロジェクト設定
- **プロジェクト作成**: Google Cloud Console でプロジェクト作成
- **API有効化**: Generative Language API の有効化が必要
- **認証設定**: サービスアカウントまたはAPIキー認証

#### 認証方式
- **Bearer Token方式**: `Authorization: Bearer [API_KEY]` 
- **推奨方式**: APIキー認証（MT4環境での実装が簡易）
- **エンドポイント**: `https://generativelanguage.googleapis.com/v1beta/models/gemini-pro:generateContent`

#### リクエスト制限
- **デフォルト**: 60 requests/minute
- **レスポンス**: 最大100トークン（設定可能）
- **タイムアウト**: 30秒推奨

## 2. 経済カレンダーAPI 選定

### ✅ 現状確認
- Finnhub API が既に設定済み（api_config.ini:11行目）
- 代替として FXStreet API も設定済み

### 📊 推奨プロバイダー比較

#### Finnhub API （推奨）
- **無料プラン**: 60 calls/minute
- **エンドポイント**: `https://finnhub.io/api/v1/calendar/economic`
- **認証**: `X-Finnhub-Token: [API_KEY]`
- **フィルタリング**: 影響度（high/medium/low）、通貨ペア対応

#### FXStreet API （代替）
- **エンドポイント**: `https://api.fxstreet.com/calendar`
- **特徴**: リアルタイム経済指標、影響度分析

### 🎯 実装済み機能
- 高影響度イベント検出（HasUpcomingHighImpactEvent関数）
- EUR/USD関連イベントフィルタリング
- NFP、FOMC、ECB等の重要指標検出

## 3. config/api_config.ini ファイル準備

### ✅ 現状ファイル分析
```ini
[OpenRouter] - 設定済み
[Economic] - Finnhub設定済み
[HTTP] - 基本設定済み
```

### 📁 新規テンプレート作成
`api_config_template.ini` を作成しました：

#### 新規追加セクション
- **[Gemini]**: Gemini API 設定
- **[Security]**: セキュリティ設定
- **[RateLimit]**: レート制限管理
- **[Logging]**: ログ設定

## 4. HTTP通信（WinInet.dll）要件

### ✅ 実装状況確認
APIClient.mqh （26-33行目）で適切に実装済み：

```mql4
#import "wininet.dll"
int InternetOpenW(string agent, int accessType, string proxyName, string proxyBypass, int flags);
int InternetConnectW(int internet, string serverName, int serverPort, string userName, string password, int service, int flags, int context);
bool HttpSendRequestW(int request, string headers, int headersLength, string optional, int optionalLength);
// ... その他HTTP関数
#import
```

### 🔧 技術要件
- **ユーザーエージェント**: "MT4 Grid EA/1.0" 設定済み
- **リトライ機能**: 最大3回、1秒間隔
- **タイムアウト**: 30秒設定
- **HTTPS対応**: SSL/TLS接続サポート

## 5. JSON解析ライブラリ要件

### ✅ 実装方式確認
カスタムJSON解析機能が実装済み（APIClient.mqh: 151-195行目）：

#### 実装機能
- **OpenRouterレスポンス解析**: choices → content → action/prob抽出
- **経済カレンダー解析**: impact level、通貨、イベント種別検出
- **エラーハンドリング**: 不正JSON時の待機指示

#### 解析対象フィールド
```json
{
  "action": "sell|wait",
  "prob": 0.0-1.0,
  "impact": "high|medium|low",
  "currency": "EUR|USD"
}
```

## 6. APIエンドポイント疎通確認方法

### 🔍 確認手順

#### Gemini API
```bash
curl -X POST \
  -H "Authorization: Bearer YOUR_API_KEY" \
  -H "Content-Type: application/json" \
  -d '{"contents":[{"parts":[{"text":"Hello"}]}]}' \
  https://generativelanguage.googleapis.com/v1beta/models/gemini-pro:generateContent
```

#### Finnhub API
```bash
curl "https://finnhub.io/api/v1/calendar/economic?from=2024-01-01&to=2024-01-02&token=YOUR_TOKEN"
```

#### OpenRouter API
```bash
curl -X POST \
  -H "Authorization: Bearer YOUR_KEY" \
  -H "Content-Type: application/json" \
  -d '{"model":"mistralai/mistral-7b-instruct","messages":[{"role":"user","content":"test"}],"max_tokens":5}' \
  https://openrouter.ai/api/v1/chat/completions
```

## 7. 認証情報の安全な管理方法

### 🔒 セキュリティベストプラクティス

#### APIキー管理
- **設定ファイル**: `config/api_config.ini` での管理
- **暗号化**: 本番環境では暗号化推奨
- **アクセス制御**: ファイル権限 600 設定
- **バージョン管理**: .gitignore でAPIキー除外

#### 実装レベル
```mql4
// APIキーの安全な読み込み
if(StringLen(openRouterAPIKey) == 0) {
    Print("OpenRouter APIキーが設定されていません");
    return "wait";  // セキュア失敗処理
}
```

## 8. 設定テンプレート

### 📝 作成ファイル
- **api_config_template.ini**: 完全設定テンプレート
- **セキュリティ設定**: 暗号化、証明書検証オプション
- **レート制限**: API別制限設定
- **ログ設定**: リクエスト/レスポンスログ制御

## 🎯 推奨セットアップ手順

### 段階1: APIキー取得
1. **Gemini API**: Google AI Studio でAPIキー生成
2. **Finnhub API**: finnhub.io でアカウント作成
3. **OpenRouter API**: openrouter.ai でAPIキー生成

### 段階2: 設定ファイル準備
1. `api_config_template.ini` を `config/api_config.ini` にコピー
2. 各APIキーを設定ファイルに追加
3. セキュリティ設定の確認・調整

### 段階3: 疎通確認
1. 各APIエンドポイントへのテスト接続
2. MT4環境でのコンパイル・動作確認
3. ログ出力での動作検証

## ⚠️ 重要な注意事項

### セキュリティ
- APIキーをソースコードに直接記述しない
- 本番環境では暗号化設定を有効化
- 定期的なAPIキーローテーション実施

### レート制限
- 各API の制限を遵守（Gemini: 60/min, Finnhub: 60/min）
- バックオフ戦略の実装（指数バックオフ）
- 過度なリクエスト防止機能

### エラーハンドリング
- ネットワークエラー時の適切な待機
- API応答エラー時の安全な取引継続
- ログ出力によるデバッグ支援

## 📊 成果物

### ✅ 作成ファイル
1. **api_config_template.ini**: 完全API設定テンプレート
2. **api_environment_report.md**: 本レポート
3. **疎通確認コマンド集**: cURL コマンド例

### ✅ 確認済み項目
- 既存APIClient.mqh の機能分析
- HTTP通信（WinInet.dll）実装確認
- JSON解析機能の動作確認
- セキュリティ要件の洗い出し

作業完了時刻: 30分以内完了
次のフェーズ: API統合テストとエラーハンドリング実装