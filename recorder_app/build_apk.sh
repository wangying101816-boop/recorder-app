#!/bin/bash
# 在本机执行此脚本生成可安装的 APK（需已安装 Flutter 并配置好 Android SDK）
set -e
cd "$(dirname "$0")"
echo "正在获取依赖..."
flutter pub get
echo "正在构建 Release APK..."
flutter build apk --release
APK_PATH="build/app/outputs/flutter-apk/app-release.apk"
if [ -f "$APK_PATH" ]; then
  echo ""
  echo "构建完成。APK 文件位置："
  echo "  $(pwd)/$APK_PATH"
  echo "可将此文件拷贝到手机安装。"
else
  echo "未找到 APK，请检查构建是否报错。"
  exit 1
fi
