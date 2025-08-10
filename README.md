# MT4 EUR/USD 売り専用グリッド EA

EUR/USD ペアで売りポジションのみのグリッド取引を行う MetaTrader 4 Expert Advisor です。

## 特徴

- **売り専用グリッド**: EUR/USD の売りポジションのみでグリッド取引
- **マーチンゲール方式**: 段階的にロットサイズを増加
- **AI 判定**: Gemini API によるエントリータイミング最適化
- **リスク管理**: 証拠金監視・最大損失制限・イベント回避
- **テクニカル分析**: RSI、EMA、ATR による高値圏判定

## プロジェクト構造

```
force-refactor/
├── .ai/
│   └── requirements.md          # 技術仕様書
├── .vscode/
│   └── tasks.json              # ビルドタスク設定
├── src/
│   ├── experts/
│   │   └── GridEA.mq4          # メインEAファイル
│   ├── include/
│   │   ├── GridManager.mqh     # グリッド管理ライブラリ
│   │   ├── RiskManager.mqh     # リスク管理ライブラリ
│   │   ├── TechnicalAnalysis.mqh # テクニカル分析ライブラリ
│   │   └── APIClient.mqh       # 外部API通信ライブラリ
│   └── indicators/
│       └── CustomIndicators.mq4 # カスタム指標
├── config/
│   ├── settings.ini            # EA設定ファイル
│   └── api_config.ini          # API設定ファイル
├── docs/                       # ドキュメント（整理済み）
│   ├── setup/                  # セットアップガイド
│   ├── development/            # 開発関連ドキュメント
│   └── deployment/             # デプロイメント関連
├── tests/
│   ├── backtest/               # バックテスト結果
│   └── unit_tests/             # ユニットテスト
├── .cursorrules                # Cursor AI開発ルール
└── README.md                   # このファイル
```

## 開発環境セットアップ

### 1. 必要なソフトウェア

- Windows 10/11 (x64)
- MetaTrader 4 (build ≥ 1400)
- VS Code または Cursor
- MQL Tools 拡張機能

### 2. プロジェクトセットアップ

```bash
git clone [repository-url]
cd force-refactor
```

### 3. VS Code 設定

`.vscode/tasks.json`が自動的に MQL4 のコンパイル環境を設定します。
`Ctrl + Shift + B`でワンキーコンパイルが可能です。

## 使用方法

### 1. EA 設定

`config/settings.ini`で EA パラメータを設定：

```ini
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

### 2. MT4 への導入

1. `src/experts/GridEA.mq4`を MT4 の`Experts`フォルダにコピー
2. `src/include/`の全ファイルを`Include`フォルダにコピー
3. MetaEditor でコンパイル
4. MT4 で EA をチャートにアタッチ

## 安全性とリスク管理

⚠️ **重要な警告**

- この EA は教育・研究目的で開発されています
- 実際の取引前に十分なバックテストを実施してください
- 証拠金管理とリスク許容度を適切に設定してください
- 金融市場での取引にはリスクが伴います

### リスク管理機能

- 最大ポジション数制限
- 証拠金レベル監視
- 最大損失額制限
- 高インパクトイベント回避
- 緊急停止機能

## ライセンス

このプロジェクトは教育目的で作成されています。
商用利用の場合は適切なライセンス確認を行ってください。

## サポート

- 技術仕様: `.ai/requirements.md`
- セットアップガイド: `docs/setup/`
- 開発ガイドライン: `.cursorrules`、`docs/development/`
- 問題報告: GitHub の Issues をご利用ください

---

**免責事項**: このソフトウェアの使用による損失について、開発者は一切の責任を負いません。自己責任でご利用ください。
