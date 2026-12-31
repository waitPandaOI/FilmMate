import 'package:feijian/src/features/service/service_controller.dart';
import 'package:feijian/src/features/service/service_page.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// 内容区实际大小（设计像素 484×356），按它排版才不会溢出。
Widget host(Widget child) => MaterialApp(
  home: Scaffold(body: Center(child: SizedBox(width: 484, height: 356, child: child))),
);

void main() {
  test('金额千分位：与服务端口径一致', () {
    expect(formatBeans(0), '0');
    expect(formatBeans(199), '199');
    expect(formatBeans(4820), '4,820');
    expect(formatBeans(30000), '30,000');
    expect(formatBeans(1234567), '1,234,567');
  });

  testWidgets('未登录：扫码提示、余额破折号、订单提示登录', (tester) async {
    final controller = ServiceController();
    await tester.pumpWidget(host(ServicePage(controller: controller, onOpenWeb: (_) {}, onSignIn: () {})));

    expect(find.text('未登录 · 点这里扫码'), findsOneWidget);
    expect(find.text('—'), findsOneWidget);
    expect(find.text('登录后显示'), findsOneWidget);
    expect(find.text('登录后查看订单'), findsOneWidget);
    // 服务与价格默认也显示，零登录状态就能看到能买什么。
    expect(find.text('AI 感谢视频'), findsOneWidget);
    expect(find.text('30,000'), findsOneWidget);
  });

  testWidgets('已登录：昵称、余额、三张服务卡、两种订单状态', (tester) async {
    final controller = ServiceController.demo();
    await tester.pumpWidget(host(ServicePage(controller: controller, onOpenWeb: (_) {}, onSignIn: () {})));

    expect(find.text('王姐的直播间'), findsOneWidget);
    expect(find.text('4,820'), findsOneWidget);
    expect(find.text('今日已用 199 豆'), findsOneWidget);
    // 「AI 感谢视频」「直播礼物定制」既是服务卡也是订单标题，所以各是两处。
    expect(find.text('AI 感谢视频'), findsNWidgets(2));
    expect(find.text('直播礼物定制'), findsNWidgets(2));
    expect(find.text('素材代剪'), findsOneWidget);
    expect(find.text('生成中 62%'), findsOneWidget);
    expect(find.text('已完成'), findsOneWidget);
    expect(find.text('登录后查看订单'), findsNothing);
  });

  testWidgets('点账号行：未登录时触发登录回调', (tester) async {
    var signed = 0;
    await tester.pumpWidget(host(ServicePage(controller: ServiceController(), onOpenWeb: (_) {}, onSignIn: () => signed++)));

    await tester.tap(find.text('未登录 · 点这里扫码'));
    expect(signed, 1);
  });

  testWidgets('顶部入口：未登录显示文字，登录后显示余额', (tester) async {
    final controller = ServiceController();
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: ServiceEntryChip(controller: controller, open: false, onTap: () {}),
          ),
        ),
      ),
    );
    expect(find.text('直播服务'), findsOneWidget);

    controller.signInForDemo();
    await tester.pump();
    expect(find.text('直播服务'), findsNothing);
    expect(find.text('4,820 豆'), findsOneWidget);
  });
}
