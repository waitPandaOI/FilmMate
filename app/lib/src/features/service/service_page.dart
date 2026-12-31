import 'package:material_ui/material_ui.dart';

import '../../theme.dart';
import '../../widgets/fj_dialog.dart' show FjInk;
import 'service_controller.dart';
import 'service_models.dart';

/// 顶部进度条右侧的入口：未登录显示「直播服务」，登录后显示绿点 + 余额。
///
/// 放这里而不是占一个功能格：12 格已满，三排的语义是「剪辑 / 包装 / 文件」，
/// 服务属于账号与订单层；进度条平时是 0%，右侧本来就空着。
class ServiceEntryChip extends StatelessWidget {
  const ServiceEntryChip({super.key, required this.controller, required this.open, required this.onTap});

  final ServiceController controller;

  /// 服务页正在显示时给一点选中色。
  final bool open;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final account = controller.account;
        return MouseRegion(
          cursor: SystemMouseCursors.click,
          child: GestureDetector(
            onTap: onTap,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 120),
              height: 25,
              padding: const EdgeInsets.symmetric(horizontal: 11),
              decoration: BoxDecoration(
                color: open ? const Color(0x146200EE) : Colors.white,
                borderRadius: BorderRadius.circular(13),
                border: Border.all(color: open ? const Color(0x556200EE) : FjColors.posterBorder),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 7,
                    height: 7,
                    decoration: BoxDecoration(
                      color: account != null ? FjInk.success : const Color(0xFFC9C4DD),
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 6),
                  if (account == null)
                    const Text('直播服务', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: FjColors.purple))
                  else
                    Text(
                      '${formatBeans(account.balance)} 豆',
                      style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: FjColors.posterHint),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

/// 直播服务页：账号、余额、三个服务、最近订单。
///
/// 只做三件事：看（余额与订单）、提交（打开网页下单）、回家（网页版 / 客服）。
/// 所有价格与余额由服务端下发，这里只显示不算。
class ServicePage extends StatelessWidget {
  const ServicePage({super.key, required this.controller, required this.onOpenWeb, required this.onSignIn});

  final ServiceController controller;

  /// 打开站点上的某个页面；[uri] 为 null 表示还没配服务端地址。
  final ValueChanged<Uri?> onOpenWeb;

  /// 未登录时点账号行。
  final VoidCallback onSignIn;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final account = controller.account;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _AccountRow(account: account, onTap: onSignIn, onWeb: () => onOpenWeb(ServiceConfig.uri('/service'))),
            const SizedBox(height: 8),
            _BalanceCard(
              account: account,
              onRecharge: () => onOpenWeb(ServiceConfig.uri('/service')),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                for (final (i, item) in controller.services.indexed) ...[
                  if (i > 0) const SizedBox(width: 8),
                  Expanded(
                    child: _ServiceCard(item: item, onTap: () => onOpenWeb(ServiceConfig.uri(item.path))),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 8),
            Expanded(
              child: _OrdersCard(
                orders: controller.orders,
                loggedIn: account != null,
                onAll: () => onOpenWeb(ServiceConfig.uri('/orders')),
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              '生成、充值、支付都在服务端完成 · 客户端只负责提交与查看',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 11, color: FjColors.textFaint, height: 1.3),
            ),
          ],
        );
      },
    );
  }
}

/// 账号行：未登录是「点这里扫码」，登录后显示昵称与脱敏手机号。
class _AccountRow extends StatelessWidget {
  const _AccountRow({required this.account, required this.onTap, required this.onWeb});

  final ServiceAccount? account;
  final VoidCallback onTap;
  final VoidCallback onWeb;

  @override
  Widget build(BuildContext context) {
    final signed = account != null;
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          height: 40,
          padding: const EdgeInsets.symmetric(horizontal: 10),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: FjInk.line),
          ),
          child: Row(
            children: [
              Container(
                width: 26,
                height: 26,
                alignment: Alignment.center,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(colors: [Color(0xFF7722EE), Color(0xFF4A00B4)]),
                ),
                child: Text(
                  signed && account!.nickname.isNotEmpty ? account!.nickname.substring(0, 1) : '场',
                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Colors.white),
                ),
              ),
              const SizedBox(width: 9),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      signed ? account!.nickname : '未登录 · 点这里扫码',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w600, color: FjInk.title, height: 1.25),
                    ),
                    Text(
                      signed
                          ? '${account!.phone == null ? '' : '已绑定手机 ${account!.phone} · '}网页版同账号'
                          : '用手机扫一下，余额、订单都跟网页版同一个账号',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 11.5, color: FjInk.caption, height: 1.3),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              _GhostButton(label: '网页版 ↗', onTap: onWeb),
            ],
          ),
        ),
      ),
    );
  }
}

class _GhostButton extends StatelessWidget {
  const _GhostButton({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          height: 26,
          padding: const EdgeInsets.symmetric(horizontal: 10),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(7),
            border: Border.all(color: FjInk.line),
          ),
          child: Text(
            label,
            style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: FjColors.purple),
          ),
        ),
      ),
    );
  }
}

/// 余额卡：未登录时显示「—」。
class _BalanceCard extends StatelessWidget {
  const _BalanceCard({required this.account, required this.onRecharge});

  final ServiceAccount? account;
  final VoidCallback onRecharge;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 78,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(11),
        border: Border.all(color: const Color(0xFFE4DBFA)),
        gradient: const LinearGradient(colors: [Color(0xFFF7F4FF), Color(0xFFEFE9FF)]),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('可用余额', style: TextStyle(fontSize: 12, color: FjColors.posterHint, letterSpacing: 0.4)),
                const SizedBox(height: 2),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Text(
                      account == null ? '—' : formatBeans(account!.balance),
                      style: const TextStyle(fontSize: 27, fontWeight: FontWeight.w800, color: Color(0xFF4A00B4), height: 1.1),
                    ),
                    const Text(' 豆', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Color(0xFF7A6BA8))),
                  ],
                ),
              ],
            ),
          ),
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                account == null ? '登录后显示' : '今日已用 ${formatBeans(account!.todayUsed)} 豆',
                style: const TextStyle(fontSize: 11.5, color: Color(0xFF8B7FB5)),
              ),
              const SizedBox(height: 6),
              if (account != null) _SolidButton(label: '充值', onTap: onRecharge),
            ],
          ),
        ],
      ),
    );
  }
}

class _SolidButton extends StatelessWidget {
  const _SolidButton({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          height: 28,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          alignment: Alignment.center,
          decoration: BoxDecoration(color: FjColors.purple, borderRadius: BorderRadius.circular(8)),
          child: Text(label, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Colors.white)),
        ),
      ),
    );
  }
}

/// 一个服务卡：名称、说明、价格。
class _ServiceCard extends StatelessWidget {
  const _ServiceCard({required this.item, required this.onTap});

  final ServiceItem item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          height: 96,
          padding: const EdgeInsets.fromLTRB(10, 9, 10, 9),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: FjInk.line),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(item.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: FjInk.title, height: 1.2)),
                  const SizedBox(height: 3),
                  Text(item.note, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 11, color: FjInk.caption, height: 1.3)),
                ],
              ),
              Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Text(formatBeans(item.price), style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: FjColors.purple)),
                  Text(' ${item.priceUnit}', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: FjColors.posterHint)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// 最近订单：未登录时只提示登录。
class _OrdersCard extends StatelessWidget {
  const _OrdersCard({required this.orders, required this.loggedIn, required this.onAll});

  final List<ServiceOrder> orders;
  final bool loggedIn;
  final VoidCallback onAll;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(10, 7, 10, 7),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: FjInk.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Expanded(child: Text('最近订单', style: TextStyle(fontSize: 12, color: FjInk.caption))),
              MouseRegion(
                cursor: SystemMouseCursors.click,
                child: GestureDetector(
                  onTap: onAll,
                  child: const Text('全部 ↗', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: FjColors.purple)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 5),
          if (!loggedIn)
            const Padding(
              padding: EdgeInsets.only(top: 6),
              child: Text('登录后查看订单', style: TextStyle(fontSize: 12.5, color: FjInk.caption)),
            )
          else
            for (final o in orders.take(3))
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 3),
                child: Row(
                  children: [
                    Text(o.id, style: const TextStyle(fontSize: 11.5, color: FjColors.textFaint)),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(o.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: FjInk.title)),
                    ),
                    _StatusChip(order: o),
                  ],
                ),
              ),
        ],
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.order});

  final ServiceOrder order;

  @override
  Widget build(BuildContext context) {
    final (label, fg, bg) = switch (order.status) {
      ServiceOrderStatus.running => ('生成中${order.progress == null ? '' : ' ${order.progress}%'}', FjColors.purple, const Color(0x146200EE)),
      ServiceOrderStatus.done => ('已完成', FjInk.success, const Color(0x1A00B42A)),
      ServiceOrderStatus.pending => ('待补充素材', FjInk.body, const Color(0x1F86909C)),
      ServiceOrderStatus.failed => ('失败', FjInk.danger, const Color(0x1FF53F3F)),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(6)),
      child: Text(label, style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold, color: fg)),
    );
  }
}

/// 4820 → 4,820（余额、价格都用它，和服务端口径一致）。
String formatBeans(int value) {
  final s = value.abs().toString();
  final buf = StringBuffer(value < 0 ? '-' : '');
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) buf.write(',');
    buf.write(s[i]);
  }
  return buf.toString();
}
