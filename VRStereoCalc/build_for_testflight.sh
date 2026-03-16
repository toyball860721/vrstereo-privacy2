#!/bin/bash

# TestFlight构建脚本
# 使用方法: ./build_for_testflight.sh

echo "🚀 开始构建 CineCalc VR for TestFlight..."

# 项目路径
PROJECT_PATH="/Users/miragevps_claw/Downloads/VRStereoCalc/VRStereoCalc.xcodeproj"
SCHEME="VRStereoCalc"
ARCHIVE_PATH="$HOME/Desktop/VRStereoCalc.xcarchive"

# 检查Xcode是否安装
if ! command -v xcodebuild &> /dev/null; then
    echo "❌ 错误: Xcode未正确安装"
    echo "请先在App Store中完成Xcode的安装"
    exit 1
fi

# 清理之前的构建
echo "🧹 清理之前的构建..."
xcodebuild clean -project "$PROJECT_PATH" -scheme "$SCHEME"

# 创建Archive
echo "📦 创建Archive..."
xcodebuild archive \
    -project "$PROJECT_PATH" \
    -scheme "$SCHEME" \
    -archivePath "$ARCHIVE_PATH" \
    -destination "generic/platform=iOS"

if [ $? -eq 0 ]; then
    echo "✅ Archive创建成功！"
    echo "📍 Archive位置: $ARCHIVE_PATH"
    echo ""
    echo "下一步："
    echo "1. 打开Xcode"
    echo "2. Window → Organizer"
    echo "3. 选择刚创建的Archive"
    echo "4. 点击 'Distribute App'"
    echo "5. 选择 'App Store Connect' → 'Upload'"
else
    echo "❌ Archive创建失败"
    echo "请检查Xcode中的错误信息"
    exit 1
fi
