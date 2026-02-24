# 只装命令行版 Android SDK（不打 Android Studio）

按下面步骤做即可用 `flutter build apk`，无需安装 Android Studio。

---

## 一、下载 Command Line Tools

1. 打开：https://developer.android.com/studio#command-tools  
2. 找到 **“Command line tools only”**，选 **Mac** 的 zip 下载。

---

## 二、建目录并解压

在终端执行：

```bash
mkdir -p ~/Android/Sdk
cd ~/Android/Sdk
unzip ~/Downloads/commandlinetools-mac-*.zip
```

解压后通常会得到一个带版本号的文件夹（如 `cmdline-tools-12100689_latest`）。需要变成 `cmdline-tools/latest/` 这种结构：

```bash
# 若当前目录下是 cmdline-tools-xxxxx 这种文件夹
mkdir -p cmdline-tools
mv cmdline-tools-* cmdline-tools/latest
```

若解压后**直接**是 `cmdline-tools` 且里面已有 `latest` 文件夹，只需保证在 `~/Android/Sdk` 下即可：

```bash
mv cmdline-tools ~/Android/Sdk/   # 若解压在了别处
```

**检查**：下面命令能列出 `sdkmanager` 就对了。

```bash
ls ~/Android/Sdk/cmdline-tools/latest/bin/sdkmanager
```

---

## 三、设置环境变量

```bash
export ANDROID_HOME=$HOME/Android/Sdk
export PATH=$PATH:$ANDROID_HOME/cmdline-tools/latest/bin:$ANDROID_HOME/platform-tools
```

长期生效：把上面两行追加到 `~/.zshrc`，再执行 `source ~/.zshrc`。

---

## 四、安装必要组件

```bash
sdkmanager --sdk_root=$ANDROID_HOME "platform-tools" "platforms;android-34" "build-tools;34.0.0"
```

提示时输入 `y` 接受协议。

---

## 五、接受 Android 协议（Flutter 用）

```bash
flutter doctor --android-licenses
```

一路输入 `y`。

---

## 六、打 APK

```bash
flutter doctor
cd /Users/gris/text/recorder_app
flutter build apk --release
```

APK 路径：`recorder_app/build/app/outputs/flutter-apk/app-release.apk`。
