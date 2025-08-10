# Windows環境移行計画書
## MT4 Grid EA開発プロジェクト対応

---

## 🔍 Windows環境選択肢の詳細比較

### 1. 仮想マシン（VM）ソリューション

#### A. VMware Fusion (macOS)
**性能・機能**
- ✅ 優秀な3D加速とグラフィック性能
- ✅ Unity View（シームレス統合）対応
- ✅ スナップショット機能で環境保存
- ✅ MT4の動作に最適な仮想化技術

**リソース要件**
- RAM: 最低8GB（推奨16GB）
- ストレージ: 100GB以上
- CPU: 4コア以上推奨

**コスト**
- 商用版: $199.99（買い切り）
- Windows 10/11 Pro: $199.99
- **総初期コスト: 約$400**

**セットアップ時間: 2-3時間**

#### B. Parallels Desktop (macOS)
**性能・機能**
- ✅ macOSとの最高レベル統合
- ✅ Coherence Mode（アプリ単体実行）
- ✅ 自動リソース割り当て最適化
- ✅ 1-Clickセットアップ

**リソース要件**
- RAM: 最低8GB（推奨16GB）
- ストレージ: 80GB以上
- CPU: 4コア以上推奨

**コスト**
- 年間サブスクリプション: $99.99/年
- Windows 10/11 Pro: $199.99
- **年間運用コスト: $100**

**セットアップ時間: 1-2時間**

#### C. VirtualBox (無料)
**性能・機能**
- ✅ 完全無料のオープンソース
- ❌ 3D加速機能が限定的
- ❌ MT4のグラフィック描画が重い場合あり
- ✅ 基本的な開発には十分

**リソース要件**
- RAM: 最低6GB（推奨12GB）
- ストレージ: 80GB以上
- CPU: 4コア以上推奨

**コスト**
- VirtualBox: 無料
- Windows 10/11 Pro: $199.99
- **総初期コスト: $200**

**セットアップ時間: 3-4時間**

### 2. VPS/クラウドWindows環境

#### A. AWS EC2 Windows インスタンス
**推奨構成: t3.medium（2 vCPU, 4GB RAM）**
- ✅ 24時間稼働可能
- ✅ 自動バックアップ・スナップショット
- ✅ 世界中からアクセス可能
- ✅ スケーラブル

**月額コスト計算**
- インスタンス料金: $33.41/月
- EBS ストレージ（100GB）: $10/月
- データ転送: $5-10/月
- **月額総コスト: 約$50**

**年間コスト: $600**

#### B. Microsoft Azure Windows VM
**推奨構成: Standard_B2s（2 vCPU, 4GB RAM）**
- ✅ Windowsライセンス込み
- ✅ Azure Active Directory統合
- ✅ 優秀なRDP性能

**月額コスト計算**
- VM料金: $70.08/月（Windows込み）
- ストレージ（128GB SSD）: $19.71/月
- **月額総コスト: 約$90**

**年間コスト: $1,080**

#### C. Google Cloud Platform (GCP)
**推奨構成: e2-standard-2（2 vCPU, 8GB RAM）**
- ✅ 高性能なネットワーク
- ✅ 競争力のある価格設定
- ✅ 無料枠活用可能

**月額コスト計算**
- インスタンス料金: $48.91/月
- Windows Server ライセンス: $58.40/月
- ストレージ（100GB SSD）: $17/月
- **月額総コスト: 約$124**

**年間コスト: $1,488**

### 3. デュアルブート環境

#### Intel Mac環境
**Boot Camp使用**
- ✅ ネイティブWindows性能（最高速度）
- ✅ 全ハードウェアリソース利用可能
- ❌ OS切り替えに再起動必要
- ❌ macOSとの同時利用不可

**コスト**
- Windows 10/11 Pro: $199.99
- **総初期コスト: $200**

#### Apple Silicon Mac環境
- ❌ Boot Camp非対応
- ❌ ネイティブWindows実行不可
- 仮想化のみ選択可能

### 4. リモートデスクトップソリューション

#### A. Windows VPS + RDP
**推奨アクセス方法**
- Microsoft Remote Desktop（公式クライアント）
- Jump Desktop（高性能サードパーティ）
- Chrome Remote Desktop（無料）

**ネットワーク要件**
- 最低速度: 5Mbps（開発作業）
- 推奨速度: 25Mbps以上（快適な操作）
- レイテンシ: 50ms以下推奨

#### B. VNC/TeamViewer代替案
- TeamViewer Business: $50.90/月
- AnyDesk Professional: $10.99/月
- 自宅Windows PC + VPN接続

---

## 📊 総合比較マトリックス

| 環境 | 初期コスト | 月額コスト | 性能 | セットアップ | 24H稼働 | 推奨度 |
|------|-----------|----------|------|------------|---------|-------|
| Parallels | $300 | $8 | 95% | ⭐⭐⭐⭐⭐ | ❌ | ⭐⭐⭐⭐⭐ |
| VMware | $400 | $0 | 90% | ⭐⭐⭐⭐ | ❌ | ⭐⭐⭐⭐ |
| VirtualBox | $200 | $0 | 70% | ⭐⭐ | ❌ | ⭐⭐⭐ |
| AWS EC2 | $0 | $50 | 85% | ⭐⭐⭐ | ✅ | ⭐⭐⭐⭐ |
| Azure VM | $0 | $90 | 80% | ⭐⭐⭐ | ✅ | ⭐⭐⭐ |
| Boot Camp | $200 | $0 | 100% | ⭐⭐ | ❌ | ⭐⭐⭐ |

---

## 🛠️ MT4開発環境セットアップ手順書（更新版）

### Phase 1: Windows環境準備

#### Parallels Desktop使用の場合
```bash
# 1. Parallels Desktop購入・インストール
# 2. Windows 11 Pro ISOダウンロード
# 3. 新規VM作成
# 推奨設定:
#   - RAM: 8GB
#   - CPU: 4コア
#   - ストレージ: 100GB (動的)
#   - 3D加速: 有効
```

#### AWS EC2使用の場合
```bash
# 1. AWS アカウント作成
# 2. EC2インスタンス起動
#    - AMI: Windows Server 2019/2022
#    - インスタンスタイプ: t3.medium
#    - ストレージ: 100GB gp2
#    - セキュリティグループ: RDP (3389) 開放
# 3. Elastic IP割り当て（固定IP）
# 4. RDP接続確認
```

### Phase 2: MT4環境構築

#### 必須システム要件
```
Windows 10/11 Professional (x64)
.NET Framework 4.7.2以上
Visual C++ Redistributable 2015-2019
最低4GB RAM（推奨8GB）
100GB以上の空きディスク容量
```

#### MT4インストール手順
```cmd
# 1. ブローカーサイトからMT4をダウンロード
# 2. インストーラー実行（管理者権限）
# 3. インストールパス確認
C:\Program Files\MetaTrader 4\

# 4. MetaEditor動作確認
cd "C:\Program Files\MetaTrader 4"
metaeditor.exe /?

# 5. CLIコンパイル テスト
echo #property strict > test.mq4
echo void OnStart() { Print("Hello MQL4"); } >> test.mq4
metaeditor.exe /compile:test.mq4 /log:test.log
type test.log
```

### Phase 3: 開発環境統合

#### VS Code/Cursor設定
```json
// .vscode/settings.json
{
  "files.encoding": "utf8",
  "files.associations": {
    "*.mq4": "cpp",
    "*.mqh": "cpp"
  },
  "C_Cpp.default.defines": [
    "__MQL4__",
    "_WINNT"
  ]
}
```

#### Git設定
```bash
# 改行コード設定（Windows環境）
git config --global core.autocrlf true
git config --global core.safecrlf warn

# .gitignore設定
echo "*.ex4" >> .gitignore
echo "*.log" >> .gitignore
echo "Logs/" >> .gitignore
```

### Phase 4: ネットワーク・API設定

#### ブローカー接続設定
```
必要ポート:
- 443 (HTTPS)
- 80 (HTTP) 
- 1024-65535 (データフィード)

ファイアウォール設定:
- MT4を除外リストに追加
- MetaEditorを除外リストに追加
```

#### 外部API通信設定
```cpp
// WinInet.dll使用時の設定例
#import "wininet.dll"
   int InternetOpenW(string, int, string, string, int);
   int InternetConnectW(int, string, int, string, string, int, int, int);
   int HttpOpenRequestW(int, string, string, string, string, string&[], int, int);
   bool HttpSendRequestW(int, string, int, string, int);
   bool InternetReadFile(int, uchar&[], int, int&);
   bool InternetCloseHandle(int);
#import
```

---

## 📅 移行スケジュールと優先度の提案

### 🚀 短期（1-2週間）- 開発開始のための最低限環境

**目標: MT4/MQL4開発の即座開始**

#### Week 1
**Day 1-2: 環境選択と準備**
- [ ] 予算・要件に基づく環境選択決定
- [ ] Parallels Desktop購入＋Windows 11 Pro導入（推奨）
- [ ] または AWS EC2インスタンス起動

**Day 3-4: MT4セットアップ**
- [ ] MT4のダウンロード・インストール
- [ ] MetaEditorのCLI動作確認
- [ ] 基本的なMQL4コンパイル テスト

**Day 5-7: 開発環境統合**
- [ ] VS Code/Cursorタスク設定
- [ ] Gitリポジトリの設定
- [ ] 基本的なEAファイル作成・コンパイル

**完成目標: Hello World EA の作成・実行**

### 🏗️ 中期（3-4週間）- 本格開発環境の構築

**目標: 本格的なGrid EA開発開始**

#### Week 2-3
**開発ツールチェーン完成**
- [ ] MQL4開発用のCode Snippets作成
- [ ] エラーハンドリング・ログシステム構築
- [ ] バックテスト環境の準備
- [ ] バージョン管理ワークフロー確立

**Grid EA基本実装**
- [ ] 基本的なグリッド取引ロジック実装
- [ ] リスク管理システムの実装
- [ ] テクニカル分析ライブラリの作成

#### Week 4
**テスト・デバッグ環境**
- [ ] Strategy Testerでのバックテスト実行
- [ ] ログ分析・デバッグツールの整備
- [ ] パフォーマンス測定システム構築

**完成目標: 基本的なGrid EAの動作確認**

### 🚁 長期（1-2ヶ月）- 本番稼働環境の準備

**目標: 実際の取引環境での稼働準備**

#### Month 1
**高度な機能実装**
- [ ] 外部API連携（Gemini API統合）
- [ ] 経済カレンダーAPI統合
- [ ] 動的リスク管理システム
- [ ] マルチタイムフレーム分析

**品質保証**
- [ ] 包括的なバックテスト実行
- [ ] ストレステスト（異常相場での動作確認）
- [ ] フォワードテスト環境での検証

#### Month 2
**本番環境準備**
- [ ] VPS環境への移行（24時間稼働）
- [ ] 監視・アラートシステム構築
- [ ] 自動デプロイメント環境構築
- [ ] 災害復旧計画の策定

**完成目標: 本番環境での安全な稼働開始**

---

## 💡 推奨構成案

### 🥇 最優先推奨: Parallels Desktop + Windows 11 Pro

**選択理由:**
1. **開発効率**: macOSとのシームレス統合
2. **コストパフォーマンス**: 年額$100の運用コスト
3. **即座開始**: 1-2時間でセットアップ完了
4. **安定性**: MT4での実績十分

**初期投資: $300（Parallels + Windows）**
**月額運用コスト: $8**

### 🥈 代替案: AWS EC2 + RDP

**選択理由:**
1. **24時間稼働**: 本番稼働に最適
2. **スケーラビリティ**: 性能向上が容易
3. **バックアップ**: 自動スナップショット
4. **アクセス性**: どこからでもアクセス可能

**初期投資: $0**
**月額運用コスト: $50**

### 🥉 予算重視: VirtualBox + Windows 11 Pro

**選択理由:**
1. **低コスト**: 初期投資$200のみ
2. **学習目的**: 基本機能は十分
3. **オープンソース**: ライセンス制約なし

**初期投資: $200**
**月額運用コスト: $0**

---

## ⚠️ 重要な考慮事項

### セキュリティ対策
- Windows Defender + 追加アンチウイルス
- ファイアウォール設定の最適化
- 定期的なWindows Update
- 取引データの暗号化バックアップ

### リスク管理
- 定期的な環境バックアップ（週次）
- スナップショット活用（開発マイルストーン毎）
- 緊急時の代替環境準備
- データ損失防止策の実装

### パフォーマンス最適化
- 不要なWindows サービス停止
- MT4専用の環境チューニング
- リソース監視・アラート設定
- 定期的なメンテナンス計画

---

**作成日**: 2025-08-04
**対象プロジェクト**: MT4 Grid EA開発
**推奨開始日**: 即座（環境選択後24時間以内）