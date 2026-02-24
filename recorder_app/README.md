# 录音机 App

Flutter 录音应用：录音、上传转写与摘要、分类、提醒，并产出 Android APK。

## 功能

- **录音**：开始/停止录音，保存为 m4a，可命名与选择分类
- **列表**：按分类筛选，展示时长与摘要预览
- **详情**：播放、转写与摘要、添加提醒
- **分类**：分类管理（新建/编辑/删除）
- **提醒**：为录音设置提醒时间，到期本地通知
- **转写与摘要**：上传到后端进行 ASR + 摘要（后端默认返回 mock，可配置真实 ASR/LLM）

## 环境要求

- Flutter SDK（建议 3.22+）
- Android SDK（minSdk 21，compileSdk 34）
- 可选：后端服务（见下方「后端」）

## 运行与构建

**生成可安装的 APK（需本机已安装 Flutter + Android SDK）：**

```bash
cd recorder_app
./build_apk.sh
```

或手动执行：

```bash
cd recorder_app
flutter pub get
flutter build apk --release
```

生成的 APK 路径：`build/app/outputs/flutter-apk/app-release.apk`。将此文件拷贝到手机即可安装。

**用 GitHub Actions 构建（本机不用装 Android SDK）：**

1. 把整个项目（含 `recorder_app` 和 `.github/workflows/build-apk.yml`）推到 GitHub 仓库，且仓库根目录下有 `recorder_app` 文件夹。
2. 推送后打开仓库的 **Actions** 页，选择 **Build APK** workflow，等运行完成。
3. 在当次运行的页面底部 **Artifacts** 里下载 `app-release-apk`，解压得到 `app-release.apk` 即可安装。

也可在 Actions 里点 **Run workflow** 手动触发一次构建。

**开发调试（连接设备或模拟器）：**

```bash
flutter run
```

## 后端配置

- 默认请求地址：`http://10.0.2.2:8000`（Android 模拟器本机）
- 真机调试时在代码中修改 `lib/services/api_service.dart` 的 `baseUrl` 为你的电脑局域网 IP，例如 `http://192.168.1.100:8000`。
- 后端项目在 `../recorder_backend`，默认使用 mock 转写与摘要；可配置真实 ASR 与 LLM（见 recorder_backend/README）。

## 权限

- Android：麦克风、存储（可选）、通知、精确闹钟（用于提醒）
