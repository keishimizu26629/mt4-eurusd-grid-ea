# テスト・検証計画書

## 📋 概要

MT4 EUR/USD 売り専用グリッド EA の包括的テスト・検証戦略

**目的**: EA 品質の担保と本番運用での安全性確保
**対象期間**: 2025 年 1 月-2 月（8 週間）
**品質目標**: ゼロ欠陥による本番リリース
**テスト方針**: 段階的テスト・継続的検証・リスクベーステスト

---

## 🎯 テスト戦略と目標

### 品質目標

- **機能品質**: 全機能 100%正常動作
- **性能品質**: 目標パフォーマンス指標達成
- **信頼性品質**: 99.9%以上の稼働率
- **セキュリティ品質**: ゼロ脆弱性
- **ユーザビリティ**: 運用者にとって管理しやすい設計

### テストレベル階層

```
Level 4: 受入テスト（本番環境）
├── Level 3: システムテスト（統合環境）
├── Level 2: 統合テスト（テスト環境）
└── Level 1: 単体テスト（開発環境）
```

---

## 🔍 Level 1: 単体テスト（Week 1-2）

### 1.1 コンパイルテスト

#### 目標

全 MQL ファイルのエラーフリーコンパイル確認

#### テスト対象

```
src/experts/GridEA.mq4          (メインEA)
src/include/GridManager.mqh     (グリッド管理)
src/include/TechnicalAnalysis.mqh (テクニカル分析)
src/include/RiskManager.mqh     (リスク管理)
src/include/APIClient.mqh       (API通信)
```

#### テスト手順

```bash
# 1. 個別ファイルコンパイル
metaeditor.exe /compile:src/experts/GridEA.mq4 /log:compile_main.log

# 2. 全ファイル一括コンパイル
metaeditor.exe /compile:src/experts /log:compile_all.log

# 3. 警告解析
# 許容警告: unused variable (軽微)
# 非許容警告: type conversion, deprecated function
```

#### 合格基準

- [ ] **Error**: 0 個
- [ ] **Critical Warning**: 0 個
- [ ] **Minor Warning**: ≤ 2 個
- [ ] **.ex4 ファイル生成**: 正常
- [ ] **ファイルサイズ**: 50KB 以下（最適化確認）

### 1.2 構文・静的解析テスト

#### 検証項目

1. **MQL4 規約準拠**

   - #property strict 使用確認
   - 適切な型宣言
   - メモリリーク防止（new/delete 対応）

2. **コーディング標準**

   - 変数命名規則（camelCase）
   - 関数命名規則（PascalCase）
   - 適切なコメント（日本語対応）

3. **エラーハンドリング**
   - GetLastError()の適切な使用
   - 例外処理の実装確認
   - リソース解放の確認

#### 静的解析チェックリスト

```cpp
// ✅ 良い例
int ticket = OrderSend(Symbol(), OP_SELL, lots, Bid, 3, 0, 0, comment, magic, 0, clrRed);
if(ticket < 0) {
    int error = GetLastError();
    Print("Order failed: ", error);
    return false;
}

// ❌ 悪い例（エラーハンドリングなし）
int ticket = OrderSend(Symbol(), OP_SELL, lots, Bid, 3, 0, 0, comment, magic, 0, clrRed);
```

### 1.3 関数別単体テスト

#### GridManager.mqh

```cpp
テスト関数一覧:
□ GridLot(int positionNumber) - ロット計算正確性
□ CountPositions() - ポジション数カウント精度
□ CheckGridDistance() - グリッド間隔判定
□ CloseAllPositions() - 全決済機能
□ UpdateTakeProfits() - TP更新処理
□ GetTotalProfit() - 損益計算精度
```

#### TechnicalAnalysis.mqh

```cpp
テスト関数一覧:
□ IsBelowEMA200() - EMA200判定精度
□ IsHighZone() - 高値圏判定ロジック
□ HasReversalSignal() - 反転シグナル検出
□ CalculateZScore() - Z-Score計算精度
□ GetRSI() - RSI計算精度
□ GetATR() - ATR計算精度
```

#### RiskManager.mqh

```cpp
テスト関数一覧:
□ CheckRiskLimits() - リスク限界監視
□ CheckMarginForOrder() - 証拠金チェック
□ CalculateMaxLoss() - 最大損失計算
□ GetMarginLevel() - 証拠金レベル取得
□ EmergencyStop() - 緊急停止機能
```

#### APIClient.mqh

```cpp
テスト関数一覧:
□ GetOpenRouterSignal() - AI判定取得
□ HasUpcomingHighImpactEvent() - 経済指標確認
□ SendHTTPRequest() - HTTP通信処理
□ ParseJSONResponse() - JSON解析処理
□ HandleAPIError() - APIエラー処理
```

---

## 🔧 Level 2: 統合テスト（Week 3-4）

### 2.1 モジュール間連携テスト

#### テストシナリオ

1. **初期化フロー**

   ```
   OnInit() → コンポーネント初期化 → 設定読み込み → API接続確認
   ```

2. **取引実行フロー**

   ```
   OnTick() → 分析実行 → フィルター確認 → ポジション開設 → リスク監視
   ```

3. **異常処理フロー**
   ```
   エラー検出 → ログ出力 → 安全停止 → 通知送信
   ```

### 2.2 API 統合テスト

#### OpenRouter API 統合

```json
テストケース:
{
  "valid_request": {
    "symbol": "EURUSD",
    "features": {...},
    "expected_response": {"action": "sell", "probability": 0.82}
  },
  "api_timeout": {
    "timeout": 30000,
    "expected_behavior": "デフォルト判定に切り替え"
  },
  "api_error": {
    "status_code": 401,
    "expected_behavior": "フィルター無効化"
  }
}
```

#### Economic Calendar API 統合

```json
テストケース:
{
  "upcoming_event": {
    "event": "ECB Rate Decision",
    "time_to_event": "2h",
    "expected_behavior": "エントリー停止"
  },
  "no_events": {
    "next_event": "24h later",
    "expected_behavior": "通常取引継続"
  }
}
```

### 2.3 設定ファイル統合テスト

#### settings.ini 読み込みテスト

```ini
[Test Cases]
# Case 1: デフォルト値
GridStepPips=20
MaxPositions=11
LotsBase=0.01

# Case 2: 境界値
GridStepPips=10     # 最小値
MaxPositions=1      # 最小値
LotsBase=0.01       # 最小値

# Case 3: 異常値
GridStepPips=0      # エラーハンドリング確認
MaxPositions=100    # 上限チェック
LotsBase=10.0       # 過大値チェック
```

---

## 📊 Level 3: システムテスト（Week 5-6）

### 3.1 バックテスト詳細仕様

#### テスト期間設定

```ini
[Primary Backtest]
期間: 2022年1月 - 2024年12月（3年間）
通貨ペア: EURUSD
時間軸: M5（実行用）, H4（分析用）
データ品質: 99.9%品質（Tick Data Suite使用）
```

#### テスト条件

```ini
[Backtest Conditions]
初期証拠金: $10,000
スプレッド: 変動（平均1.5pips）
スリッページ: 現実的設定（0.5-2.0pips）
手数料: ブローカー手数料込み
遅延: ネットワーク遅延シミュレーション（10-50ms）
```

#### シナリオ別テスト

##### シナリオ 1: トレンド相場

```
期間: 2022年上半期
特徴: EUR/USD下降トレンド
期待結果: グリッド戦略有利
目標: +20%以上の収益
```

##### シナリオ 2: レンジ相場

```
期間: 2022年下半期
特徴: 1.05-1.10の狭いレンジ
期待結果: 頻繁な利確
目標: +15%以上の収益
```

##### シナリオ 3: ボラティル相場

```
期間: 2023年（米利上げ期）
特徴: 高いボラティリティ
期待結果: リスク管理機能確認
目標: ドローダウン≤20%
```

##### シナリオ 4: 重要イベント期間

```
期間: 2024年米大統領選挙前後
特徴: 重要イベントフィルター確認
期待結果: イベント回避動作
目標: 重要イベント中の取引停止
```

#### バックテスト成功基準

- [ ] **総収益率**: +45%以上（3 年間）
- [ ] **年間平均**: +15%以上
- [ ] **最大ドローダウン**: ≤20%
- [ ] **勝率**: ≥65%
- [ ] **プロフィットファクター**: ≥1.6
- [ ] **シャープレシオ**: ≥1.2
- [ ] **最大連続負け**: ≤5 回
- [ ] **平均保有時間**: ≤72 時間

### 3.2 ストレステスト

#### 極端市場条件テスト

1. **フラッシュクラッシュ**: 2015 年 1 月 15 日（スイスフラン大暴落）
2. **COVID-19 ショック**: 2020 年 3 月（急激な市場変動）
3. **Brexit 投票日**: 2016 年 6 月 24 日（政治的不確実性）

#### リソース制限テスト

- **低証拠金テスト**: $1,000 での動作確認
- **高ポジション数テスト**: 最大 11 ポジション時の動作
- **ネットワーク障害テスト**: API 接続失敗時の処理

---

## 🔄 Level 4: 受入テスト（Week 7-8）

### 4.1 フォワードテスト

#### テスト環境

```ini
[Forward Test Environment]
口座タイプ: Demo口座（実環境同等）
初期資金: $5,000
期間: 4週間（28営業日）
監視レベル: 24時間監視
データ記録: 全取引・全ログ記録
```

#### 毎日の確認項目

- [ ] EA 正常稼働確認
- [ ] ポジション状況確認
- [ ] API 接続状況確認
- [ ] エラーログ確認
- [ ] パフォーマンス指標確認

#### 週次評価項目

- [ ] 週間収益率分析
- [ ] ドローダウン状況
- [ ] 取引頻度・取引時間分析
- [ ] フィルター機能効果測定
- [ ] リスク管理機能検証

### 4.2 本番同等環境テスト

#### インフラテスト

- [ ] **サーバー安定性**: 99.9%以上稼働
- [ ] **ネットワーク安定性**: レイテンシ ≤100ms
- [ ] **データ同期**: リアルタイム価格取得
- [ ] **セキュリティ**: 不正アクセス防止

#### 運用テスト

- [ ] **監視ダッシュボード**: 正常表示
- [ ] **アラート機能**: タイムリーな通知
- [ ] **レポート機能**: 正確なレポート生成
- [ ] **バックアップ**: 自動バックアップ動作

---

## 🛡️ セキュリティテスト

### 脆弱性テスト

- [ ] **API キー保護**: 暗号化保存確認
- [ ] **通信暗号化**: HTTPS 通信確認
- [ ] **アクセス制御**: 不正アクセス防止
- [ ] **ログ保護**: 機密情報漏洩防止

### ペネトレーションテスト（オプション）

- [ ] **外部アクセス**: ファイアウォール確認
- [ ] **内部脅威**: 権限設定確認
- [ ] **データ漏洩**: 機密データ保護確認

---

## 📈 パフォーマンステスト

### 負荷テスト

- [ ] **同時接続**: 複数 API 同時接続
- [ ] **大量データ**: 大量履歴データ処理
- [ ] **メモリ使用量**: 長期稼働時のメモリリーク確認
- [ ] **CPU 使用率**: 高負荷時の処理能力

### レスポンステスト

- [ ] **取引執行速度**: 平均 ≤500ms
- [ ] **API 応答時間**: 平均 ≤3 秒
- [ ] **画面更新**: リアルタイム更新確認

---

## 📋 品質保証プロセス

### テスト実行管理

```
計画 → 設計 → 実行 → 評価 → 改善
```

### 欠陥管理プロセス

1. **欠陥発見** → 詳細記録
2. **重要度分類** → Critical/High/Medium/Low
3. **修正計画** → 修正期限設定
4. **修正確認** → 再テスト実施
5. **承認** → 品質責任者承認

### テストデータ管理

- **マスターデータ**: 参照用固定データセット
- **テストデータ**: シナリオ別データセット
- **比較データ**: 期待結果データセット

---

## 🔧 テスト環境とツール

### 必要ツール

- **MetaTrader 4**: バックテスト・フォワードテスト
- **Strategy Tester**: MT4 内蔵テストツール
- **Tick Data Suite**: 高品質履歴データ
- **Postman**: API 接続テスト
- **JMeter**: 負荷テスト（オプション）

### テスト環境構成

```
[Development Environment]
- Windows 10/11 + MT4
- VS Code + MQL Tools
- Git version control

[Test Environment]
- Demo MT4 accounts
- API test endpoints
- Monitoring tools

[Production-like Environment]
- Real server hardware
- Production network setup
- Security configurations
```

---

## ✅ 合格基準・評価指標

### Phase 完了基準

#### Phase 1 (単体テスト)

- [ ] 全コンパイルエラー: 0
- [ ] 重要警告: 0
- [ ] 関数テスト合格率: 100%

#### Phase 2 (統合テスト)

- [ ] モジュール間連携: 正常
- [ ] API 統合: 成功率 95%以上
- [ ] 設定ファイル: 正常読み込み

#### Phase 3 (システムテスト)

- [ ] バックテスト成功基準: 全項目クリア
- [ ] ストレステスト: 合格
- [ ] パフォーマンステスト: 基準達成

#### Phase 4 (受入テスト)

- [ ] フォワードテスト: 4 週間完走
- [ ] 本番環境: 稼働確認完了
- [ ] 運用準備: 100%完了

### 総合評価指標

```
品質スコア = (機能品質40% + 性能品質30% + 信頼性20% + セキュリティ10%)
合格ライン: 85点以上
```

---

## 📊 テスト結果管理

### 日次レポート

- テスト実行状況
- 発見された問題
- 修正状況
- 翌日の計画

### 週次レポート

- Phase 進捗状況
- 品質指標推移
- リスク状況
- 計画調整事項

### Phase 完了レポート

- 全テスト結果サマリー
- 品質評価結果
- 残存リスク評価
- 次 Phase 推奨事項

---

**計画策定日**: 2025-01-04
**テスト責任者**: 品質保証責任者
**承認者**: プロジェクトマネージャー
**更新**: 週次レビューにて随時更新
