# 安装 Flutter 并构建录音机 APK

## 一、安装 Flutter（仅需做一次）

在终端执行（已装 Homebrew 的 Mac）：

```bash
brew install --cask flutter
```

等待下载和安装完成（约 5–10 分钟，视网络而定）。

## 二、配置环境（安装完成后）

```bash
# 将 Flutter 加入当前终端的 PATH（Homebrew 安装时通常在 /opt/homebrew/bin）
export PATH="$PATH:/opt/homebrew/bin"

# 检查安装
flutter doctor
```

若提示缺少 Android 工具链，可安装 Android Studio 或仅安装命令行工具：

```bash
# 可选：只装 Android 命令行工具（用于打包 APK）
brew install --cask android-commandlinetools
```

然后执行 `flutter doctor --android-licenses` 按提示接受协议。

## 三、构建 APK

在项目目录执行：

```bash
cd /Users/gris/text/recorder_app
flutter pub get
flutter build apk --release
```

或在项目目录执行脚本：

```bash
cd /Users/gris/text/recorder_app
chmod +x build_apk.sh
./build_apk.sh
```

## 四、获取 APK 文件

构建成功后，APK 路径为：

```
/Users/gris/text/recorder_app/build/app/outputs/flutter-apk/app-release.apk
```

将此文件传到手机安装即可。

---

**若 Homebrew 安装 Flutter 很慢**，可改为手动安装：

1. 打开 https://docs.flutter.dev/get-started/install/macos  
2. 下载「macOS (ARM64)」的 Flutter 压缩包  
3. 解压到例如 `~/development/flutter`  
4. 在 `~/.zshrc` 添加：`export PATH="$PATH:$HOME/development/flutter/bin"`  
5. 执行 `source ~/.zshrc`，然后运行 `flutter doctor` 和上面的构建命令  
