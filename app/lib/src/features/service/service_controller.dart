// 构造参数用私有字段接收（对外只暴露只读 getter），这条 lint 在这里不适用。
// ignore_for_file: prefer_initializing_formals

import 'package:flutter/foundation.dart';

import 'service_models.dart';

/// 直播服务所在的站点。
///
/// 留空表示还没接服务端：正式构建里界面显示「未登录」，调试构建里用假数据把界面跑起来，
/// 方便看效果。接服务端时用 `--dart-define=CHANGWU_SERVICE_URL=https://你的站点` 打进去。
abstract final class ServiceConfig {
  static const baseUrl = String.fromEnvironment('CHANGWU_SERVICE_URL', defaultValue: '');

  static bool get configured => baseUrl.isNotEmpty;

  /// 站点上的某个页面（例如下单页）；没配地址时返回 null。
  static Uri? uri(String path) {
    if (!configured) return null;
    final base = Uri.tryParse(baseUrl);
    if (base == null || !base.hasScheme) return null;
    return base.replace(path: path, query: null, fragment: null);
  }
}

/// 直播服务的数据源。
///
/// 现在还没有服务端，所以这里只有占位数据和调试用的假账号；接上服务端后把 [load] 里的
/// TODO 换成真实请求即可，界面不用改。
class ServiceController extends ChangeNotifier {
  ServiceController({ServiceAccount? account, List<ServiceOrder> orders = const [], List<ServiceItem> services = defaultServices})
    : _account = account,
      _orders = orders,
      _services = services;

  /// 调试用：一个看起来像真的已登录账号，方便看有余额、有订单时的样子。
  factory ServiceController.demo() =>
      ServiceController(account: demoAccount, orders: demoOrders, services: defaultServices);

  /// 还没接服务端时的占位服务与价格；接上后由 `GET /services` 的返回覆盖。
  static const defaultServices = [
    ServiceItem(name: 'AI 感谢视频', note: '一键成片 · 交付到网页版', price: 199, priceUnit: '豆起'),
    ServiceItem(name: '直播礼物定制', note: '主播 / 大哥专属', price: 30000),
    ServiceItem(name: '素材代剪', note: '人工 · 24 小时内', price: 4000, priceUnit: '豆起'),
  ];

  static const demoAccount = ServiceAccount(nickname: '王姐的直播间', balance: 4820, todayUsed: 199, phone: '138****6688');

  static const demoOrders = [
    ServiceOrder(id: '#20261226-18', title: 'AI 感谢视频', status: ServiceOrderStatus.running, progress: 62),
    ServiceOrder(id: '#20261226-17', title: '直播礼物定制', status: ServiceOrderStatus.done),
  ];

  ServiceAccount? _account;
  List<ServiceOrder> _orders;
  List<ServiceItem> _services;

  /// null 表示未登录。
  ServiceAccount? get account => _account;
  bool get loggedIn => _account != null;
  List<ServiceOrder> get orders => _orders;
  List<ServiceItem> get services => _services;

  /// 拉账号、订单与服务列表。
  ///
  /// 现在还没接服务端，这里是空实现：没配地址时界面用 [defaultServices] 的占位价。
  /// 接的时候照下面的约定写，界面一行都不用改：
  ///
  /// ```json
  /// GET /services
  /// {
  ///   "version": 1,               // 结构版本：将来改结构时客户端按它分支
  ///   "minAppVersion": "5.56.0",  // 可选：低于它的客户端提示升级，而不是崩掉
  ///   "items": [
  ///     {"id": "thanks", "name": "AI 感谢视频", "note": "一键成片 · 交付到网页版",
  ///      "price": 199, "priceUnit": "豆起", "path": "/service/thanks",
  ///      "enabled": true, "sort": 10}
  ///   ]
  /// }
  /// GET /me                  → {"nickname": "…", "balance": 4820, "todayUsed": 199, "phone": "138****6688"}
  /// GET /orders?limit=3      → {"items": [{"id": "#…", "title": "…", "status": "running", "progress": 62}]}
  /// ```
  ///
  /// 三条约定：
  /// 1. 只加字段、不改字段——只要字段名和含义不变，服务端随时能上线新服务、改价格、调顺序，客户端自动跟着变。
  ///    反过来，改接口路径、改字段名、把计价单位从豆改成人民币，都得发版。
  /// 2. 接口失败就回落到上次成功的缓存，再不行用 [defaultServices]，界面不能空。
  /// 3. 服务端可能下发超过 3 个服务，页面要能横向滚动，或者只取前 3 个 + 「更多」。
  Future<void> load() async {
    if (!ServiceConfig.configured) return;
  }

  /// 调试用：假装扫码完成，直接切到已登录的样子（正式构建里没有服务端时不会走到）。
  void signInForDemo() {
    _account = demoAccount;
    _orders = demoOrders;
    notifyListeners();
  }
}
