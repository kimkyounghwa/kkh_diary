import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

class DeviceIdService {
  static const String _key = 'device_id';
  static String? _cachedDeviceId;

  /// 앱 최초 실행 시 UUID를 생성하여 SharedPreferences에 저장.
  /// 이후에는 저장된 값을 반환.
  static Future<String> getDeviceId() async {
    if (_cachedDeviceId != null) return _cachedDeviceId!;

    final prefs = await SharedPreferences.getInstance();
    String? deviceId = prefs.getString(_key);

    if (deviceId == null) {
      deviceId = const Uuid().v4();
      await prefs.setString(_key, deviceId);
    }

    _cachedDeviceId = deviceId;
    return deviceId;
  }
}
