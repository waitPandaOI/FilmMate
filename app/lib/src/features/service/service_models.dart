/// 直播服务用到的数据结构。
///
/// 价格、余额、订单全部由服务端下发，客户端只负责显示——不在这里做任何金额计算，
/// 免得有人改前端改价（见 README / 原型的说明）。
library;

/// 一条可下单的服务。
class ServiceItem {
  const ServiceItem({required this.name, required this.note, required this.price, this.priceUnit = '豆', this.path = '/service'});

  /// 服务名，例如「AI 感谢视频」。
  final String name;

  /// 一句说明，显示在名称下面。
  final String note;

  /// 价格（豆）。服务端下发前先用占位价。
  final int price;

  /// 价格单位，例如「豆」「豆起」。
  final String priceUnit;

  /// 下单页在站点上的路径。
  final String path;
}

/// 订单状态。
enum ServiceOrderStatus {
  /// 排队 / 生成中。
  running,

  /// 已完成。
  done,

  /// 还缺素材或还差确认。
  pending,

  /// 失败，需要客服介入。
  failed,
}

/// 一条订单。
class ServiceOrder {
  const ServiceOrder({required this.id, required this.title, required this.status, this.progress, this.time});

  final String id;
  final String title;
  final ServiceOrderStatus status;

  /// 0–100，只有 [ServiceOrderStatus.running] 时有意义。
  final int? progress;

  /// 显示用的时间，例如「12-26 18:20」。
  final String? time;
}

/// 账号信息（余额单位是豆）。
class ServiceAccount {
  const ServiceAccount({required this.nickname, required this.balance, required this.todayUsed, this.phone});

  final String nickname;
  final int balance;
  final int todayUsed;

  /// 脱敏手机号，例如「138****6688」。
  final String? phone;
}
