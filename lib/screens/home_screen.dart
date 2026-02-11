import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/diary.dart';
import '../services/diary_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final DiaryService _diaryService = DiaryService();
  final TextEditingController _controller = TextEditingController();

  Diary? _todayDiary;
  bool _isLoading = true;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _loadTodayDiary();
  }

  Future<void> _loadTodayDiary() async {
    setState(() => _isLoading = true);
    final diary = await _diaryService.getDiaryByDate(_diaryService.todayString);
    setState(() {
      _todayDiary = diary;
      if (diary != null) {
        _controller.text = diary.content;
      }
      _isLoading = false;
    });
  }

  Future<void> _saveDiary() async {
    final content = _controller.text.trim();
    if (content.isEmpty) return;

    setState(() => _isSaving = true);
    try {
      final diary = await _diaryService.saveOrUpdateTodayDiary(content);
      setState(() {
        _todayDiary = diary;
        _isSaving = false;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              _todayDiary != null ? '오늘의 한 줄이 저장되었어요.' : '오늘의 한 줄이 수정되었어요.',
            ),
            backgroundColor: const Color(0xFFFF8C00),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        );
      }
    } catch (e) {
      setState(() => _isSaving = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('저장에 실패했어요: $e')),
        );
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final today = DateFormat('yyyy년 M월 d일 EEEE', 'ko_KR').format(DateTime.now());

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: _isLoading
            ? const Center(
                child: CircularProgressIndicator(
                  color: Color(0xFFFF8C00),
                ),
              )
            : SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      today,
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey[500],
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      '오늘 하루,\n한 줄로 남겨보세요.',
                      style: TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF2D2D2D),
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '잘 쓰지 않아도 괜찮아요. 짧아도 충분해요.',
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.grey[400],
                      ),
                    ),
                    const SizedBox(height: 40),
                    Container(
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFF8F0),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: const Color(0xFFFFE0B2),
                          width: 1,
                        ),
                      ),
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (_todayDiary != null)
                            Container(
                              margin: const EdgeInsets.only(bottom: 12),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFF8C00).withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: const Text(
                                '이미 작성됨 · 수정 가능',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Color(0xFFFF8C00),
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          TextField(
                            controller: _controller,
                            maxLength: 100,
                            maxLines: 1,
                            style: const TextStyle(
                              fontSize: 16,
                              color: Color(0xFF2D2D2D),
                            ),
                            decoration: InputDecoration(
                              hintText: '오늘을 한 줄로 표현한다면?',
                              hintStyle: TextStyle(
                                color: Colors.grey[350],
                                fontSize: 16,
                              ),
                              border: InputBorder.none,
                              counterStyle: TextStyle(
                                color: Colors.grey[400],
                                fontSize: 11,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: ElevatedButton(
                        onPressed: _isSaving ? null : _saveDiary,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFFF8C00),
                          foregroundColor: Colors.white,
                          disabledBackgroundColor: const Color(0xFFFFCC80),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                          elevation: 0,
                        ),
                        child: _isSaving
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : Text(
                                _todayDiary != null ? '수정하기' : '저장하기',
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                      ),
                    ),
                    const SizedBox(height: 32),
                    if (_todayDiary != null) ...[
                      Divider(color: Colors.grey[200]),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Icon(Icons.access_time, size: 14, color: Colors.grey[400]),
                          const SizedBox(width: 6),
                          Text(
                            '작성: ${DateFormat('HH:mm').format(_todayDiary!.createdAt)}',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey[400],
                            ),
                          ),
                          if (_todayDiary!.updatedAt != _todayDiary!.createdAt) ...[
                            const SizedBox(width: 16),
                            Text(
                              '수정: ${DateFormat('HH:mm').format(_todayDiary!.updatedAt)}',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey[400],
                              ),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ],
                ),
              ),
      ),
    );
  }
}
