import 'package:flutter/material.dart';
import '../models/mood_entry.dart';
import '../services/mood_storage_service.dart';
import '../services/theme_service.dart';
import '../widgets/mood_style.dart';
import 'add_edit_mood_screen.dart';
import 'weekly_chart_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const Color _primaryPurple = Color(0xFF4F3CC9);
  static const Color _softPurple = Color(0xFFECE9FB);
  static const List<String> _monthNames = [
    'Januari',
    'Februari',
    'Maret',
    'April',
    'Mei',
    'Juni',
    'Juli',
    'Agustus',
    'September',
    'Oktober',
    'November',
    'Desember',
  ];

  final MoodStorageService _storageService = MoodStorageService();
  List<MoodEntry> _entries = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadMoods();
  }

  Future<void> _loadMoods() async {
    setState(() => _isLoading = true);
    final entries = await _storageService.loadEntries();
    if (!mounted) return;
    setState(() {
      _entries = entries;
      _isLoading = false;
    });
  }

  Future<void> _openAddMood() async {
    final result = await Navigator.push<MoodEntry>(
      context,
      MaterialPageRoute(
        builder: (context) => const AddEditMoodScreen(),
      ),
    );

    if (result != null) {
      await _storageService.addEntry(result);
      await _loadMoods();
    }
  }

  Future<void> _openEditMood(MoodEntry entry) async {
    final result = await Navigator.push<MoodEntry>(
      context,
      MaterialPageRoute(
        builder: (context) => AddEditMoodScreen(initialMood: entry),
      ),
    );

    if (result != null) {
      await _storageService.updateEntry(result);
      await _loadMoods();
    }
  }

  Future<void> _confirmDelete(MoodEntry entry) async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Catatan Mood?'),
        content: Text(
          'Catatan "${entry.moodType.label}" akan dihapus permanen.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (shouldDelete == true) {
      await _storageService.deleteEntry(entry.id);
      await _loadMoods();
    }
  }

  int _calculateStreak() {
    if (_entries.isEmpty) return 0;

    final uniqueDays = _entries
        .map((e) => DateTime.utc(e.dateTime.year, e.dateTime.month, e.dateTime.day))
        .toSet()
        .toList()
      ..sort((a, b) => b.compareTo(a));

    final now = DateTime.now();
    final today = DateTime.utc(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));

    if (uniqueDays.first != today && uniqueDays.first != yesterday) {
      return 0;
    }

    int streak = 1;
    for (int i = 0; i < uniqueDays.length - 1; i++) {
      final diff = uniqueDays[i].difference(uniqueDays[i + 1]).inDays;
      if (diff == 1) {
        streak++;
      } else {
        break;
      }
    }
    return streak;
  }

  String _getSectionHeader(DateTime dt) {
    final now = DateTime.now();
    final today = DateTime.utc(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final target = DateTime.utc(dt.year, dt.month, dt.day);

    if (target == today) return 'Hari ini';
    if (target == yesterday) return 'Kemarin';
    return '${dt.day} ${_monthNames[dt.month - 1]} ${dt.year}';
  }

  Map<String, List<MoodEntry>> _groupEntriesByDate() {
    final Map<String, List<MoodEntry>> grouped = {};
    for (final entry in _entries) {
      final key = _getSectionHeader(entry.dateTime);
      grouped.putIfAbsent(key, () => []).add(entry);
    }
    return grouped;
  }

  String _formatTimeAndNote(MoodEntry entry) {
    final hour = entry.dateTime.hour.toString().padLeft(2, '0');
    final minute = entry.dateTime.minute.toString().padLeft(2, '0');
    final timeStr = '$hour:$minute';

    if (entry.note != null && entry.note!.trim().isNotEmpty) {
      return '$timeStr • ${entry.note!.trim()}';
    }
    return timeStr;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? const Color(0xFF12131A) : const Color(0xFFF8F9FB);
    final textPrimary = isDark ? Colors.white : Colors.black87;
    final accentPurple = isDark ? const Color(0xFF8C7AE6) : _primaryPurple;

    final streak = _calculateStreak();
    final groupedEntries = _groupEntriesByDate();

    return Scaffold(
      backgroundColor: bgColor,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(streak, isDark),
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : _entries.isEmpty
                      ? _buildEmptyState(isDark)
                      : ListView(
                          padding: const EdgeInsets.fromLTRB(20, 12, 20, 96),
                          children: groupedEntries.entries.map((group) {
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 18),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    group.key,
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w700,
                                      color: textPrimary,
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  ...group.value.map(
                                    (entry) => Padding(
                                      padding: const EdgeInsets.only(bottom: 10),
                                      child: _buildMoodCard(entry, isDark),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }).toList(),
                        ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _openAddMood,
        backgroundColor: accentPurple,
        foregroundColor: Colors.white,
        shape: const CircleBorder(),
        elevation: 3,
        child: const Icon(Icons.add, size: 28),
      ),
    );
  }

  Widget _buildHeader(int streak, bool isDark) {
    final surfaceColor = isDark ? const Color(0xFF1C1E29) : Colors.white;
    final badgeBg = isDark ? const Color(0xFF28253E) : _softPurple;
    final accentPurple = isDark ? const Color(0xFF8C7AE6) : _primaryPurple;
    final textPrimary = isDark ? Colors.white : Colors.black87;
    final textSecondary = isDark ? Colors.white70 : Colors.black54;

    return Container(
      width: double.infinity,
      color: surfaceColor,
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Halo, Alfarreza 👋',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Bagaimana perasaanmu hari ini?',
                      style: TextStyle(
                        fontSize: 13.5,
                        color: textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              InkWell(
                onTap: ThemeService.toggleTheme,
                borderRadius: BorderRadius.circular(19),
                child: Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: badgeBg,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
                    color: accentPurple,
                    size: 20,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              InkWell(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const WeeklyChartScreen(),
                    ),
                  );
                },
                borderRadius: BorderRadius.circular(19),
                child: Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: badgeBg,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.bar_chart_rounded,
                    color: accentPurple,
                    size: 20,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: badgeBg,
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: Text(
                  'A',
                  style: TextStyle(
                    color: accentPurple,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
            decoration: BoxDecoration(
              color: badgeBg,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              '🔥 $streak hari berturut-turut mencatat mood',
              style: TextStyle(
                color: accentPurple,
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(bool isDark) {
    final badgeBg = isDark ? const Color(0xFF28253E) : _softPurple;
    final accentPurple = isDark ? const Color(0xFF8C7AE6) : _primaryPurple;
    final textPrimary = isDark ? Colors.white : Colors.black87;
    final textSecondary = isDark ? Colors.white70 : Colors.black54;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: badgeBg,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.mood,
                size: 48,
                color: accentPurple,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Belum ada catatan mood',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Tekan tombol + di kanan bawah untuk mulai mencatat perasaanmu hari ini.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13.5,
                color: textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMoodCard(MoodEntry entry, bool isDark) {
    final moodColor = MoodStyle.colorFor(entry.moodType);
    final cardBg = isDark ? const Color(0xFF1C1E29) : Colors.white;
    final borderColor =
        isDark ? const Color(0xFF2B2E3D) : const Color(0xFFECEFF4);
    final textPrimary = isDark ? Colors.white : Colors.black87;
    final textSecondary = isDark ? Colors.white70 : Colors.black54;
    final iconMuted = isDark ? Colors.white54 : Colors.black45;

    return InkWell(
      onTap: () => _openEditMood(entry),
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: cardBg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: borderColor),
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: moodColor,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                MoodStyle.iconFor(entry.moodType),
                color: const Color(0xFF1F2328),
                size: 26,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    entry.moodType.label,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: textPrimary,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    _formatTimeAndNote(entry),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12.5,
                      color: textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            PopupMenuButton<String>(
              icon: Icon(
                Icons.more_vert,
                color: iconMuted,
                size: 20,
              ),
              onSelected: (value) {
                if (value == 'edit') {
                  _openEditMood(entry);
                } else if (value == 'delete') {
                  _confirmDelete(entry);
                }
              },
              itemBuilder: (context) => const [
                PopupMenuItem(
                  value: 'edit',
                  child: Text('Edit'),
                ),
                PopupMenuItem(
                  value: 'delete',
                  child: Text(
                    'Hapus',
                    style: TextStyle(color: Colors.red),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}