import 'package:flutter/material.dart';
import '../services/diary_service.dart';

class StatsScreen extends StatefulWidget {
  const StatsScreen({super.key});

  @override
  State<StatsScreen> createState() => _StatsScreenState();
}

class _StatsScreenState extends State<StatsScreen> {
  final DiaryService _diaryService = DiaryService();

  List<Map<String, dynamic>> _weekStats = [];
  int _totalCount = 0;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadStats();
  }

  Future<void> _loadStats() async {
    setState(() => _isLoading = true);
    final stats = await _diaryService.getRecentWeekStats();
    final total = await _diaryService.getTotalCount();
    setState(() {
      _weekStats = stats;
      _totalCount = total;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final writtenDays = _weekStats.where((s) => s['hasEntry'] == true).length;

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
                    const Text(
                      '나의 기록',
                      style: TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF2D2D2D),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '꾸준히 쓰지 않아도 괜찮아요.',
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.grey[400],
                      ),
                    ),
                    const SizedBox(height: 32),

                    // 총 기록 수
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFF8F0),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: const Color(0xFFFFE0B2),
                          width: 1,
                        ),
                      ),
                      child: Column(
                        children: [
                          Text(
                            '$_totalCount',
                            style: const TextStyle(
                              fontSize: 48,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFFFF8C00),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '지금까지 쓴 한 줄',
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey[500],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 32),

                    // 최근 7일
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          '최근 7일',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF2D2D2D),
                          ),
                        ),
                        Text(
                          '$writtenDays / 7일 작성',
                          style: TextStyle(
                            fontSize: 13,
                            color: Colors.grey[500],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // 7일 그리드
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: _weekStats.map((stat) {
                        final hasEntry = stat['hasEntry'] as bool;
                        final dayOfWeek = stat['dayOfWeek'] as String;

                        return Column(
                          children: [
                            Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: hasEntry
                                    ? const Color(0xFFFF8C00)
                                    : const Color(0xFFF0F0F0),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Center(
                                child: Icon(
                                  hasEntry
                                      ? Icons.check_rounded
                                      : Icons.remove_rounded,
                                  size: 20,
                                  color: hasEntry
                                      ? Colors.white
                                      : Colors.grey[350],
                                ),
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              dayOfWeek,
                              style: TextStyle(
                                fontSize: 11,
                                color: hasEntry
                                    ? const Color(0xFFFF8C00)
                                    : Colors.grey[400],
                                fontWeight: hasEntry
                                    ? FontWeight.w600
                                    : FontWeight.w400,
                              ),
                            ),
                          ],
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 40),

                    // 동기부여 메시지
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF9F9F9),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Column(
                        children: [
                          const Text(
                            '💬',
                            style: TextStyle(fontSize: 28),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            _getMotivationMessage(writtenDays),
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey[600],
                              height: 1.6,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
      ),
    );
  }

  String _getMotivationMessage(int writtenDays) {
    if (writtenDays == 0) {
      return '아직 이번 주에 기록이 없어요.\n오늘 한 줄, 시작해볼까요?';
    } else if (writtenDays <= 2) {
      return '조금씩 기록하고 있네요.\n그것만으로도 충분해요.';
    } else if (writtenDays <= 4) {
      return '꽤 꾸준히 쓰고 있어요!\n이 페이스 좋아요.';
    } else if (writtenDays <= 6) {
      return '거의 매일 쓰고 있네요.\n대단해요!';
    } else {
      return '7일 연속 작성!\n완벽한 한 주였어요. 👏';
    }
  }
}
