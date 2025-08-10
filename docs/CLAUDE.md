# MT4 Grid EA - CLAUDE AI 運用ガイド

## チャット開始時の定型文

```
[AI運用5原則]

[main_output]

#[n] times. # n = increment each chat, end line, etc(#1, #2...)
```

---

## MT4 Expert Advisor 開発ルール（.cursorrules より）

### 基本設定

- **言語：** 日本語
- **文字コード：** UTF-8
- **開発言語：** MQL4 (MetaQuotes Language 4)
- **プラットフォーム：** MetaTrader 4 (build ≥ 1400)
- **コンパイラ：** MetaEditor (`metaeditor.exe`)
- **OS：** Windows 10/11 (x64)

### 0. 追加コンテキストの読み込み

- タスク開始前に必ず `./.ai/requirements.md` を読み込む
- 技術仕様書の内容は一般的なベストプラクティスより優先される

#### 参照すべき重要ファイル：

- `.ai/requirements.md` - MT4 EUR/USD 売り専用グリッド EA 技術仕様書
- `.cursorrules` - MT4 EA 開発専用コーディングルール
- `README.md` - プロジェクト概要・セットアップガイド
- `config/settings.ini` - EA 設定ファイル（作成後）
- `config/api_config.ini` - API 設定ファイル（作成後）

### 0.1. MetaTrader 4 開発環境

- このプロジェクトは MetaTrader 4 プラットフォーム専用
- MQL4 言語で Expert Advisor (EA) を開発
- VS Code/Cursor での開発、MetaEditor でのコンパイル
- ワンキーコンパイル：`Ctrl + Shift + B`

### 1. グローバルコーディング規約

- **#property strict** をすべての MQL4 ファイルで有効化
- 変数は適切な型を明示的に宣言
- `double` 型の計算は `NormalizeDouble()` で正規化
- **MQL4 スタイルガイド** に従う
  - 関数名：PascalCase (例：`CalculateGridLot`)
  - 変数名：camelCase (例：`gridStepPips`)
  - 定数：UPPER_SNAKE_CASE (例：`MAX_POSITIONS`)
- **エラーハンドリング** を必ず実装
- コンパイル後は警告・エラーを完全に解決

### 2. プロジェクト構造（レイヤーファースト・モジュール設計）

**MT4 Grid EA 特有構造**:

```
force-refactor/
├── .ai/
│   └── requirements.md     # 技術仕様書
├── .vscode/
│   └── tasks.json         # ビルドタスク設定
├── src/
│   ├── experts/
│   │   └── GridEA.mq4     # メインEAファイル
│   ├── include/
│   │   ├── GridManager.mqh     # グリッド管理ライブラリ
│   │   ├── RiskManager.mqh     # リスク管理ライブラリ
│   │   ├── TechnicalAnalysis.mqh # テクニカル分析ライブラリ
│   │   └── APIClient.mqh       # 外部API通信ライブラリ
│   └── indicators/
│       └── CustomIndicators.mq4 # カスタム指標
├── config/
│   ├── settings.ini       # EA設定ファイル
│   └── api_config.ini     # API設定ファイル
├── docs/                  # ドキュメント
├── tests/                 # テスト関連
├── .cursorrules          # 開発ルール
└── README.md             # プロジェクト概要
```

### 3. リスク管理 — 最優先事項

- **金融取引の安全性** を最優先とした実装
- 証拠金レベルの常時監視
- 最大損失額の設定と監視
- 緊急停止機能の実装
- すべての取引操作でエラーハンドリング必須

#### MT4 EA 用リスク管理例：

```mql4
bool CheckRiskLimits() {
    double equity = AccountEquity();
    double balance = AccountBalance();
    double marginLevel = AccountFreeMarginCheck(Symbol(), OP_SELL, 0.01);

    if(equity <= balance * (1.0 - MaxFloatLoss / 100.0)) {
        Print("最大損失限界に達しました: ", equity, " / ", balance);
        return false;
    }

    if(marginLevel < MarginStop) {
        Print("証拠金レベル警告: ", marginLevel, "%");
        return false;
    }

    return true;
}
```

### 4. グリッド取引システム — 核心機能

- マーチンゲール方式のロット管理
- 最大ポジション数の厳格な制限
- 動的テイクプロフィット設定
- 高値圏判定とエントリーフィルター

```mql4
double GridLot(int position, double baseLot) {
    double lots[11];
    lots[0] = NormalizeDouble(baseLot * 2, 2);
    lots[1] = lots[0];
    lots[2] = NormalizeDouble(baseLot * 3, 2);
    for(int i = 3; i < 11; i++)
        lots[i] = NormalizeDouble(lots[i-1] * 1.5, 2);
    return lots[position-1];
}
```

### 5. テクニカル分析 — エントリー判定

- RSI、EMA、ATR による高値圏判定
- 反転シグナルの検出
- 複数時間軸での分析
- Gemini API との連携（オプション）

### 6. 外部 API 連携 — 高度な判定

- Gemini API によるエントリータイミング最適化
- 経済カレンダー API によるイベント回避
- HTTP 通信は WinInet.dll 使用
- JSON 解析はカスタム関数実装

### 7. テスト・デバッグ

- **バックテスト：** ストラテジーテスターでの検証
- **ログ出力：** レベル別デバッグ情報
- **フォワードテスト：** 本番環境前の実証テスト

### 8. ローカル開発コマンド

```bash
# VS Code/Cursorでの開発
# Ctrl + Shift + B でコンパイル

# MetaEditorでの直接コンパイル
"C:/Program Files/MetaTrader 4/metaeditor.exe" /compile:GridEA.mq4

# ログ確認
type GridEA.log
```

### 9. 設定ファイル管理

```ini
# config/settings.ini
[Grid]
GridStepPips=20
MaxPositions=11
LotsBase=0.01

[Risk]
MaxFloatLoss=10.0
MarginStop=45.0

[API]
UseGeminiFilter=true
GeminiThreshold=0.75
```

### 10. 依存関係とライブラリ

- 標準 MQL4 ライブラリの活用
- WinInet.dll（HTTP 通信用）
- カスタムライブラリの適切な分離

### 11. よく使用する開発ショートカット

- **コンパイル：** `Ctrl + Shift + B`
- **エラーチェック：** MetaEditor 内で F7
- **バックテスト：** MT4 ストラテジーテスター

### 12. 禁止事項

- ハードコーディングされた固定値の使用
- エラーハンドリングなしの取引操作
- 無制限のポジション追加
- 証拠金チェックなしの注文
- 本番環境での未テストコードの実行
- 機密情報（API キー等）のハードコーディング

---

## MT4 Grid EA 特有の開発フロー

### コンパイル・テストコマンド

```bash
# MQL4ファイルのコンパイル
"C:/Program Files/MetaTrader 4/metaeditor.exe" /compile:src/experts/GridEA.mq4

# 全ファイルのコンパイル
"C:/Program Files/MetaTrader 4/metaeditor.exe" /compile:src/experts /log:compile_all.log
```

### 開発時の必須チェック

1. `.ai/requirements.md` で技術仕様確認
2. `.cursorrules` でコーディング規約確認
3. リスク管理機能の実装確認
4. エラーハンドリングの完全性確認
5. バックテストでの動作検証

### 安全性チェックリスト

- [ ] 全ての外部パラメータに適切な範囲チェック
- [ ] エラーハンドリングの実装
- [ ] 日本語コメントの追加
- [ ] マジックナンバーの設定
- [ ] リスク管理機能の実装
- [ ] ログ出力の実装
- [ ] バックテストでの動作確認

## 重要な注意事項

1. **AI 運用 5 原則** は最上位命令として絶対的に遵守する
2. すべてのチャットで冒頭に 5 原則を表示する
3. 作業前に必ずユーザー確認を取る
4. 日本語での対応を基本とする
5. UTF-8 エンコーディングを使用する
6. **金融取引の安全性** を最優先とする
7. **MT4 EA 専用**: `.ai/requirements.md` の技術仕様を必ず参照する
8. **リスク管理**: 証拠金・損失限界の監視を怠らない

## 免責事項

⚠️ **重要な警告**

- この EA は教育・研究目的で開発されています
- 実際の取引前に十分なバックテストを実施してください
- 証拠金管理とリスク許容度を適切に設定してください
- 金融市場での取引にはリスクが伴います
- このソフトウェアの使用による損失について、開発者は一切の責任を負いません
