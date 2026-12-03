#!/usr/bin/env bash
set -euo pipefail

if ! command -v brew >/dev/null 2>&1; then
  echo "此脚本需要 Homebrew（macOS）。Windows 用户请使用 GitHub Actions 工作流。"
  exit 1
fi

brew list xcodegen >/dev/null 2>&1 || brew install xcodegen

xcodegen generate --spec project.yml

xcodebuild clean archive \
  -project IPTVPlayer.xcodeproj \
  -scheme IPTVPlayer \
  -configuration Release \
  -sdk iphoneos \
  -destination generic/platform=iOS \
  -archivePath "$PWD/build/IPTVPlayer.xcarchive" \
  CODE_SIGNING_ALLOWED=NO \
  CODE_SIGNING_REQUIRED=NO \
  DEVELOPMENT_TEAM= \
  PROVISIONING_PROFILE_SPECIFIER=

mkdir -p build/Payload
cp -R build/IPTVPlayer.xcarchive/Products/Applications/IPTVPlayer.app build/Payload/

cd build
zip -qry IPTVPlayer.ipa Payload
echo "已生成未签名 IPA: $PWD/IPTVPlayer.ipa"
