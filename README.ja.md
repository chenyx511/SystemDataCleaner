# システムデータクリーナー

macOS の「システム設定 → 一般 → ストレージ」で **システムデータ** として計上されやすい領域を整理するネイティブ SwiftUI アプリです。

[English](README.md) · [简体中文](README.zh-Hans.md) · [Deutsch](README.de.md) · [Français](README.fr.md) · [한국어](README.ko.md) · [Español](README.es.md)

## 更新履歴

詳細は [CHANGELOG.ja.md](CHANGELOG.ja.md)。今回：シミュレータ dyld キャッシュ、Cursor/VS Code の肥大化DB検出、より安全な残骸判定、解放容量の正確な表示。

## 機能

- キャッシュ、パッケージマネージャ、AIモデル、開発者ファイル、コンテナ/VM、Application Support、サンドボックス、スナップショット、ゴミ箱などをスキャン
- リスク表示：安全 / 注意 / 表示のみ
- アプリのアンインストール（ゴミ箱へ移動）と残骸クリーンアップ
- アンインストール後の残骸検出
- 対応言語：中国語（簡体）、英語、日本語、ドイツ語、フランス語、韓国語、スペイン語
- **デフォルトはシステム言語**。アプリ内で切り替え可能

## 必要環境

- macOS 14 以降
- Xcode / Swift 5.9+

## ビルドと実行

```bash
./scripts/build_app.sh
open dist/系统数据清除器.app
```

## フルディスクアクセス

スキャンが不足している場合は「システム設定 → プライバシーとセキュリティ → フルディスクアクセス」に本アプリを追加してください。

## 注意

- まず「安全」項目から
- 「注意」項目はチャット、モデル、VM、アプリデータを消す可能性があります
- macOS 本体は削除しません
- システム設定の数値と完全一致しないのが普通です

## ライセンス

**Personal-Free Commercial-Restricted (PFCR-1.0)** — [LICENSE](LICENSE)

- 個人の非商用利用：**無料**
- 商用利用 / 商用二次開発：**事前の許諾が必要** — [COMMERCIAL.md](COMMERCIAL.md)
