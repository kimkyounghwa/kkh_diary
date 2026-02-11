import 'package:intl/intl.dart';
import '../models/diary.dart';
import 'database_helper.dart';
import 'device_id_service.dart';

class DiaryService {
  final DatabaseHelper _dbHelper = DatabaseHelper();

  /// 오늘 날짜 문자열 (YYYY-MM-DD)
  String get todayString => DateFormat('yyyy-MM-dd').format(DateTime.now());

  /// 오늘 일기 존재 여부 확인
  Future<bool> hasTodayDiary() async {
    final diary = await getDiaryByDate(todayString);
    return diary != null;
  }

  /// 특정 날짜의 일기 조회
  Future<Diary?> getDiaryByDate(String date) async {
    final deviceId = await DeviceIdService.getDeviceId();
    return await _dbHelper.queryByDeviceAndDate(deviceId, date);
  }

  /// 일기 작성 (INSERT)
  Future<Diary> createDiary(String content) async {
    final deviceId = await DeviceIdService.getDeviceId();
    final now = DateTime.now();

    final diary = Diary(
      deviceId: deviceId,
      diaryDate: todayString,
      content: content,
      createdAt: now,
      updatedAt: now,
    );

    return await _dbHelper.insert(diary);
  }

  /// 일기 수정 (UPDATE)
  Future<void> updateDiary(int id, String content) async {
    await _dbHelper.update(id, content);
  }

  /// 일기 작성 또는 수정 (UPSERT)
  Future<Diary> saveOrUpdateTodayDiary(String content) async {
    final existing = await getDiaryByDate(todayString);
    if (existing != null) {
      await updateDiary(existing.id!, content);
      return existing.copyWith(
        content: content,
        updatedAt: DateTime.now(),
      );
    } else {
      return await createDiary(content);
    }
  }

  /// 특정 월의 일기 목록 조회 (캘린더용)
  Future<Map<String, Diary>> getDiariesForMonth(DateTime month) async {
    final deviceId = await DeviceIdService.getDeviceId();

    final firstDay = DateFormat('yyyy-MM-dd')
        .format(DateTime(month.year, month.month, 1));
    final lastDay = DateFormat('yyyy-MM-dd')
        .format(DateTime(month.year, month.month + 1, 0));

    final results = await _dbHelper.queryByDeviceAndMonth(
      deviceId,
      firstDay,
      lastDay,
    );

    final map = <String, Diary>{};
    for (final diary in results) {
      map[diary.diaryDate] = diary;
    }
    return map;
  }

  /// 최근 7일 작성 여부 통계
  Future<List<Map<String, dynamic>>> getRecentWeekStats() async {
    final deviceId = await DeviceIdService.getDeviceId();
    final dateFormat = DateFormat('yyyy-MM-dd');

    final stats = <Map<String, dynamic>>[];

    for (int i = 6; i >= 0; i--) {
      final date = DateTime.now().subtract(Duration(days: i));
      final dateStr = dateFormat.format(date);

      final hasEntry = await _dbHelper.existsByDeviceAndDate(deviceId, dateStr);

      stats.add({
        'date': dateStr,
        'dayOfWeek': DateFormat('E', 'ko_KR').format(date),
        'hasEntry': hasEntry,
      });
    }

    return stats;
  }

  /// 전체 일기 개수
  Future<int> getTotalCount() async {
    final deviceId = await DeviceIdService.getDeviceId();
    return await _dbHelper.countByDevice(deviceId);
  }
}
