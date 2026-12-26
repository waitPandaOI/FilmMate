# 参与

## 报问题

说清三件事：拖进去的是什么文件（格式、时长）、你期望拿到什么、实际得到了什么。截图或日志更好。

## 改代码

1. 一个改动只做一件事，提交信息写清「为什么」而不只是「改了什么」。
2. 提交前跑一遍：

```bash
cd app && flutter analyze && flutter test
```

3. 涉及 ffmpeg 命令拼装的改动在 `packages/core`，建议同步补测试（`packages/core/test`）。
4. 涉及界面的改动，遵守现有的视觉规范（颜色、圆角、字号都在 `app/lib/src/theme.dart`）。

## 许可证

提交代码即表示同意以 GPL-3.0 授权。
