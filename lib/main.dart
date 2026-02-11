import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'services/device_id_service.dart';
import 'app.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 한국어 로케일 초기화
  await initializeDateFormatting('ko_KR', null);

  // 앱 최초 실행 시 deviceId 생성/로드
  await DeviceIdService.getDeviceId();

  runApp(const KkhDiaryApp());
}
