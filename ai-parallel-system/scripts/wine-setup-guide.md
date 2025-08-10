# Wine環境構築ガイド - Apple Silicon Mac対応
## MT4 Grid EA開発用

---

## 🍷 環境構築ステータス

### ✅ 完了事項
- Rosetta 2インストール完了
- Winetricks インストール完了
- 依存関係（cabextract, p7zip, unzip）インストール完了

### ⚠️ 未完了事項
- Wine本体のインストール（sudo権限問題）
- Wine環境初期設定
- MT4/MetaEditor動作確認

---

## 🔧 Wine環境セットアップ手順

### Step 1: Wine本体インストール
```bash
# 方法1: Homebrew Cask（管理者権限必要）
# sudo権限が要求される場合があります
brew install --cask wine-stable

# 方法2: 代替手段 - PlayOnMac使用
brew install --cask playonmac

# 方法3: CrossOver Commercial（有料だが安定）
# https://www.codeweavers.com/crossover からダウンロード
```

### Step 2: Apple Silicon対応設定
```bash
# Rosetta 2確認
arch -x86_64 uname -m  # i386と表示されればOK

# Wine環境の初期化
export WINEPREFIX="$HOME/.wine-mt4"
export WINEARCH=win64

# Wine設定起動（GUI設定ツール）
winecfg
```

### Step 3: 必須ランタイムインストール
```bash
# .NET Framework 4.8
winetricks --unattended dotnet48

# Visual C++ 2019 Redistributable
winetricks --unattended vcrun2019

# Windows 10 mode設定
winetricks --unattended win10
```

### Step 4: 日本語フォント設定
```bash
# 日本語フォントのインストール
winetricks --unattended corefonts fakejapanese

# レジストリ設定
cat > japanese_font.reg << 'EOF'
Windows Registry Editor Version 5.00

[HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Windows NT\CurrentVersion\FontSubstitutes]
"MS Gothic"="IPAMonaGothic"
"MS PGothic"="IPAMonaGothic"
"MS UI Gothic"="IPAMonaGothic"
EOF

wine regedit japanese_font.reg
```

---

## 🎯 MT4/MetaEditor テスト計画

### Phase 1: MT4基本動作確認
```bash
# MT4インストーラーのダウンロード（デモ版）
wget -O mt4setup.exe "https://download.mql5.com/cdn/web/metaquotes.software.corp/mt4/mt4setup.exe"

# MT4インストール実行
wine mt4setup.exe

# 基本起動テスト
wine ~/.wine-mt4/drive_c/Program\ Files/MetaTrader\ 4/terminal.exe
```

### Phase 2: MetaEditor動作確認
```bash
# MetaEditor単体起動テスト
wine ~/.wine-mt4/drive_c/Program\ Files/MetaTrader\ 4/metaeditor.exe

# CLIコンパイルテスト
cat > test.mq4 << 'EOF'
#property strict
void OnStart() {
    Print("Hello from Wine MT4!");
}
EOF

wine ~/.wine-mt4/drive_c/Program\ Files/MetaTrader\ 4/metaeditor.exe /compile:test.mq4
```

### Phase 3: 日本語表示確認
```bash
# 日本語文字化け対策
export LANG=ja_JP.UTF-8
export LC_ALL=ja_JP.UTF-8

# フォント確認
wine ~/.wine-mt4/drive_c/windows/system32/notepad.exe
```

---

## 🚨 Apple Silicon特有の問題と対策

### 問題1: Wine Stableインストール失敗
**原因**: GStreamerの依存関係でsudo権限が必要
**対策**: 
- PlayOnMac使用
- CrossOver Commercial版使用
- Docker Wine環境構築

### 問題2: MetaEditor GUI問題
**原因**: Wine上でのWindows GUIレンダリング問題
**対策**:
```bash
# X11フォワーディング有効化
export DISPLAY=:0.0

# Wine DLL設定
winetricks --unattended gdiplus msxml6 vcrun2019
```

### 問題3: MT4ブローカー接続問題  
**原因**: SSL/TLS証明書・ネットワーク設定
**対策**:
```bash
# 証明書インストール
winetricks --unattended certs

# Windows 10互換モード
winetricks --unattended win10
```

---

## 🔍 トラブルシューティングコマンド

### Wine環境診断
```bash
# Wine情報確認
wine --version
winetricks --version

# 設定確認
winecfg

# プロセス確認
wine tasklist

# レジストリエディタ
wine regedit

# Wine環境クリーンアップ
rm -rf ~/.wine-mt4
```

### ログ確認
```bash
# Wine詳細ログ有効化
export WINEDEBUG=+all
wine command.exe

# MT4ログ確認
tail -f ~/.wine-mt4/drive_c/Program\ Files/MetaTrader\ 4/Logs/
```

---

## 📊 現在の状況と次ステップ

### 現在の状況
- ✅ **Rosetta 2**: インストール完了
- ✅ **Winetricks**: インストール完了  
- ⚠️ **Wine本体**: sudo権限問題で未完了
- ❌ **MT4環境**: 未構築

### 次ステップ（優先度順）
1. **Wine本体インストール完了** - PlayOnMac or CrossOver検討
2. **Wine Prefix作成** - MT4専用環境構築
3. **ランタイムインストール** - .NET Framework, VC++
4. **MT4インストール** - デモ環境での動作確認
5. **MetaEditorテスト** - コンパイル機能確認

### 代替案
**Plan A**: PlayOnMac経由でのWine環境
**Plan B**: CrossOver Commercial版（$59.95）
**Plan C**: Docker Wine環境構築
**Plan D**: Parallels Desktop回帰（確実だが有料）

---

## ⏰ 時間見積もり

### 楽観的シナリオ（2時間）
- Wine本体インストール成功: 30分
- 初期設定・ランタイム: 60分
- MT4インストール・テスト: 30分

### 現実的シナリオ（4時間）
- Wine本体問題解決: 120分
- 初期設定・トラブル対応: 90分
- MT4動作確認・調整: 30分

### 悲観的シナリオ（8時間）
- Wine環境構築困難: 240分
- 互換性問題解決: 180分
- 代替案検討・実装: 120分

---

**作成日**: 2025-08-04  
**対象環境**: Apple Silicon Mac (ARM64)  
**目標**: MT4/MetaEditor Wine環境構築