# カデンノート（Phase 1）

家電・日用品の交換管理＆買い替えサイクル提案アプリ。仕様書は `docs/kaden_reminder_mvp_spec.md` を参照。

## 現在の実装状況（Phase 1：画面骨組み・データ基盤）

- SwiftData モデル：`ApplianceCategory` / `Appliance` / `ConsumableTask` / `ReplacementSuggestion`
- カテゴリプリセット9品目（`Data/CategoryPresetData.swift`）を初回起動時に自動投入
- オンボーディング（価値説明3画面→最初のアイテム登録への導線）
- アイテム登録画面（カテゴリ選択→プリセット自動入力→名前・購入日・写真設定）
- ホーム画面（登録済みアイテムを「対応が近い順」で一覧表示）

Phase 2以降（通知・履行記録・買い替え提案ロジック・課金）は未実装。

## セットアップ（macOS + Xcode が必要）

このプロジェクトは [XcodeGen](https://github.com/yonaskolb/XcodeGen) で `.xcodeproj` を生成する構成です。`.xcodeproj` 自体はリポジトリに含めていません。

```bash
brew install xcodegen
cd KadenNote
xcodegen generate
open KadenNote.xcodeproj
```

Xcodeで `KadenNote` スキームを選び、iOS 17以上のシミュレータで実行してください。

## フォルダ構成

```
KadenNote/
  project.yml              # XcodeGen設定
  KadenNote/
    KadenNoteApp.swift      # エントリーポイント・ModelContainer設定
    Models/                 # SwiftDataモデル
    Data/                   # カテゴリプリセット・派生ロジック
    Theme/                  # 共通配色・スタイル（Figmaデザイン案準拠）
    Views/
      Onboarding/
      Registration/
      Home/
    Assets.xcassets/
```
