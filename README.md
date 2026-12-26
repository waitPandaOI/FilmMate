# 最忙场务（FilmMate）

**剪辑以外的活，都交给场务。**

去停顿、对机位、配字幕、加水印、理素材，把文件拖进来就开始。全部在这台电脑上处理，素材不上传。

> 本项目是基于开源项目 [非丨剪](https://github.com/s840207702/feijian)（GPL-3.0）的改版：品牌、图标、界面文案已全部替换，去掉了原版的账号导流与应用内自动更新。改版细节与授权信息见 [NOTICE.md](NOTICE.md)。

## 能做什么

### 剪辑：剪之前，粗活先干完

| 功能 | 拖进去 | 拿到 |
| --- | --- | --- |
| **分割** | 长视频 | 按镜头或按时长切成的一段段 |
| **混剪** | 素材文件夹 | 一次拼出的一批成片 |
| **过滤** | 口播 | 没有停顿的一条，三档可选；说错重说的也能一起剪掉；哪句录错了能补录，自动接回原片 |
| **机位** | 同一场的几台视频和录音 | 按现场声音对齐，每台一条 |

### 包装：画面从里到外包装好

| 功能 | 拖进去 | 拿到 |
| --- | --- | --- |
| **字幕** | 视频、音频 | SRT 和 TXT，能照着口播稿改错字 |
| **水印** | 视频 | 铺满、固定或随机位置的文字、logo |
| **加壳** | 截图、录屏 | 装进手机外框，背景透明，能直接叠到片子上 |
| **运镜** | 截图、录屏 | 自动找重点的 3D 运镜，十种镜头 |

### 文件：素材进来理好，成片出去查好

| 功能 | 拖进去 | 拿到 |
| --- | --- | --- |
| **整理** | 下载、桌面、任意文件夹 | 按类型和内容起好名字，重复的挑出来，能撤销 |
| **转换** | 视频、音频、图片、PDF | 换格式、压小、改尺寸 |
| **觅音** | 视频、音频 | 人声伴奏分离、降噪、统一音量、提取音频 |
| **审片** | 要发的视频 | 查声音、黑屏、拍摄地点、敏感说法，能修的一键修 |

## 下载与安装

安装包由发布者提供（macOS 与 Windows 各一份）：

| 你的电脑 | 用哪个安装包 | 系统要求 |
| --- | --- | --- |
| Mac，M 系列芯片 | 文件名带 `macos-M芯片` | macOS 12 或更新 |
| Mac，Intel 芯片 | 文件名带 `macos-Intel` | macOS 12 或更新 |
| Windows | 文件名带 `windows-x64` | Windows 11，64 位 |

macOS：解压后把 `FilmMate.app` 拖进「应用程序」。
Windows：解压整个文件夹，双击 `FilmMate.exe`，整个文件夹放在哪里都行，不用安装。

### 第一次打开被系统拦住

安装包没有购买苹果和微软的付费签名，第一次打开会拦一下，之后就不拦了。

- **macOS**：到「系统设置 → 隐私与安全性」，往下翻，点「仍要打开」。
- **Windows**：弹出「Windows 已保护你的电脑」时，点「更多信息 → 仍要运行」。

## 自己构建

需要 [Flutter](https://flutter.dev/) 3.50 或更新；macOS 上要 Xcode，Windows 上要 Visual Studio 的 C++ 桌面开发组件。

```bash
git clone https://github.com/waitPandaOI/FilmMate.git
cd FilmMate
flutter pub get
```

再准备一份不依赖其他库的静态 ffmpeg / ffprobe（要求见 [third_party/ffmpeg](third_party/ffmpeg/README.md)），然后：

**macOS**

```bash
tools/prepare_ffmpeg_macos.sh <Apple 芯片的 ffmpeg 目录> <Intel 的 ffmpeg 目录>
cd app && flutter build macos --release
cd .. && LC_ALL=C tools/package_macos.sh
```

> `LC_ALL=C` 不能省：打包脚本里 `$ZIP（…）` 的中文全角括号在某些 UTF-8 locale 的 bash 下会被吃进变量名，报 `unbound variable`。

**Windows（PowerShell）**

```powershell
tools\prepare_ffmpeg_windows.ps1 -Source <含 ffmpeg.exe 的 bin 目录>
tools\package_windows.ps1 -Build
```

**Windows 用 GitHub Actions 出包**：推送到 GitHub 后，在仓库 Actions 里手动运行 `Windows 构建` 工作流，产物在运行记录的 Artifacts 里（见 [.github/workflows/windows.yml](.github/workflows/windows.yml)）。

## 代码怎么分

```
app/               界面，每个功能一个文件夹（lib/src/features/）
packages/core/     规则：参数怎么变成 FFmpeg 命令、文件怎么起名，纯 Dart
packages/engine/   执行：调用 ffmpeg、读进度、任务队列
packages/online/   联网：分享链接解析、调用 AI 模型
native/            运镜小程序，Mac（Swift + SceneKit）和 Windows（C++ + Direct3D 11）各一份
tools/             准备 ffmpeg、打包、发版
```

## 更新策略

改版不做应用内自动更新：版本源默认留空，启动时不联网检查版本，新版由发布者重新打包分发。以后若需要应用内更新，可在构建时用 `--dart-define=CHANGWU_UPDATE_URL=<你的 version.json 地址>` 注入自己的版本源。

## 许可证与致谢

代码按 [GPL-3.0](LICENSE) 开源：可以自由使用、修改、再发布；改过再发布的，也要按 GPL-3.0 公开源码。

- 上游：[非丨剪](https://github.com/s840207702/feijian)，作者 s840207702
- 站在这些开源项目上：[FFmpeg](https://ffmpeg.org/)、[Flutter](https://flutter.dev/)、[sherpa-onnx](https://github.com/k2-fsa/sherpa-onnx)、[PDFium](https://pdfium.googlesource.com/pdfium/)，完整名单和各自的许可证见 [第三方软件说明](third_party/第三方软件说明.md)

「最忙场务」「FilmMate」的名称与图标不在 GPL 授权范围内，改版再发布请换成你自己的。
