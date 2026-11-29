# VoiceInput

macOS menu bar audio input device switcher with a companion CLI (`voiceinput-cli`) and Raycast extension.

## Install

Install `VoiceInput.app` (including `voiceinput-cli`) into `~/Applications`:

```bash
curl -fsSL https://raw.githubusercontent.com/kingxuchen/voice-input/main/scripts/install.sh | bash
```

The install script downloads the latest GitHub Release archive, verifies its SHA-256 checksum, clears quarantine attributes (`xattr -cr`), and launches `VoiceInput.app`.

### Verify CLI

```bash
~/Applications/VoiceInput.app/Contents/MacOS/voiceinput-cli version
~/Applications/VoiceInput.app/Contents/MacOS/voiceinput-cli list
```

## Raycast Extension

See [`raycast/README.md`](raycast/README.md) for the **VoiceInput Audio Switcher** extension.
