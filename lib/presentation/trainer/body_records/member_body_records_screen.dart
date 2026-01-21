import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_colors.dart';
import '../../../data/services/firestore_service.dart';
import '../../../providers/members/members_provider.dart';

// 인바디 기록 모델
class _BodyRecordItem {
  final String id;
  final DateTime date;
  final double weight;
  final double muscleMass;
  final double bodyFatPercent;
  final int inBodyScore;
  final double? bmi;

  _BodyRecordItem({
    required this.id,
    required this.date,
    required this.weight,
    required this.muscleMass,
    required this.bodyFatPercent,
    required this.inBodyScore,
    this.bmi,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'date': Timestamp.fromDate(date),
    'weight': weight,
    'muscleMass': muscleMass,
    'bodyFatPercent': bodyFatPercent,
    'inBodyScore': inBodyScore,
    'bmi': bmi,
  };

  factory _BodyRecordItem.fromJson(Map<String, dynamic> json) => _BodyRecordItem(
    id: json['id'] as String,
    date: (json['date'] as Timestamp).toDate(),
    weight: (json['weight'] as num).toDouble(),
    muscleMass: (json['muscleMass'] as num).toDouble(),
    bodyFatPercent: (json['bodyFatPercent'] as num).toDouble(),
    inBodyScore: json['inBodyScore'] as int,
    bmi: json['bmi'] != null ? (json['bmi'] as num).toDouble() : null,
  );
}

// 인바디 기록 Provider (Firebase 실시간 스트림) - userId 기반
final trainerBodyRecordProvider = StreamProvider.family<List<_BodyRecordItem>, String>((ref, userId) {
  final firestoreService = FirestoreService();
  return firestoreService.bodyRecordsStream(userId).map(
    (records) => records.map((r) => _BodyRecordItem.fromJson(r)).toList(),
  );
});

class MemberBodyRecordsScreen extends ConsumerWidget {
  final String memberId;

  const MemberBodyRecordsScreen({super.key, required this.memberId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // 먼저 회원 정보를 가져와서 userId 확인
    final member = ref.watch(memberByIdProvider(memberId));

    // 회원 정보가 없는 경우
    if (member == null) {
      return Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => context.pop(),
          ),
          title: const Text('인바디 기록'),
        ),
        body: const Center(child: Text('회원을 찾을 수 없습니다')),
      );
    }

    // userId가 없는 경우 (회원이 앱에 연결되지 않음)
    if (member.userId == null || member.userId!.isEmpty) {
      return Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => context.pop(),
          ),
          title: const Text('인바디 기록'),
        ),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.link_off, size: 64, color: Colors.grey[400]),
                const SizedBox(height: 16),
                const Text(
                  '회원이 아직 앱에 연결되지 않았습니다',
                  style: TextStyle(fontSize: 16, color: Colors.grey),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                const Text(
                  '회원이 앱에 연결되면 인바디 기록을 함께 볼 수 있습니다',
                  style: TextStyle(fontSize: 14, color: Colors.grey),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      );
    }

    // userId로 인바디 기록 조회
    final recordsAsync = ref.watch(trainerBodyRecordProvider(member.userId!));

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
        title: const Text('인바디 기록'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => _showAddRecordDialog(context, ref, member.userId!),
          ),
        ],
      ),
      body: recordsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('오류가 발생했습니다: $e')),
        data: (records) => _buildBody(context, ref, records, member.userId!),
      ),
    );
  }

  Widget _buildBody(BuildContext context, WidgetRef ref, List<_BodyRecordItem> records, String userId) {
    final reversedRecords = records.reversed.toList();
    final latestRecord = records.isNotEmpty ? records.first : null;

    if (records.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.monitor_weight_outlined,
              size: 64,
              color: AppColors.textTertiary,
            ),
            const SizedBox(height: 16),
            const Text(
              '아직 기록이 없습니다',
              style: TextStyle(
                fontSize: 16,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () => _showAddRecordDialog(context, ref, userId),
              icon: const Icon(Icons.add),
              label: const Text('기록 추가'),
            ),
          ],
        ),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 최근 기록 요약
          if (latestRecord != null) _buildLatestSummary(latestRecord),
          const SizedBox(height: 24),

          // 변화 추이 그래프 섹션
          const Text(
            '변화 추이',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),

          // 4개의 그래프를 2x2 그리드로 표시
          Row(
            children: [
              Expanded(
                child: _buildMiniChart(
                  title: '인바디 점수',
                  unit: '점',
                  records: reversedRecords,
                  getValue: (r) => r.inBodyScore.toDouble(),
                  color: const Color(0xFF4FC3F7),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildMiniChart(
                  title: '체중',
                  unit: 'kg',
                  records: reversedRecords,
                  getValue: (r) => r.weight,
                  color: const Color(0xFF81C784),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _buildMiniChart(
                  title: '골격근량',
                  unit: 'kg',
                  records: reversedRecords,
                  getValue: (r) => r.muscleMass,
                  color: const Color(0xFFFFB74D),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildMiniChart(
                  title: '체지방률',
                  unit: '%',
                  records: reversedRecords,
                  getValue: (r) => r.bodyFatPercent,
                  color: const Color(0xFFE57373),
                ),
              ),
            ],
          ),

          const SizedBox(height: 24),

          // 기록 목록
          const Text(
            '기록 목록',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          ...records.map((record) => _buildRecordItem(context, ref, record, userId)),
        ],
      ),
    );
  }

  Widget _buildLatestSummary(_BodyRecordItem record) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text(
                '최근 측정',
                style: TextStyle(
                  fontSize: 14,
                  color: AppColors.textSecondary,
                ),
              ),
              const Spacer(),
              Text(
                _formatDate(record.date),
                style: const TextStyle(
                  fontSize: 14,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              _buildSummaryItem('점수', '${record.inBodyScore}점', const Color(0xFF4FC3F7)),
              _buildSummaryItem('체중', '${record.weight}kg', const Color(0xFF81C784)),
              _buildSummaryItem('골격근', '${record.muscleMass}kg', const Color(0xFFFFB74D)),
              _buildSummaryItem('체지방률', '${record.bodyFatPercent}%', const Color(0xFFE57373)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryItem(String label, String value, Color color) {
    return Expanded(
      child: Column(
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMiniChart({
    required String title,
    required String unit,
    required List<_BodyRecordItem> records,
    required double Function(_BodyRecordItem) getValue,
    required Color color,
  }) {
    final latestValue = records.isNotEmpty ? getValue(records.last) : 0.0;
    final changeValue = records.length >= 2
        ? getValue(records.last) - getValue(records[records.length - 2])
        : 0.0;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 13,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              Text(
                '${latestValue.toStringAsFixed(1)}$unit',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
              const Spacer(),
              if (changeValue != 0)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: changeValue > 0
                        ? AppColors.success.withValues(alpha: 0.1)
                        : AppColors.error.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    '${changeValue > 0 ? '+' : ''}${changeValue.toStringAsFixed(1)}',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      color: changeValue > 0 ? AppColors.success : AppColors.error,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 60,
            child: _MiniLineChart(
              records: records,
              getValue: getValue,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecordItem(BuildContext context, WidgetRef ref, _BodyRecordItem record, String userId) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Text(
            _formatDate(record.date),
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildRecordValue('${record.inBodyScore}점'),
                _buildRecordValue('${record.weight}kg'),
                _buildRecordValue('${record.muscleMass}kg'),
                _buildRecordValue('${record.bodyFatPercent}%'),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline, size: 20, color: AppColors.textTertiary),
            onPressed: () => _deleteRecord(context, ref, record, userId),
          ),
        ],
      ),
    );
  }

  Widget _buildRecordValue(String value) {
    return Text(
      value,
      style: const TextStyle(
        fontSize: 13,
        color: AppColors.textSecondary,
      ),
    );
  }

  void _showAddRecordDialog(BuildContext context, WidgetRef ref, String userId) {
    final scoreController = TextEditingController();
    final weightController = TextEditingController();
    final muscleController = TextEditingController();
    final fatController = TextEditingController();
    final firestoreService = FirestoreService();

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('인바디 기록 추가'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: scoreController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: '인바디 점수',
                  hintText: '예: 75',
                  suffixText: '점',
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: weightController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(
                  labelText: '체중',
                  hintText: '예: 70.5',
                  suffixText: 'kg',
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: muscleController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(
                  labelText: '골격근량',
                  hintText: '예: 32.5',
                  suffixText: 'kg',
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: fatController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(
                  labelText: '체지방률',
                  hintText: '예: 18.5',
                  suffixText: '%',
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('취소'),
          ),
          ElevatedButton(
            onPressed: () async {
              final score = int.tryParse(scoreController.text) ?? 0;
              final weight = double.tryParse(weightController.text) ?? 0;
              final muscle = double.tryParse(muscleController.text) ?? 0;
              final fat = double.tryParse(fatController.text) ?? 0;

              if (score > 0 && weight > 0 && muscle > 0 && fat > 0) {
                final record = _BodyRecordItem(
                  id: DateTime.now().millisecondsSinceEpoch.toString(),
                  date: DateTime.now(),
                  weight: weight,
                  muscleMass: muscle,
                  bodyFatPercent: fat,
                  inBodyScore: score,
                );
                // Firebase에 userId 기반으로 저장
                await firestoreService.saveBodyRecord(userId, record.toJson());
                if (!context.mounted) return;
                Navigator.pop(dialogContext);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('인바디 기록이 추가되었습니다')),
                );
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('모든 항목을 올바르게 입력해주세요')),
                );
              }
            },
            child: const Text('저장'),
          ),
        ],
      ),
    );
  }

  void _deleteRecord(BuildContext context, WidgetRef ref, _BodyRecordItem record, String userId) {
    final firestoreService = FirestoreService();

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('기록 삭제'),
        content: Text('${_formatDate(record.date)} 기록을 삭제하시겠습니까?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('취소'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            onPressed: () async {
              // Firebase에서 userId 기반으로 삭제
              await firestoreService.deleteBodyRecord(userId, record.id);
              if (!context.mounted) return;
              Navigator.pop(dialogContext);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('기록이 삭제되었습니다')),
              );
            },
            child: const Text('삭제'),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.year}.${date.month.toString().padLeft(2, '0')}.${date.day.toString().padLeft(2, '0')}';
  }
}

class _MiniLineChart extends StatelessWidget {
  final List<_BodyRecordItem> records;
  final double Function(_BodyRecordItem) getValue;
  final Color color;

  const _MiniLineChart({
    required this.records,
    required this.getValue,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    if (records.isEmpty) {
      return const Center(child: Text('데이터 없음', style: TextStyle(fontSize: 12)));
    }

    final values = records.map(getValue).toList();
    final minValue = values.reduce((a, b) => a < b ? a : b) - 5;
    final maxValue = values.reduce((a, b) => a > b ? a : b) + 5;

    return CustomPaint(
      size: const Size(double.infinity, 60),
      painter: _MiniChartPainter(
        values: values,
        minValue: minValue,
        maxValue: maxValue,
        color: color,
      ),
    );
  }
}

class _MiniChartPainter extends CustomPainter {
  final List<double> values;
  final double minValue;
  final double maxValue;
  final Color color;

  _MiniChartPainter({
    required this.values,
    required this.minValue,
    required this.maxValue,
    required this.color,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (values.isEmpty) return;

    final chartHeight = size.height;
    final chartWidth = size.width;
    final range = maxValue - minValue;

    // 라인 페인트
    final linePaint = Paint()
      ..color = color
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    // 채우기 페인트
    final fillPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          color.withValues(alpha: 0.3),
          color.withValues(alpha: 0.0),
        ],
      ).createShader(Rect.fromLTWH(0, 0, chartWidth, chartHeight))
      ..style = PaintingStyle.fill;

    final stepX = chartWidth / (values.length - 1).clamp(1, 100);
    final path = Path();
    final fillPath = Path();
    final points = <Offset>[];

    for (int i = 0; i < values.length; i++) {
      final x = i * stepX;
      final y = chartHeight - ((values[i] - minValue) / range * chartHeight);
      points.add(Offset(x, y));

      if (i == 0) {
        path.moveTo(x, y);
        fillPath.moveTo(x, chartHeight);
        fillPath.lineTo(x, y);
      } else {
        path.lineTo(x, y);
        fillPath.lineTo(x, y);
      }
    }

    fillPath.lineTo(chartWidth, chartHeight);
    fillPath.close();

    canvas.drawPath(fillPath, fillPaint);
    canvas.drawPath(path, linePaint);

    // 마지막 포인트 강조
    if (points.isNotEmpty) {
      final lastPoint = points.last;
      canvas.drawCircle(
        lastPoint,
        4,
        Paint()..color = Colors.white,
      );
      canvas.drawCircle(
        lastPoint,
        3,
        Paint()..color = color,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
