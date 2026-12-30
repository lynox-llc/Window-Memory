#!/bin/bash
# 配布用: Developer ID 署名 → 公証(notarize) → DMG 作成
# 事前に Apple Developer Program 登録が必要です。
#
# 使い方: bash release.sh
#   名義は LYNOX LLC（Team ID: PPLB5X7G4A）。DEV_ID / AC_PROFILE で上書きできる。
# 事前に一度だけ（Xtract と共通）:
#   xcrun notarytool store-credentials lynox-notary --apple-id "Apple ID" --team-id PPLB5X7G4A
set -euo pipefail
ROOT="$(cd "$(dirname "$0")" && pwd)"
APP="$ROOT/build/Window Memory.app"
VERSION="$(/usr/libexec/PlistBuddy -c "Print :CFBundleShortVersionString" "$ROOT/Info.plist")"
DMG="$ROOT/build/WindowMemory-$VERSION.dmg"

DEV_ID="${DEV_ID:-Developer ID Application: LYNOX LIMITED LIABILITY COMPANY (PPLB5X7G4A)}"
AC_PROFILE="${AC_PROFILE:-lynox-notary}"
security find-identity -v -p codesigning | grep -qF "$DEV_ID" \
  || { echo "証明書がキーチェーンにありません: $DEV_ID"; exit 1; }
xcrun notarytool history --keychain-profile "$AC_PROFILE" >/dev/null 2>&1 \
  || { echo "公証プロファイル $AC_PROFILE が使えません（未保存・期限切れ・通信エラー）"; exit 1; }

echo "› ビルド"
bash "$ROOT/build.sh"

echo "› Developer ID 署名（Hardened Runtime 付き）"
codesign --force --options runtime --timestamp \
    --sign "$DEV_ID" "$APP"

echo "› 署名検証"
codesign --verify --strict --verbose=2 "$APP"

echo "› 公証用に zip 化して申請"
ZIP="$ROOT/build/WindowMemory.zip"
ditto -c -k --keepParent "$APP" "$ZIP"
xcrun notarytool submit "$ZIP" --keychain-profile "$AC_PROFILE" --wait

echo "› 公証チケットをアプリに添付(staple)"
xcrun stapler staple "$APP"
xcrun stapler validate "$APP"

echo "› 配布用 DMG を作成"
rm -f "$DMG"
STAGE="$(mktemp -d)"
cp -R "$APP" "$STAGE/"
ln -s /Applications "$STAGE/Applications"
hdiutil create -volname "Window Memory" -srcfolder "$STAGE" \
    -ov -format UDZO "$DMG"
rm -rf "$STAGE"

echo "› DMG も署名して公証"
codesign --force --sign "$DEV_ID" --timestamp "$DMG"
xcrun notarytool submit "$DMG" --keychain-profile "$AC_PROFILE" --wait
xcrun stapler staple "$DMG"
xcrun stapler validate "$DMG"

echo "› Gatekeeper の評価"
spctl -a -vv "$APP"
spctl -a -vv -t open --context context:primary-signature "$DMG"

echo "✓ 配布可能: $DMG"
