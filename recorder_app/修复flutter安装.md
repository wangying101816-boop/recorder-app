# 修复 Flutter 安装（解除 Homebrew 锁）

终端报错说：**已有一次未完成的 Flutter 下载把文件锁住了**。若只删 `.incomplete` 后重试仍报同样错误，多半是**后台还有旧的 brew 进程**或**锁在别的目录**。按下面步骤彻底清理后再装。

## 步骤（在终端依次执行）

```bash
# 1. 先结束所有正在跑的 brew 相关进程（解除占用）
pkill -9 -f "brew" 2>/dev/null
sleep 2

# 2. 删掉未完成的 Flutter 下载
rm -f "/Users/gris/Library/Caches/Homebrew/downloads/56c46f0a0183289839d716d3abfbe03dee442110fc30ffb9fa8d58b7b496ae11--flutter_macos_arm64_3.41.2-stable.zip.incomplete"

# 3. 删掉 Homebrew 的下载目录里的所有锁（锁可能不叫 .lock）
rm -f /Users/gris/Library/Caches/Homebrew/downloads/*.lock 2>/dev/null
find /Users/gris/Library/Caches/Homebrew -name "*.incomplete" -delete 2>/dev/null

# 4. 若用 Apple 芯片 Mac，再清一下 Homebrew 自己的锁目录
rm -rf /opt/homebrew/var/homebrew/locks/* 2>/dev/null

# 5. 重新安装
brew install --cask flutter
```

等待下载和安装完成（约 5–10 分钟），然后执行：

```bash
export PATH="$PATH:/opt/homebrew/bin"
flutter --version
```

能看到版本号就说明安装成功。

---

**若仍然报同样的 lock 错误**：直接清空 Flutter 的缓存再装：

```bash
pkill -9 -f "brew" 2>/dev/null
sleep 2
rm -f /Users/gris/Library/Caches/Homebrew/downloads/*flutter* 2>/dev/null
rm -rf /opt/homebrew/var/homebrew/locks 2>/dev/null
mkdir -p /opt/homebrew/var/homebrew/locks
brew install --cask flutter
```
