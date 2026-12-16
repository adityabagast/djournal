import 'package:flutter/services.dart';

import 'platform_info.dart';

const _channel = MethodChannel('nyawtat/device');

/// True kalau jaringan aktif berkuota (data seluler). Hanya Android yang
/// dicek; platform lain dianggap Wi-Fi.
Future<bool> isNetworkMetered() async {
  if (!PlatformInfo.isAndroid) return false;
  try {
    return await _channel.invokeMethod<bool>('isMetered') ?? false;
  } on MissingPluginException {
    return false;
  }
}
