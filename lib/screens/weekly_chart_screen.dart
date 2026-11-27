import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import '../models/mood_entry.dart';
import '../services/mood_storage_service.dart';
import '../widgets/mood_style.dart';

class WeeklyChartScreen extends StatefulWidget {
  const WeeklyChartScreen({super.key});

  @override
  State<WeeklyChartScreen> createState() => _WeeklyChartScreenState();
}

class _WeeklyChartScreenState extends State<WeeklyChartScreen> {
  static const Color _primaryPurple = Color(0xFF4F3CC9);
  static const Color _softPurple = Color(0xFFECE9FB);
  static const List<String> _dayNames = [
    'Sen',
    'Sel',
    'Rab',
    'Kam',
    'Jum',
    'Sab',
    'Min',
  ];

  final MoodStorageService _storageService = MoodStorageService();
  List<_DayMoodSummary> _weeklyData = [];
  Map<MoodType, int> _moodCounts = {};
  int _totalWeeklyEntries = 0;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadChartData();
  }

  double _scoreForMood(MoodType mood) {
    switch (mood) {
      case MoodType.senang:
      case MoodType.bersemangat:
        return 5.0;
      case MoodType.tenang:
        return 4.0;
      case MoodType.cemas:
        return 2.5;
      case MoodType.sedih:
        return 2.0;
      case MoodType.marah:
        return 1.0;
    }
  }

  Future<void> _loadChartData() async {
    final entries = await _storageService.loadEntries();
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    final List<_DayMoodSummary> days = [];
    final Map<MoodType, int> counts = {
      for (final mood in MoodType.values) mood: 0,
    };
    int total = 0;

    for (int i = 6; i >= 0; i--) {
      final date = today.subtract(Duration(days: i));
      final dayEntries = entries.where((e) {
        return e.dateTime.year == date.year &&
            e.dateTime.month == date.month &&
            e.dateTime.day == date.day;
      }).toList();

      if (dayEntries.isEmpty) {
        days.add(
          _DayMoodSummary(
            date: date,
            averageScore: 0,
            dominantMood: null,
            count: 0,
          ),
        );
      } else {
        double sumScore = 0;
        final Map<MoodType, int> dayFreq = {};

        for (final entry in dayEntries) {
          sumScore += _scoreForMood(entry.moodType);
          dayFreq[entry.moodType] = (dayFreq[entry.moodType] ?? 0) + 1;
          counts[entry.moodType] = (counts[entry.moodType] ?? 0) + 1;
          total++;
        }

        MoodType dominant = dayEntries.first.moodType;
        int maxCount = 0;
        dayFreq.forEach((mood, count) {
          if (count > maxCount) {
            maxCount = count;
            dominant = mood;
          }
        });

        days.add(
          _DayMoodSummary(
            date: date,
            averageScore: sumScore / dayEntries.length,
            dominantMood: dominant,
            count: dayEntries.length,
          ),
        );
      }
    }

    if (!mounted) return;
    setState(() {
      _weeklyData = days;
      _moodCounts = counts;
      _totalWeeklyEntries = total;
      _isLoading = false;
    });
  }

  MoodType? _getMostFrequentMood() {
    MoodType? topMood;
    int highest = 0;
    _moodCounts.forEach((mood, count) {
      if (count > highest) {
        highest = count;
        topMood = mood;
      }
    });
    return topMood;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? const Color(0xFF12131A) : const Color(0xFFF8F9FB);
    final appBarBg = isDark ? const Color(0xFF1C1E29) : Colors.white;
    final textPrimary = isDark ? Colors.white : Colors.black87;
    final topMood = _getMostFrequentMood();

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: appBarBg,
        elevation: 0,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_ios_new,
            color: textPrimary,
            size: 20,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        centerTitle: true,
        title: Text(
          'Statistik Mingguan',
          style: TextStyle(
            color: textPrimary,
            fontSize: 17,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSummaryRow(topMood, isDark),
                  const SizedBox(height: 18),
                  _buildChartCard(isDark),
                  const SizedBox(height: 18),
                  _buildMoodBreakdownCard(isDark),
                ],
              ),
            ),
    );
  }

  Widget _buildSummaryRow(MoodType? topMood, bool isDark) {
    final cardBg = isDark ? const Color(0xFF1C1E29) : Colors.white;
    final borderColor =
        isDark ? const Color(0xFF2B2E3D) : const Color(0xFFECEFF4);
    final textPrimary = isDark ? Colors.white : Colors.black87;
    final textSecondary = isDark ? Colors.white70 : Colors.black54;
    final accentPurple = isDark ? const Color(0xFF8C7AE6) : _primaryPurple;

    return Row(
      children: [
        Expanded(
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: cardBg,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: borderColor),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '7 Hari Terakhir',
                  style: TextStyle(fontSize: 12.5, color: textSecondary),
                ),
                const SizedBox(height: 6),
                Text(
                  '$_totalWeeklyEntries Catatan',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: accentPurple,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: cardBg,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: borderColor),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Mood Dominan',
                  style: TextStyle(fontSize: 12.5, color: textSecondary),
                ),
                const SizedBox(height: 6),
                Text(
                  topMood?.label ?? 'Belum ada',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: textPrimary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildChartCard(bool isDark) {
    final cardBg = isDark ? const Color(0xFF1C1E29) : Colors.white;
    final borderColor =
        isDark ? const Color(0xFF2B2E3D) : const Color(0xFFECEFF4);
    final textPrimary = isDark ? Colors.white : Colors.black87;
    final textSecondary = isDark ? Colors.white70 : Colors.black54;
    final axisColor = isDark ? Colors.white60 : Colors.black54;
    final gridColor =
        isDark ? const Color(0xFF262938) : const Color(0xFFF0F2F6);
    final backRodColor =
        isDark ? const Color(0xFF252836) : const Color(0xFFF4F6FA);
    final emptyBarColor = isDark ? const Color(0xFF2B2E3D) : _softPurple;

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 14),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Grafik Mood Mingguan',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Ketuk batang grafik untuk melihat detail perasaan harian',
            style: TextStyle(fontSize: 12, color: textSecondary),
          ),
          const SizedBox(height: 24),
          SizedBox(
            height: 220,
            child: BarChart(
              BarChartData(
                alignment: BarChartAlignment.spaceAround,
                maxY: 5.5,
                minY: 0,
                barTouchData: BarTouchData(
                  touchTooltipData: BarTouchTooltipData(
                    getTooltipColor: (_) => const Color(0xFF2A2D3D),
                    tooltipBorderRadius: BorderRadius.circular(8),
                    getTooltipItem: (group, groupIndex, rod, rodIndex) {
                      final item = _weeklyData[group.x];
                      if (item.count == 0 || item.dominantMood == null) {
                        return BarTooltipItem(
                          'Belum ada data',
                          const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        );
                      }
                      return BarTooltipItem(
                        '${item.dominantMood!.label}\n${item.count} catatan',
                        const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      );
                    },
                  ),
                ),
                titlesData: FlTitlesData(
                  topTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  rightTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 28,
                      interval: 1,
                      getTitlesWidget: (value, meta) {
                        if (value % 1 != 0 || value < 1 || value > 5) {
                          return const SizedBox.shrink();
                        }
                        return SideTitleWidget(
                          meta: meta,
                          space: 6,
                          child: Text(
                            value.toInt().toString(),
                            style: TextStyle(
                              fontSize: 11,
                              color: axisColor,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 30,
                      getTitlesWidget: (value, meta) {
                        final index = value.toInt();
                        if (index < 0 || index >= _weeklyData.length) {
                          return const SizedBox.shrink();
                        }
                        final weekday = _weeklyData[index].date.weekday;
                        return SideTitleWidget(
                          meta: meta,
                          space: 6,
                          child: Text(
                            _dayNames[weekday - 1],
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: axisColor,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  horizontalInterval: 1,
                  getDrawingHorizontalLine: (_) => FlLine(
                    color: gridColor,
                    strokeWidth: 1,
                  ),
                ),
                borderData: FlBorderData(show: false),
                barGroups: List.generate(_weeklyData.length, (index) {
                  final item = _weeklyData[index];
                  final barColor = item.dominantMood != null
                      ? MoodStyle.colorFor(item.dominantMood!)
                      : emptyBarColor;

                  return BarChartGroupData(
                    x: index,
                    barRods: [
                      BarChartRodData(
                        toY: item.averageScore,
                        color: barColor,
                        width: 22,
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(8),
                        ),
                        backDrawRodData: BackgroundBarChartRodData(
                          show: true,
                          toY: 5,
                          color: backRodColor,
                        ),
                      ),
                    ],
                  );
                }),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMoodBreakdownCard(bool isDark) {
    final cardBg = isDark ? const Color(0xFF1C1E29) : Colors.white;
    final borderColor =
        isDark ? const Color(0xFF2B2E3D) : const Color(0xFFECEFF4);
    final textPrimary = isDark ? Colors.white : Colors.black87;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Distribusi Perasaan',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: textPrimary,
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: MoodType.values.map((mood) {
              final count = _moodCounts[mood] ?? 0;
              final color = MoodStyle.colorFor(mood);
              return Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: isDark ? 0.25 : 0.16),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      MoodStyle.iconFor(mood),
                      size: 16,
                      color: isDark ? color : const Color(0xFF1F2328),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      '${mood.label}: $count',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: textPrimary,
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}

class _DayMoodSummary {
  final DateTime date;
  final double averageScore;
  final MoodType? dominantMood;
  final int count;

  const _DayMoodSummary({
    required this.date,
    required this.averageScore,
    required this.dominantMood,
    required this.count,
  });
}