import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/diary.dart';

/// 웹 호환 JSON 기반 저장소 (SharedPreferences 사용)
/// 네이티브 전환 시 sqflite로 교체 가능
class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  static const String _storageKey = 'diary_entries';

  factory DatabaseHelper() => _instance;

  DatabaseHelper._internal();

  /// 전체 일기 목록 로드
  Future<List<Diary>> _loadAll() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonStr = prefs.getString(_storageKey);
    if (jsonStr == null) return [];

    final List<dynamic> jsonList = json.decode(jsonStr);
    return jsonList.map((e) => Diary.fromMap(e as Map<String, dynamic>)).toList();
  }

  /// 전체 일기 목록 저장
  Future<void> _saveAll(List<Diary> diaries) async {
    final prefs = await SharedPreferences.getInstance();
    final jsonStr = json.encode(diaries.map((d) => d.toMap()).toList());
    await prefs.setString(_storageKey, jsonStr);
  }

  /// deviceId + date 기준 조회
  Future<Diary?> queryByDeviceAndDate(String deviceId, String date) async {
    final all = await _loadAll();
    try {
      return all.firstWhere(
        (d) => d.deviceId == deviceId && d.diaryDate == date,
      );
    } catch (_) {
      return null;
    }
  }

  /// 일기 삽입 (자동 ID 부여)
  Future<Diary> insert(Diary diary) async {
    final all = await _loadAll();
    final maxId = all.isEmpty ? 0 : all.map((d) => d.id ?? 0).reduce((a, b) => a > b ? a : b);
    final newDiary = diary.copyWith(id: maxId + 1);
    all.add(newDiary);
    await _saveAll(all);
    return newDiary;
  }

  /// 일기 수정 (id 기준)
  Future<void> update(int id, String content) async {
    final all = await _loadAll();
    final index = all.indexWhere((d) => d.id == id);
    if (index != -1) {
      all[index] = all[index].copyWith(
        content: content,
        updatedAt: DateTime.now(),
      );
      await _saveAll(all);
    }
  }

  /// deviceId 기준 월별 조회
  Future<List<Diary>> queryByDeviceAndMonth(
    String deviceId,
    String firstDay,
    String lastDay,
  ) async {
    final all = await _loadAll();
    return all
        .where((d) =>
            d.deviceId == deviceId &&
            d.diaryDate.compareTo(firstDay) >= 0 &&
            d.diaryDate.compareTo(lastDay) <= 0)
        .toList()
      ..sort((a, b) => a.diaryDate.compareTo(b.diaryDate));
  }

  /// deviceId 기준 특정 날짜 존재 여부
  Future<bool> existsByDeviceAndDate(String deviceId, String date) async {
    final diary = await queryByDeviceAndDate(deviceId, date);
    return diary != null;
  }

  /// deviceId 기준 전체 개수
  Future<int> countByDevice(String deviceId) async {
    final all = await _loadAll();
    return all.where((d) => d.deviceId == deviceId).length;
  }
}
