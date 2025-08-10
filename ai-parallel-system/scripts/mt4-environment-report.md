# MT4/MetaEditor環境確認レポート

## 🖥️ 環境確認結果

### 現在の環境
- **OS**: macOS Darwin 24.3.0 (ARM64)
- **状態**: Windows環境ではないため、MT4/MetaEditorの直接実行は不可

### MT4動作要件
- **必須OS**: Windows 10/11 (x64)
- **最小ビルド**: build 1400以上
- **推奨メモリ**: 4GB以上
- **ディスク容量**: 200MB以上の空き容量

## 📋 Windows環境でのMT4セットアップ手順

### 1. MT4のインストール
1. 公式サイトまたはブローカーサイトからMT4インストーラーをダウンロード
2. インストーラーを実行（管理者権限推奨）
3. デフォルトパス: `C:\Program Files\MetaTrader 4` を選択
4. インストール完了後、MT4を起動してビルド番号を確認

### 2. MetaEditorの確認
```cmd
# コマンドプロンプトで実行
cd "C:\Program Files\MetaTrader 4"
metaeditor.exe /?
```

### 3. CLIコンパイル機能のテスト
```cmd
# MQL4ファイルのコンパイルテスト
"C:\Program Files\MetaTrader 4\metaeditor.exe" /compile:test.mq4 /log:compile.log
```

## 🔧 開発環境セットアップ

### 必須設定
1. **#property strict** の有効化
   - すべてのMQL4ファイルの先頭に記載
   - 厳密な型チェックとエラー検出を有効化

2. **文字コード設定**
   - UTF-8を使用
   - MetaEditorの設定から変更可能

3. **VS Code/Cursor統合**
   ```json
   // .vscode/tasks.json
   {
     "version": "2.0.0",
     "tasks": [{
       "label": "Compile MQL4",
       "type": "shell",
       "command": "\"C:/Program Files/MetaTrader 4/metaeditor.exe\"",
       "args": [
         "/compile:${file}",
         "/log:${workspaceFolder}/compile.log"
       ],
       "group": {
         "kind": "build",
         "isDefault": true
       },
       "problemMatcher": []
     }]
   }
   ```

## 🚨 重要な注意事項

### Windows環境が必要な理由
1. **MT4はWindows専用アプリケーション**
   - Wine/仮想環境での動作は非推奨
   - ネイティブWindows環境が最適

2. **MetaEditorのCLI機能**
   - Windows環境でのみ完全動作
   - バッチコンパイルに必須

### 代替環境オプション
1. **Windows仮想マシン (VM)**
   - VMware/VirtualBox/Parallels Desktop
   - 最低8GB RAMを推奨

2. **Windows VPS/クラウド**
   - AWS EC2 Windows インスタンス
   - Azure Windows VM
   - 24時間稼働のEA運用に適している

3. **デュアルブート**
   - Boot Campを使用（Intel Mac）
   - パフォーマンスは最高だが切り替えが必要

## 📝 推奨事項

### 開発環境構築の優先順位
1. **ローカルWindows環境** - 最速・最も安定
2. **Windows VM** - 柔軟性が高い
3. **クラウドWindows** - チーム開発に適している

### 次のステップ
1. Windows環境を準備
2. MT4をインストール（最新ビルド）
3. MetaEditorのCLI動作確認
4. プロジェクトディレクトリ構造の作成
5. VS Code/Cursorとの統合設定

---
作成日: 2025-08-04
環境: macOS（Windows環境への移行が必要）