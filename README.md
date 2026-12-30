<div align="center">

<img src="icon.png" width="128" alt="Window Memory">

# Window Memory

**ウィンドウ配置を1クリックで復元する、Mac用メニューバーアプリ**

外部モニターを外したり再接続したりすると崩れるウィンドウ配置を、いつもの状態に戻します。

[![Download](https://img.shields.io/badge/⬇_ダウンロード-最新版-4F6BFF?style=for-the-badge)](https://github.com/lynox-llc/Window-Memory/releases)
&nbsp;
![Platform](https://img.shields.io/badge/macOS-13%2B-black?style=for-the-badge&logo=apple)
![Price](https://img.shields.io/badge/料金-無料-2CB84F?style=for-the-badge)

</div>

---

## ✨ 機能

- 🖥 **アプリ配置保存** — 起動中の全アプリのウィンドウ位置・サイズをまとめて記録
- ⚡️ **1クリック復元** — メニューから選ぶだけで一括復元（⌘1〜⌘9 のショートカット対応）
- 🔀 **ディスプレイごとのプロファイル** — モニター構成ごとに自動グループ化。同じ構成に戻ったときだけ、その配置が「配置を復元」に表示されます
- 🔄 **ディスプレイ変更で自動復元（任意）** — モニターの抜き差しを検知し、その構成で最後に保存した配置を自動で復元。メニューの「ディスプレイ変更時に自動復元」でオン／オフ
- 🔔 **アップデート確認** — 起動時に新しいバージョンを確認。メニューの「アップデートを確認…」から手動でも確認できます
- ⌨️ **グローバルショートカット（任意）** — どのアプリからでも、保存・復元・元に戻すをキー操作で実行（キーはメニューの「設定」で変更可能）
- ↩️ **元に戻す** — 復元の直前の位置へ戻せます
- ★ **既定の配置** — 自動復元とショートカットで使う配置をディスプレイ構成ごとに指定
- 🛟 **自動バックアップ（任意）** — 10分ごとに現在の配置を控え、保存し忘れても自動復元の元にできます
- 🚫 **除外アプリ** — 保存・復元の対象にしないアプリを指定
- 📤 **書き出し／読み込み** — 配置を JSON で書き出し、別の Mac や再インストール後に読み込めます
- 🧭 **復元結果のお知らせ** — 何個戻せたか、未起動のアプリや見つからないウィンドウがあったかを表示
- 🩺 **アクセシビリティ診断** — 許可の状態・実際のウィンドウ取得・配置場所などを一覧し、結果をコピーできます
- 👋 **初回ガイド** — 初回起動時に、許可の設定を状態を見ながら案内（メニューの「使い方ガイド…」からいつでも再表示）
- 🌏 **6言語対応** — 日本語 / English / 简体中文 / 한국어 / Italiano / Español（システムの言語に自動で合わせ、メニューから切り替えも可能）
- 🚀 **ログイン時に自動起動**
- 🔒 **プライバシー重視** — 配置データはお使いのMac内にのみ保存。外部への送信は一切ありません（アップデート確認では GitHub の公開バージョン情報を取得するだけです）
- 🪶 Dockに出ない軽量なメニューバー常駐アプリ

## 💻 動作環境

- macOS 13 以降
- Apple Silicon / Intel 両対応（ユニバーサルバイナリ）

## 📥 インストール

1. [**最新版の DMG をダウンロード**](https://github.com/lynox-llc/Window-Memory/releases)して開く
2. `Window Memory` を `Applications` フォルダへドラッグ

### 🔑 初回起動

`アプリケーション` フォルダの **Window Memory** をダブルクリックし、確認画面が出たら **【開く】** をクリックします。

v1.3.1 以降は、LYNOX LIMITED LIABILITY COMPANY の Developer ID で署名し、Apple の公証を受けています。

### アクセシビリティを許可（必須）

ウィンドウを操作するために許可が必要です。

**システム設定 →「プライバシーとセキュリティ」→「アクセシビリティ」→ Window Memory をオン**

> [!NOTE]
> **v1.3 以前から更新した場合は、署名が変わるため、許可の設定をやり直す必要があります。** リストから一度「−」で削除し、「＋」で `/Applications/Window Memory.app` を追加し直してください。

## 🚀 使い方

1. メニューバーの **⊞ アイコン** をクリック
2. **「現在の配置を保存…」** で今のウィンドウ配置に名前を付けて保存
3. 配置が崩れたら **「配置を復元」→ 保存した名前** を選ぶだけ

うまく動かないときは、メニューの **「アクセシビリティを診断…」** で状態を確認できます。

> 他のスペース（デスクトップ）にあるウィンドウや、最小化・フルスクリーンのウィンドウは macOS の制約により対象外です。

## 🛠 しくみ

macOS の Accessibility API（`AXUIElement`）で各アプリのウィンドウ位置・サイズを読み書きします。配置データの保存先は `~/Library/Application Support/WindowMemory/profiles.json`。ウィンドウの照合は「ウィンドウタイトル → ウィンドウ番号」の順で行います。

## ⚙️ ソースからビルド

```bash
bash build.sh                     # build/Window Memory.app を生成（universal binary）
bash release.sh                   # 署名・公証済みの配布用 DMG を build/ に作成（LYNOX の証明書が必要）
bash make-dmg.sh                  # 署名なしの DMG を ~/Downloads に作成（開発・テスト用）
bash fix-accessibility.sh         # 再インストールして古いアクセシビリティ許可をリセット
```

必要環境：macOS 13+ / Swift（Xcode Command Line Tools）

| ファイル | 役割 |
|---|---|
| `Sources/main.swift` | アプリ本体（メニューバーUI + ウィンドウ制御 + 永続化） |
| `Info.plist` | バンドル設定（`LSUIElement` = メニューバー常駐） |
| `build.sh` | ビルド & `.app` 化 |
| `make-dmg.sh` | 署名なしDMGの作成（開発・テスト用） |
| `fix-accessibility.sh` | 再インストール & アクセシビリティ許可のリセット |
| `make_icon.swift` | アプリアイコン生成 |
| `release.sh` | Developer ID 署名・公証（配布用） |

## ❓ よくある質問

<details>
<summary>「開発元を確認できないため開けません」と出ます</summary>

v1.3 以前の版は Apple の公証を受けていないため、この表示が出ます。[最新版](https://github.com/lynox-llc/Window-Memory/releases)をダウンロードしてください。
</details>

<details>
<summary>アクセシビリティを許可したのに保存できません</summary>

v1.3 以前から更新すると、署名が変わるため以前の許可が無効になります。メニューの **「アクセシビリティを診断…」** で「実際のウィンドウ取得」が0個の場合は、設定でWindow Memoryを一度削除して追加し直してください。

それでも直らない場合は、Window Memory を終了し、ターミナルで次の1行を実行して以前の許可をリセットします。

```bash
tccutil reset Accessibility com.windowmemory.app
```

そのあと Window Memory を起動し、アクセシビリティでもう一度オンにしてください。リセットされるのは Window Memory の許可だけで、保存済みの配置は消えません。
</details>

<details>
<summary>復元したのに一部のウィンドウが動きません</summary>

保存時に起動していたアプリが、復元時に起動していない場合はそのウィンドウは配置されません。対象アプリを起動してから復元してください。
</details>

## 📄 ライセンス / 開発

開発： **LYNOX LLC**
© 2026 LYNOX LLC. All rights reserved.
