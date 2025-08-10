# MQL4 クロスプラットフォーム開発フロー提案書

## 概要
MacOS環境でのMQL4開発を効率化し、Windowsチームメンバーとの協業を円滑にするための開発ワークフロー提案。

---

## 1. MacOS開発環境の推奨セットアップ

### 🛠️ Option A: 公式Wine環境（推奨）
```bash
# MetaQuotes公式インストーラー使用
# macOS Big Sur (11) 以上対応
# M1/M2/M3プロセッサー対応済み
# Wine 8.0.1以上自動セットアップ
```

**メリット：**
- 公式サポートあり
- 自動設定で即座に利用可能
- MetaEditor + MetaTrader 4完全対応
- 最新バージョン自動更新

**制約：**
- 初期インストール時間要
- Wine環境特有の安定性課題

### 🛠️ Option B: CrossOver環境
```bash
# CodeWeavers CrossOver使用
# 2週間無料トライアル利用可能
# 商用ライセンス: $59.95/年
```

**メリット：**
- 商用サポートあり
- 高い互換性と安定性
- GUI管理しやすい

**制約：**
- 有料ライセンス必要
- 年間維持費用発生

### 🛠️ Option C: VS Code開発環境（構文支援のみ）
```bash
# 拡張機能インストール
code --install-extension nervtech.mq4
code --install-extension L-I-V.mql-tools
```

**設定追加：**
```json
// settings.json
{
  "files.associations": {
    "*.mqh": "cpp",
    "*.mq4": "cpp",
    "*.mq5": "cpp"
  }
}
```

---

## 2. 推奨開発ワークフロー

### 🔄 フェーズ1: 開発・編集（MacOS）
```
VS Code + MQL4拡張機能
↓
構文ハイライト + IntelliSense
↓
ローカルでの構文チェック・リファクタリング
```

### 🔄 フェーズ2: コンパイル・テスト
**Option 2A: ローカルWine環境**
```bash
# コンパイル実行
wine metaeditor.exe /compile:"MQL4/Experts/MyEA.mq4"

# バッチコンパイル
wine metaeditor.exe /compile:src/experts /log:compile_all.log
```

**Option 2B: リモートWindows環境**
```bash
# SSH/RDP経由でWindows環境接続
# ファイル同期後リモートコンパイル
rsync -av src/ windows-server:/MT4/MQL4/
ssh windows-server "metaeditor.exe /compile:MQL4/Experts/MyEA.mq4"
```

### 🔄 フェーズ3: 統合・デプロイ
```
GitHub Actions / GitLab CI
↓
Windowsランナーでの自動コンパイル
↓
成果物の自動配布
```

---

## 3. チーム協業方法

### 👥 役割分担案

**MacOSメンバー：**
- ✅ ソースコード編集・リファクタリング
- ✅ アルゴリズム設計・実装
- ✅ 構文チェック・コードレビュー
- ✅ ドキュメント作成
- ❌ 最終コンパイル（Windowsメンバーに依頼）

**Windowsメンバー：**
- ✅ 最終コンパイル・ビルド検証
- ✅ MetaTrader環境でのテスト実行
- ✅ バックテスト・フォワードテスト
- ✅ 本番環境デプロイ
- ❌ 構文編集（MacOSメンバーの成果物を使用）

### 📝 コミュニケーションフロー
```
1. MacOS → コード実装・プッシュ
2. Windows → プル・コンパイル確認
3. Windows → エラー報告（あれば）
4. MacOS → 修正・再プッシュ
5. Windows → 最終テスト・デプロイ
```

---

## 4. CI/CDパイプライン自動化案

### 🤖 GitHub Actions設定例
```yaml
name: MQL4 Build Pipeline

on:
  push:
    branches: [ main, develop ]
  pull_request:
    branches: [ main ]

jobs:
  compile:
    runs-on: windows-latest
    steps:
    - uses: actions/checkout@v3
    
    - name: Setup MetaEditor
      run: |
        # MetaTrader 4インストール
        choco install metatrader4
        
    - name: Compile MQL4 Files
      run: |
        "C:/Program Files/MetaTrader 4/metaeditor.exe" /compile:src/experts /log:compile_all.log
        
    - name: Upload Artifacts
      uses: actions/upload-artifact@v3
      with:
        name: compiled-ea
        path: |
          **/*.ex4
          compile_all.log
```

### 🔧 自動テストパイプライン
```yaml
  backtest:
    needs: compile
    runs-on: windows-latest
    steps:
    - name: Run Backtest
      run: |
        # バックテスト自動実行
        # 結果レポート生成
```

---

## 5. 必要なツール・拡張機能一覧

### VS Code拡張機能
- **MQL4 Syntax Highlight** (nervtech.mq4) - 必須
- **MQL Tools** (L-I-V.mql-tools) - 推奨
- **MQL Extension Pack** (nicholishen) - オプション

### 開発支援ツール
- **Wine/CrossOver** - MetaEditor実行用
- **Git** - バージョン管理
- **SSH/RDP** - リモートアクセス用

### ファイル同期
```bash
# 推奨同期方法
rsync -av --delete src/ remote:/path/to/MT4/MQL4/
```

---

## 6. セキュリティ・品質管理

### 🔒 セキュリティ対策
- API キー・認証情報のハードコーディング禁止
- 設定ファイル(.ini)での機密情報管理
- リモート環境のアクセス制御

### 🎯 品質保証
- **必須：** 全コンパイル警告の解決
- **必須：** バックテストでの動作検証
- **推奨：** フォワードテストでの実証
- **推奨：** コードレビューの実装

---

## 7. コスト・時間効率

### 💰 初期コスト
- **無料オプション：** VS Code + 公式Wine環境
- **有料オプション：** CrossOver ($59.95/年)
- **リモート環境：** VPS/クラウドWindows ($10-50/月)

### ⏱️ 時間効率
- **開発時間：** MacOS環境で50%短縮可能
- **コンパイル時間：** リモート環境で10倍高速化
- **テスト時間：** 自動化で80%削減可能

---

## 8. 実装優先度

### 🟢 Phase 1（即座実装）
1. VS Code拡張機能インストール
2. .vscode/tasks.json設定最適化
3. Git協業フロー確立

### 🟡 Phase 2（1週間以内）
1. Wine/CrossOver環境構築
2. リモートWindows環境セットアップ
3. 自動同期スクリプト作成

### 🔴 Phase 3（1ヶ月以内）
1. CI/CDパイプライン構築
2. 自動テスト環境構築
3. 品質管理プロセス確立

---

## まとめ

MacOS環境でのMQL4開発は、適切なツールチェーンと協業プロセスにより、Windows環境と同等以上の開発効率を実現可能です。VS Code + 拡張機能による開発環境と、Wine/リモート環境によるコンパイル環境の組み合わせが最も実用的なソリューションとなります。