# MT4 EUR/USD 売り専用グリッド EA 技術仕様書

## 概要

MetaTrader 4 Expert Advisor（EA）を開発し、EUR/USD ペアで売りポジションのみのグリッド取引を実行します。マーチンゲール方式のロット管理と、Gemini API を使用したリスクフィルタリング機能を搭載します。

---

## 1. 開発環境

### 1.1 必要なソフトウェア

| 項目           | 選択                          | 備考                                            |
| -------------- | ----------------------------- | ----------------------------------------------- |
| **OS**         | Windows 10/11 (x64)           | MT4/MetaEditor のネイティブサポート             |
| **IDE**        | VS Code / Cursor (v1.90+)     | AI 支援編集機能付き                             |
| **MT4**        | MetaTrader 4 build ≥ 1400     | デフォルトパス: `C:\Program Files\MetaTrader 4` |
| **コンパイラ** | `metaeditor.exe /compile` CLI | MT4 に同梱                                      |

### 1.2 VS Code 拡張機能

1. **MQL Tools** - MQL4 構文ハイライト・コンパイル機能
2. **Code Runner** - 実行支援（オプション）

### 1.3 ワンキービルド設定

```json
// .vscode/tasks.json
{
  "version": "2.0.0",
  "tasks": [
    {
      "label": "MQL-Compile",
      "type": "process",
      "command": "C:/Program Files/MetaTrader 4/metaeditor.exe",
      "args": ["/compile:${file}", "/log:${fileBasenameNoExtension}.log"],
      "group": { "kind": "build", "isDefault": true },
      "presentation": { "reveal": "always" }
    }
  ]
}
```

**使用方法**: `Ctrl + Shift + B`でコンパイル実行

---

## 2. 外部サービス連携

### 2.1 Gemini API（リスクフィルタリング）

- **目的**: 初回売りエントリーの判断とリスク回避
- **エンドポイント**: `POST https://{region}-aiplatform.googleapis.com/v1/projects/{p}/locations/{r}/publishers/google/models/gemini-pro:streamGenerateContent`
- **認証**: Bearer token（GCP SA または OAuth 2.0）

### 2.2 経済カレンダー API

- **目的**: 高インパクトイベントの取得
- **推奨**: Finnhub API `https://finnhub.io/api/v1/calendar/economic`
- **認証**: API キー（HTTP ヘッダー）
- **代替**: FXStreet、Financial Modeling Prep

---

## 3. 機能要件

### 3.1 取引設定

- **通貨ペア**: EURUSD
- **チャート時間軸**: H4 または D1（分析用）、5 分足（実行用）

### 3.2 初回売りエントリーロジック

#### 3.2.1 基本フィルター（EA 側）

1. **価格位置チェック**: 日足 EMA200 より下にある場合のみ
2. **高値圏判定** (`IsHighZone()`):
   - 日足 SMA20 に対する Z-Score > +2 または
   - 現在価格が 4 時間足 20 期間高値から 0.2ATR 以内 または
   - 日次ピボット R2 ライン上
3. **反転シグナル** (`ReversalSignal()`):
   - RSI14 > 70 から下抜け または
   - 4 時間足での弱気エンガルフィング

#### 3.2.2 Gemini フィルター（オプション）

- JSON データ（特徴量+イベント情報）を送信
- レスポンス: `{"action":"sell|skip", "prob":0-1}`
- 実行条件: `action == "sell" && prob ≥ 0.75`

### 3.3 グリッド・マーチンゲールエンジン

| パラメータ         | デフォルト値     | 説明                                      |
| ------------------ | ---------------- | ----------------------------------------- |
| **GridStepPips**   | 20               | 連続売りポジション間の距離（設定可能）    |
| **MaxPositions**   | 11               | 最大ポジション数                          |
| **LotsBase**       | 0.01             | 基本ロットサイズ                          |
| **LotSchedule**    | [2, 2, 3, ×1.5…] | 下記参照                                  |
| **TakeProfitMode** | Dynamic          | TP = ポジション数 × 5pips、その後トレール |
| **StopLoss**       | なし             | SL は設定せず、リスクガードに依存         |
| **MarginStop**     | 45%              | ブローカーマージンコール閾値              |

### 3.4 リスクコントロール

1. **MaxFloatLoss(%)**: 証拠金 ≤ 残高 ×(1-X%)で全決済
2. **イベントブラックアウト**:
   - 高インパクト EUR/USD ニュースの 6 時間前後は新規グリッド停止
   - 大統領選挙期間（±7 日）は取引停止
3. **取引時間制限**: 平日・時間フィルター（例：NFP 金曜 12-18 UTC 回避）

---

## 4. ロットスケジュールアルゴリズム

### 4.1 計算式

```mql4
// n番目のポジション（1ベース）のロットサイズを返す
double GridLot(int n, double base) {
   double lots[11];
   lots[0] = NormalizeDouble(base * 2, 2);
   lots[1] = lots[0];
   lots[2] = NormalizeDouble(base * 3, 2);
   for(int i = 3; i < 11; i++)
      lots[i] = NormalizeDouble(lots[i-1] * 1.5, 2);
   return lots[n-1];
}
```

### 4.2 事前計算テーブル

| Base | 1    | 2    | 3    | 4    | 5    | 6    | 7    | 8    | 9    | 10   | 11   | 合計 |
| ---- | ---- | ---- | ---- | ---- | ---- | ---- | ---- | ---- | ---- | ---- | ---- | ---- |
| 0.01 | 0.02 | 0.02 | 0.03 | 0.05 | 0.08 | 0.12 | 0.18 | 0.27 | 0.41 | 0.62 | 0.93 | 2.73 |
| 0.02 | 0.04 | 0.04 | 0.06 | 0.09 | 0.14 | 0.21 | 0.32 | 0.48 | 0.72 | 1.08 | 1.62 | 4.80 |
| 0.03 | 0.06 | 0.06 | 0.09 | 0.14 | 0.21 | 0.32 | 0.48 | 0.72 | 1.08 | 1.62 | 2.43 | 7.21 |

---

## 5. Gemini API データ交換

### 5.1 リクエストペイロード例

```json
{
  "symbol": "EURUSD",
  "timeframe": "H4",
  "timestamp": "2025-07-23T12:00:00Z",
  "features": {
    "close": 1.1254,
    "zscore": 2.15,
    "rsi": 76.4,
    "atr": 0.0062,
    "ema200_dist": -0.0041
  },
  "events": [
    {
      "name": "ECB Rate Decision",
      "impact": "high",
      "dt": "2025-07-24T12:45Z"
    }
  ],
  "positions_open": 0,
  "lots_base": 0.01
}
```

### 5.2 レスポンス例

```json
{
  "action": "sell",
  "probability": 0.82,
  "reason": "High RSI with bearish divergence, no major events in 6h window"
}
```

---

## 6. 実装フェーズ

### Phase 1: 基本グリッドエンジン

- [ ] グリッドポジション管理
- [ ] マーチンゲールロット計算
- [ ] 基本的なエントリー・エグジット

### Phase 2: テクニカル分析

- [ ] RSI、EMA、ATR 計算
- [ ] 高値圏判定ロジック
- [ ] 反転シグナル検出

### Phase 3: 外部 API 連携

- [ ] Gemini API 統合
- [ ] 経済カレンダー連携
- [ ] イベントフィルタリング

### Phase 4: リスク管理

- [ ] 証拠金監視
- [ ] 最大損失制限
- [ ] 緊急停止機能

### Phase 5: テスト・最適化

- [ ] バックテスト実装
- [ ] パラメータ最適化
- [ ] 本番環境テスト
