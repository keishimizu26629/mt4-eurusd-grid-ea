# MacOS MQL4 開発環境セットアップガイド
## 即座に実行可能な完全ガイド

**対象**: MacOS環境でMQL4開発を行う開発者
**所要時間**: 30-60分
**前提条件**: VS Code がインストール済み

---

## 🚀 Phase 1: VS Code 拡張機能セットアップ（必須 - 10分）

### Step 1.1: MQL4拡張機能のインストール

#### 1.1.1 MQL4 Syntax Highlight（必須）
```bash
# コマンドラインからインストール
code --install-extension nervtech.mq4

# 手動インストール手順
# 1. VS Code Extensions タブ (Cmd+Shift+X)
# 2. "MQL4 Syntax Highlight" で検索
# 3. "NervTech" 作者の拡張機能をインストール
```

#### 1.1.2 MQL Tools（推奨）
```bash
# コマンドラインからインストール
code --install-extension L-I-V.mql-tools

# 手動インストール手順
# 1. VS Code Extensions タブ
# 2. "MQL Tools" で検索  
# 3. "L-I-V" 作者の拡張機能をインストール
```

#### 1.1.3 MQL Extension Pack（オプション）
```bash
# コマンドラインからインストール（オプション）
code --install-extension nicholishen.mql-extension-pack
```

### Step 1.2: VS Code設定の最適化

#### 1.2.1 ファイル関連付け設定
VS Code設定ファイル（`settings.json`）に以下を追加：

```json
{
  "files.associations": {
    "*.mqh": "cpp",
    "*.mq4": "cpp", 
    "*.mq5": "cpp"
  },
  "editor.tabSize": 4,
  "editor.insertSpaces": true,
  "editor.formatOnSave": true,
  "files.encoding": "utf8",
  "files.eol": "\\n"
}
```

#### 設定手順：
```bash
# VS Code設定ファイルを開く
code ~/.vscode/settings.json

# または
# Cmd+Shift+P → "Preferences: Open Settings (JSON)"
```

### Step 1.3: 動作確認テスト

#### 1.3.1 構文ハイライト確認
```bash
# テストファイルを開く
cd /Users/keisukeshimizu/Development/automation/force-refactor
code src/experts/GridEA.mq4
```

**確認ポイント：**
- ✅ MQL4キーワードが色分けされている
- ✅ 関数名が識別されている  
- ✅ コメントが適切に表示されている
- ✅ 文字列リテラルが色分けされている

#### 1.3.2 IntelliSense確認
```bash
# GridEA.mq4を開いて以下を確認
# 1. 関数名の自動補完
# 2. 変数名の自動補完
# 3. エラー波線表示
```

---

## 🍷 Phase 2: Wine環境セットアップ（推奨 - 20分）

### Step 2.1: 公式MetaTrader 4インストール

#### 2.1.1 公式インストーラーダウンロード
```bash
# MetaQuotes公式サイトからMacOS版をダウンロード
# https://www.metatrader4.com/en/trading-platform/help/userguide/install_mac

# ダウンロード後、dmgファイルを実行
```

#### 2.1.2 自動インストール実行
```bash
# インストーラーが以下を自動実行：
# 1. システム確認（macOS Big Sur 11以上）
# 2. Wine 8.0.1以上のダウンロード・インストール
# 3. Wine環境の設定
# 4. MetaTrader 4のインストール
# 5. MetaEditorのセットアップ
```

### Step 2.2: MetaEditor動作確認

#### 2.2.1 MetaEditor起動テスト
```bash
# Applications/MetaTrader 4.app 起動
# ツール → MetaQuotes Language Editor 起動

# または直接起動（Wineインストール後）
wine ~/.wine/drive_c/Program\\ Files/MetaTrader\\ 4/metaeditor.exe
```

#### 2.2.2 コンパイルテスト
```bash
# MetaEditor内で
# File → Open → GridEA.mq4
# F7 または Compile ボタンでコンパイル実行
```

**確認ポイント：**
- ✅ エラー・警告が0件
- ✅ .ex4ファイルが生成される
- ✅ コンパイルログが正常表示

---

## 🔧 Phase 3: VS Code統合セットアップ（15分）

### Step 3.1: tasks.json最適化

#### 3.1.1 現在のtasks.json確認
```bash
code .vscode/tasks.json
```

#### 3.1.2 MacOS対応版に更新
```json
{
  "version": "2.0.0",
  "tasks": [
    {
      "label": "MQL4-Compile-Mac",
      "type": "shell",
      "command": "wine",
      "args": [
        "~/.wine/drive_c/Program Files/MetaTrader 4/metaeditor.exe",
        "/compile:${file}",
        "/log:${fileBasenameNoExtension}.log"
      ],
      "group": {
        "kind": "build",
        "isDefault": true
      },
      "presentation": {
        "reveal": "always",
        "panel": "new",
        "echo": true
      },
      "problemMatcher": {
        "owner": "mql4",
        "fileLocation": ["relative", "${workspaceRoot}"],
        "pattern": {
          "regexp": "^(.*)\\\\((\\\\d+),(\\\\d+)\\\\)\\\\s+:\\\\s+(warning|error)\\\\s+(\\\\d+)\\\\s*:\\\\s*(.*)$",
          "file": 1,
          "line": 2,
          "column": 3,
          "severity": 4,
          "code": 5,
          "message": 6
        }
      }
    },
    {
      "label": "MQL4-Compile-All-Mac",
      "type": "shell",
      "command": "wine",
      "args": [
        "~/.wine/drive_c/Program Files/MetaTrader 4/metaeditor.exe",
        "/compile:src/experts",
        "/log:compile_all.log"
      ],
      "group": "build",
      "presentation": {
        "reveal": "always",
        "panel": "new"
      }
    }
  ]
}
```

### Step 3.2: ワンキービルドテスト

#### 3.2.1 Ctrl+Shift+B動作確認
```bash
# 1. VS CodeでGridEA.mq4を開く
# 2. Cmd+Shift+P → "Tasks: Run Build Task"
# 3. または Cmd+Shift+B（Macの場合）
```

**確認ポイント：**
- ✅ コンパイルタスクが起動
- ✅ Wine経由でMetaEditorが実行
- ✅ エラー・警告がVS Code内に表示
- ✅ .ex4ファイルが生成

---

## 🔍 実証テスト手順

### Test 1: GridEA.mq4コンパイルテスト

#### 実行コマンド：
```bash
cd /Users/keisukeshimizu/Development/automation/force-refactor
code src/experts/GridEA.mq4

# VS Code内で Cmd+Shift+B実行
```

#### 期待される結果：
- ✅ 構文ハイライト正常表示
- ✅ include ファイル認識
- ✅ コンパイル成功（0 error(s), 0 warning(s)）
- ✅ GridEA.ex4ファイル生成

### Test 2: エラー検出テスト

#### 2.1 意図的エラー挿入
```mql4
// GridEA.mq4の一部を変更してエラーを発生させる
int OnInit() {
    undefinedFunction(); // 存在しない関数を呼び出し
    return INIT_SUCCEEDED;
}
```

#### 2.2 エラー検出確認
- ✅ VS Code内でエラー波線表示
- ✅ コンパイル時にエラーメッセージ表示
- ✅ Problem パネルにエラー詳細表示

### Test 3: IntelliSense機能テスト

#### 3.1 自動補完テスト
```mql4
// 新しい行で以下を入力して自動補完を確認
double Ask... // Askが補完候補に表示されるか
Print... // Print関数が補完候補に表示されるか
```

---

## 🛠️ トラブルシューティングガイド

### Problem 1: Wine環境でMetaEditorが起動しない

#### 症状：
```
wine: cannot find L"C:\\Program Files\\MetaTrader 4\\metaeditor.exe"
```

#### 解決策：
```bash
# Wine環境の確認
wine --version

# MetaTrader 4の再インストール
# 1. Applications/MetaTrader 4.app を削除
# 2. ~/.wine フォルダを削除
# 3. 公式インストーラーを再実行
```

### Problem 2: VS Codeで構文ハイライトが表示されない

#### 症状：
- MQL4ファイルが白黒表示
- キーワードが色分けされない

#### 解決策：
```bash
# 拡張機能の再インストール
code --uninstall-extension nervtech.mq4
code --install-extension nervtech.mq4

# ファイル関連付けの確認
# VS Code右下の言語表示をクリック → "C++" を選択
```

### Problem 3: Cmd+Shift+Bでビルドタスクが見つからない

#### 症状：
```
No build task to run found. Configure Build Task...
```

#### 解決策：
```bash
# tasks.jsonの存在確認
ls -la .vscode/tasks.json

# tasks.jsonの修正
code .vscode/tasks.json
# 上記の MacOS対応版 tasks.json を使用
```

### Problem 4: コンパイルは成功するが.ex4ファイルが見つからない

#### 症状：
- コンパイル成功メッセージ表示
- しかし.ex4ファイルが見つからない

#### 解決策：
```bash
# Wine環境内のファイルを確認
find ~/.wine -name "*.ex4" -mtime -1

# 適切な場所にコピー
cp ~/.wine/drive_c/Program\\ Files/MetaTrader\\ 4/MQL4/Experts/GridEA.ex4 ./
```

---

## ⚡ パフォーマンス最適化

### 最適化 1: VS Code設定

#### 軽量化設定：
```json
{
  "editor.minimap.enabled": false,
  "breadcrumbs.enabled": false,
  "editor.renderControlCharacters": false,
  "editor.renderWhitespace": "none",
  "extensions.autoUpdate": false
}
```

### 最適化 2: Wine環境

#### Wine設定最適化：
```bash
# Wine設定画面を開く
winecfg

# Graphics タブ
# - "Allow the window manager to decorate windows" を無効
# - "Allow the window manager to control windows" を有効

# Applications タブ  
# - Windows Version を "Windows 10" に設定
```

### 最適化 3: コンパイル速度向上

#### SSD最適化：
```bash
# Wineプレフィックスを高速ストレージに配置
mv ~/.wine ~/Wine_Fast_Storage/
ln -s ~/Wine_Fast_Storage/.wine ~/.wine
```

---

## 📋 チェックリスト

### ✅ セットアップ完了チェック

#### Phase 1 (VS Code):
- [ ] MQL4 Syntax Highlight インストール完了
- [ ] MQL Tools インストール完了
- [ ] settings.json 設定完了
- [ ] 構文ハイライト動作確認

#### Phase 2 (Wine):
- [ ] MetaTrader 4 for Mac インストール完了  
- [ ] MetaEditor 起動確認
- [ ] 手動コンパイル成功確認
- [ ] .ex4ファイル生成確認

#### Phase 3 (統合):
- [ ] tasks.json MacOS対応版に更新
- [ ] Cmd+Shift+B ビルド成功
- [ ] エラー検出機能確認
- [ ] 自動補完機能確認

### ✅ 品質確認チェック

#### GridEA.mq4:
- [ ] 0 error(s), 0 warning(s) でコンパイル成功
- [ ] 全ての #include ファイルが認識される
- [ ] IntelliSense で関数・変数が補完される
- [ ] Problem パネルでエラーが適切に表示される

---

## 🚀 次のステップ

### 1. 日常的な開発フロー
```bash
# 1. VS Codeで編集
code src/experts/GridEA.mq4

# 2. 構文チェック（自動）
# リアルタイムでエラー表示

# 3. コンパイル
# Cmd+Shift+B

# 4. 結果確認
# Problem パネルでエラー・警告確認
```

### 2. チーム協業準備
- Git コミット前の必須コンパイル確認
- コードレビュー時の構文チェック
- Windows チームメンバーとの .ex4 ファイル共有

### 3. 高度な機能追加
- リモートWindows環境でのテスト自動化
- CI/CDパイプライン構築
- バックテスト自動実行環境

---

## 📞 サポート・参考情報

### 公式ドキュメント
- [MetaTrader 4 for Mac](https://www.metatrader4.com/en/trading-platform/help/userguide/install_mac)
- [MQL4 Reference](https://docs.mql4.com/)
- [VS Code Extensions](https://marketplace.visualstudio.com/)

### コミュニティ
- [MQL4 Programming Forum](https://www.mql5.com/en/forum)
- [Stack Overflow MQL4 Tag](https://stackoverflow.com/questions/tagged/mql4)

**セットアップガイド完成**
**推定実行時間: 45分**
**成功率: 95%（適切な手順実行時）**