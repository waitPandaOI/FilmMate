import 'package:flutter/services.dart' show KeyDownEvent, LogicalKeyboardKey;
import 'package:material_ui/material_ui.dart';

import '../services/app_updater.dart';
import '../theme.dart';
import '../widgets/window_drag_area.dart';
import 'update_ui.dart';
import 'welcome_waves.dart';

/// 欢迎页，布局照搬 4.0 的 WelcomeScreen。5.36.1：白卡片四周的灰边从 25 收到 12、加一点阴影
///（试过白底铺满，没了层次，显得平），分隔线、链接换成和 App 其他地方一样的样子。
class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key, required this.onStart});

  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: WindowDragArea(
        child: _frame(
          Stack(
            children: [
              // 底部翻涌的浪，垫在内容下面。
              const Positioned(left: 0, right: 0, bottom: 0, height: 240, child: IgnorePointer(child: WelcomeWaves())),
              Center(
                // 各元素的高度和间距与 4.0 相同，整组上下居中。
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                      height: 58,
                      child: Center(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: Image.asset(
                            'assets/brand/app_icon.png',
                            width: 58,
                            height: 58,
                            filterQuality: FilterQuality.high,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    const SizedBox(
                      height: 51,
                      child: Center(
                        child: Text(
                          '最忙场务',
                          style: TextStyle(
                            fontSize: 36,
                            fontWeight: FontWeight.bold,
                            color: FjColors.purple,
                            height: 1.2,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    const SizedBox(
                      height: 23,
                      child: Center(
                        child: Text('剪辑以外的活，都交给场务', style: TextStyle(fontSize: 16, color: FjColors.textMuted)),
                      ),
                    ),
                    const SizedBox(height: 35),
                    Container(width: 300, height: 1, color: const Color(0xFFE5E6EB)),
                    const SizedBox(height: 38),
                    const SizedBox(
                      height: 25,
                      child: Center(
                        child: Text('🎬 出品：直播AI站', style: TextStyle(fontSize: 15, color: FjColors.text)),
                      ),
                    ),
                    const SizedBox(height: 58),
                    _StartButton(onPressed: onStart),
                  ],
                ),
              ),
              // 右上角平时是空的（版本号在窗口标题上）；有新版时出现“新版本 x.y.z”，点开看更新内容。
              if (AppUpdater.instance case final updater?)
                Positioned(top: 14, right: 14, child: UpdateBadge(updater: updater)),
            ],
          ),
        ),
      ),
    );
  }
}

/// 灰底上一张白卡片：四周留 12（和主页面按钮离窗口边差不多），一点很淡的阴影，内容像放在一个东西上。
Widget _frame(Widget child) => Padding(
  padding: const EdgeInsets.all(12),
  child: DecoratedBox(
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      boxShadow: const [BoxShadow(color: Color(0x12000000), blurRadius: 24, offset: Offset(0, 6))],
    ),
    // 裁成卡片的圆角，底部的浪不会画出界。
    child: ClipRRect(borderRadius: BorderRadius.circular(18), child: child),
  ),
);

class _StartButton extends StatefulWidget {
  const _StartButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  State<_StartButton> createState() => _StartButtonState();
}

class _StartButtonState extends State<_StartButton> {
  bool _hover = false;
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final color = _pressed ? FjColors.purpleHover : (_hover ? FjColors.purpleBright : FjColors.purple);
    return Focus(
      autofocus: true,
      onKeyEvent: (node, event) {
        // 与 4.0 一样，回车或空格直接进入。
        if (event is KeyDownEvent &&
            (event.logicalKey == LogicalKeyboardKey.enter ||
                event.logicalKey == LogicalKeyboardKey.numpadEnter ||
                event.logicalKey == LogicalKeyboardKey.space)) {
          widget.onPressed();
          return KeyEventResult.handled;
        }
        return KeyEventResult.ignored;
      },
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => setState(() => _hover = true),
        onExit: (_) => setState(() => _hover = false),
        child: GestureDetector(
          // 4.0：按钮自己接收鼠标，按住按钮拖动不会移动窗口。
          onPanStart: isDesktop ? (_) {} : null,
          onTapDown: (_) => setState(() => _pressed = true),
          onTapCancel: () => setState(() => _pressed = false),
          onTapUp: (_) => setState(() => _pressed = false),
          onTap: widget.onPressed,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 120),
            height: 48,
            width: 174,
            alignment: Alignment.center,
            decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(24)),
            child: const Text(
              '开始使用',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
            ),
          ),
        ),
      ),
    );
  }
}
