#!/bin/bash

# 快速安装到iPhone脚本
# 使用方法: ./install_to_iphone.sh

echo "📱 准备安装 CineCalc VR 到您的iPhone..."

# 设置Xcode路径
XCODE_PATH="/Users/miragevps_claw/Downloads/Xcode.app"
PROJECT_PATH="/Users/miragevps_claw/Downloads/VRStereoCalc/VRStereoCalc.xcodeproj"

# 检查Xcode是否存在
if [ ! -d "$XCODE_PATH" ]; then
    echo "❌ 错误: 找不到Xcode"
    exit 1
fi

# 检查是否连接了设备
DEVICE_COUNT=$("$XCODE_PATH/Contents/Developer/usr/bin/xcodebuild" -list -project "$PROJECT_PATH" 2>/dev/null | grep -c "Available destinations")

if [ $DEVICE_COUNT -eq 0 ]; then
    echo "⚠️  请确保您的iPhone已连接到Mac"
fi

# 打开项目
echo "🚀 打开Xcode项目..."
open -a "$XCODE_PATH" "$PROJECT_PATH"

echo ""
echo "✅ 项目已在Xcode中打开"
echo ""
echo "接下来在Xcode中："
echo "1. 选择您的iPhone设备"
echo "2. 点击运行按钮（▶️）或按 Cmd+R"
echo "3. 等待应用安装到手机"
echo ""
echo "💡 提示: 如果7天后过期，再次运行此脚本即可重新安装"
