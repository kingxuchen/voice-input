# VoiceInput Audio Switcher

List macOS audio input devices and switch the system default from Raycast.

Requires the **VoiceInput** companion app (`voiceinput-cli` helper). Install it first:

```bash
curl -fsSL https://raw.githubusercontent.com/kingxuchen/voice-input/main/scripts/install.sh | bash
```

The extension reads the device list on every launch and on `⌘R` — never from a cache.

---

## 中文说明

在 Raycast 中实时查看 macOS 音频输入设备并一键切换系统默认输入。

使用前需先安装 **VoiceInput** 伴侣应用（含 `voiceinput-cli`）：

```bash
curl -fsSL https://raw.githubusercontent.com/kingxuchen/voice-input/main/scripts/install.sh | bash
```

扩展每次打开与按下 `⌘R` 都会实时读取当前设备列表，不使用缓存。
