# Phase 1: コンパイル・基本動作検証

## 🎯 目標

全コンポーネントのコンパイル成功と基本機能動作確認

## 📅 期間

Week 1-2（推定 14 日間）

## 🔧 実行タスク

### 1. 開発環境確認

- [ ] Windows 10/11 環境の確認
- [ ] MetaTrader 4 (build ≥ 1400) インストール確認
- [ ] MetaEditor コンパイラ動作確認
- [ ] VS Code + MQL Tools 拡張機能セットアップ

### 2. コンパイル検証

- [ ] `src/experts/GridEA.mq4` 単体コンパイル
- [ ] 依存関係ファイルの解決確認
  - [ ] `GridManager.mqh` コンパイル
  - [ ] `TechnicalAnalysis.mqh` コンパイル
  - [ ] `RiskManager.mqh` コンパイル
  - [ ] `APIClient.mqh` コンパイル（HTTP 実装修正必要）
- [ ] 全ファイル統合コンパイル実行

### 3. APIClient.mqh 修正

**🚨 重要**: 現在`SendHTTPRequest`関数が空の result を返している

#### 修正が必要な箇所

```mql4
// 現在の問題: line 234で空のresultを返している
string SendHTTPRequest(string url, string data, string method, string apiKey) {
    string result = "";
    // ... ヘッダー設定のみで実際のHTTP通信なし
    return result; // 常に空文字列
}
```

#### 修正内容

- [ ] WinInet.dll 関数を使用した HTTP 通信実装
- [ ] レスポンス読み取り処理の実装
- [ ] エラーハンドリングの追加
- [ ] タイムアウト処理の実装

### 4. 基本パラメータ設定

- [ ] MagicNumber: 12345 設定確認
- [ ] GridStepPips: 20.0 設定確認
- [ ] MaxPositions: 11 設定確認
- [ ] LotsBase: 0.01（最小ロット）設定確認

### 5. Demo 環境テスト

- [ ] Demo 口座での EA 起動確認
- [ ] 初期化処理の正常動作確認
- [ ] エラーログの確認
- [ ] 基本的なティック処理動作確認

## ✅ 成功基準

- [ ] 0 errors, ≤ 2 warnings でコンパイル成功
- [ ] .ex4 ファイル正常生成
- [ ] Demo 環境での基本起動確認
- [ ] 初期化エラーなし
- [ ] ログ出力正常

## 🚨 リスク軽減策

- [ ] コンパイルエラー時の代替開発環境準備
- [ ] 専門技術者によるコードレビュー実施
- [ ] バックアップ環境での並行テスト

## 📊 完了判定

- 全てのチェックボックスが完了
- コンパイルログにエラーがない
- Demo 環境で 30 分以上エラーなく動作

## 🔄 次の Phase への条件

- Phase 1 の全タスク完了
- 技術的問題の解決
- チーム承認の取得

---

**作成日**: 2025-01-04
**更新日**: 定期見直し（毎週金曜日）
**担当者**: 開発チーム
