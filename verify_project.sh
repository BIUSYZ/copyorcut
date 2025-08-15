#!/bin/bash

echo "正在验证CopyOrCut项目..."

# 检查项目文件是否存在
if [ ! -d "./CopyOrCut.xcodeproj" ]; then
  echo "错误: 找不到CopyOrCut.xcodeproj目录"
  exit 1
fi

# 检查项目文件结构
if [ ! -f "./CopyOrCut.xcodeproj/project.pbxproj" ]; then
  echo "错误: 找不到project.pbxproj文件"
  exit 1
fi

if [ ! -f "./CopyOrCut.xcodeproj/project.xcworkspace/contents.xcworkspacedata" ]; then
  echo "错误: 找不到contents.xcworkspacedata文件"
  exit 1
fi

# 检查源代码文件
for file in "CopyOrCutApp.swift" "ContentView.swift" "ClipboardManager.swift" "HotkeyManager.swift" "SettingsView.swift"; do
  if [ ! -f "./CopyOrCut/$file" ]; then
    echo "警告: 找不到 $file 文件"
  fi
done

# 检查Info.plist
if [ ! -f "./CopyOrCut/Info.plist" ]; then
  echo "警告: 找不到Info.plist文件"
fi

# 检查Assets.xcassets
if [ ! -d "./CopyOrCut/Assets.xcassets" ]; then
  echo "警告: 找不到Assets.xcassets目录"
fi

echo "验证完成。如果没有显示错误信息，项目结构应该是正确的。"
echo "现在可以尝试使用Xcode打开项目:"
echo "open CopyOrCut.xcodeproj"

echo "\n如果仍然无法打开，可以尝试以下命令重新创建项目缓存:"
echo "rm -rf CopyOrCut.xcodeproj/project.xcworkspace/xcuserdata/"
echo "rm -rf CopyOrCut.xcodeproj/xcuserdata/"