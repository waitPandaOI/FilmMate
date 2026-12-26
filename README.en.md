# FilmMate（最忙场务）

**Everything except the cut itself.**

Remove pauses, sync multicam, generate subtitles, add watermarks, tidy up footage — drop your files in and go. Everything runs locally on your machine; nothing is uploaded.

> FilmMate is a rebranded fork of [feijian](https://github.com/s840207702/feijian) (GPL-3.0). Branding, icons and copy are replaced; upstream account links and the in-app auto-updater have been removed. See [NOTICE.md](NOTICE.md) for details.

## Features

- **Editing prep** — split by shot/duration, batch montage, silence & retake removal, multicam sync by audio
- **Packaging** — subtitles (SRT/TXT), watermarks, phone-frame mockups, 10 automated 3D camera moves
- **File work** — smart renaming/tidying, format conversion, vocal separation & denoise, pre-publish review

## Platforms

macOS 12+ (Apple silicon and Intel) and Windows 11 x64. Builds are unsigned: on first launch, allow the app in System Settings → Privacy & Security (macOS) or SmartScreen → More info → Run anyway (Windows).

## Build

Requires Flutter 3.50+ plus a static ffmpeg/ffprobe build.

```bash
flutter pub get
tools/prepare_ffmpeg_macos.sh <arm64-ffmpeg-dir> <x86_64-ffmpeg-dir>
cd app && flutter build macos --release
cd .. && LC_ALL=C tools/package_macos.sh
```

Windows: `tools\prepare_ffmpeg_windows.ps1 -Source <bin-dir>` then `tools\package_windows.ps1 -Build`, or run the `Windows 构建` workflow on GitHub Actions.

## License

GPL-3.0. Redistributions must publish their source under the same license. The FilmMate name and icon are not covered by the license.
