import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../config/app_theme.dart';
import '../database/database_helper.dart';
import '../models/task_model.dart';
import '../models/snap_model.dart';
import '../widgets/progress_ring.dart';
import '../widgets/section_header.dart';
import '../widgets/upcoming_plan_card.dart';
import '../widgets/snap_card.dart';
import 'all_upcoming_screen.dart';
import 'all_snaps_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final _db = DatabaseHelper.instance;
  int _percentage = 0;
  int _totalTasks = 0;
  int _completedTasks = 0;
  List<Task> _todayTasks = [];
  List<Task> _upcomingTasks = [];
  List<Snap> _recentSnaps = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final today = DateFormat('yyyy-MM-dd').format(DateTime.now());
    final stats = await _db.getCompletionStats(today);
    final todayTasks = await _db.getTasksByDate(today);
    final upcoming = await _db.getUpcomingTasks(today);
    final snaps = await _db.getRecentSnaps(limit: 5);

    if (mounted) {
      setState(() {
        _percentage = stats['percentage'] as int;
        _totalTasks = stats['total'] as int;
        _completedTasks = stats['completed'] as int;
        _todayTasks = todayTasks;
        _upcomingTasks = upcoming;
        _recentSnaps = snaps;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadData,
              color: AppColors.primary,
              child: CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(
                  parent: BouncingScrollPhysics(),
                ),
                slivers: [
                  // Header
                  SliverToBoxAdapter(
                    child: Container(
                      padding: EdgeInsets.only(
                        left: 24,
                        right: 24,
                        top: MediaQuery.of(context).padding.top + 20,
                        bottom: 24,
                      ),
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [Color(0xFF1B2A4A), Color(0xFF2E6BC6)],
                        ),
                        borderRadius: BorderRadius.vertical(
                          bottom: Radius.circular(28),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Selamat Datang',
                            style: AppTextStyles.bodyMedium.copyWith(
                              color: Colors.white.withOpacity(0.7),
                              fontSize: 13,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Hello, Jatong 👋',
                            style: AppTextStyles.heading1.copyWith(
                              color: Colors.white,
                              fontSize: 24,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SliverToBoxAdapter(child: SizedBox(height: 24)),

                  // Momen Terbaru (Snap With You)
                  if (_recentSnaps.isNotEmpty) ...[
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: SectionHeader(
                          title: 'Momen Terbaru',
                          icon: Icons.camera_alt_rounded,
                          accentColor: AppColors.categoryPurple,
                          actionText: 'Lihat Semua',
                          onAction: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const AllSnapsScreen(),
                              ),
                            ).then((_) => _loadData());
                          },
                        ),
                      ),
                    ),
                    SliverToBoxAdapter(
                      child: SizedBox(
                        height: 180,
                        child: ListView.builder(
                          scrollDirection: Axis.horizontal,
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          itemCount: _recentSnaps.length,
                          itemBuilder: (context, index) {
                            final snap = _recentSnaps[index];
                            return SnapCard(
                              imagePath: snap.imagePath,
                              date: snap.date,
                              location: snap.location,
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) =>
                                        const AllSnapsScreen(),
                                  ),
                                ).then((_) => _loadData());
                              },
                            );
                          },
                        ),
                      ),
                    ),
                    const SliverToBoxAdapter(child: SizedBox(height: 24)),
                  ],

                  // Pencapaian Dirimu
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: SectionHeader(
                        title: 'Pencapaian Dirimu',
                        icon: Icons.emoji_events_rounded,
                        accentColor: AppColors.accent,
                      ),
                    ),
                  ),
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Container(
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.cardShadow,
                              blurRadius: 16,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            ProgressRing(
                              percentage: _percentage.toDouble(),
                              size: 110,
                              strokeWidth: 10,
                            ),
                            const SizedBox(width: 24),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Hari ini',
                                    style: AppTextStyles.bodySmall.copyWith(
                                      color: AppColors.textTertiary,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  RichText(
                                    text: TextSpan(
                                      children: [
                                        TextSpan(
                                          text: '$_completedTasks',
                                          style: AppTextStyles.heading1
                                              .copyWith(
                                                color: AppColors.primary,
                                                fontSize: 32,
                                              ),
                                        ),
                                        TextSpan(
                                          text: ' / $_totalTasks',
                                          style: AppTextStyles.heading3
                                              .copyWith(
                                                color: AppColors.textTertiary,
                                              ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'tugas selesai',
                                    style: AppTextStyles.bodySmall,
                                  ),
                                  const SizedBox(height: 8),
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(4),
                                    child: LinearProgressIndicator(
                                      value: _totalTasks > 0
                                          ? _completedTasks / _totalTasks
                                          : 0,
                                      backgroundColor: AppColors.divider,
                                      valueColor: AlwaysStoppedAnimation<Color>(
                                        _percentage >= 75
                                            ? AppColors.success
                                            : _percentage >= 50
                                            ? AppColors.warning
                                            : AppColors.primary,
                                      ),
                                      minHeight: 6,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  const SliverToBoxAdapter(child: SizedBox(height: 24)),

                  // Fokus Hari Ini
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: SectionHeader(
                        title: 'Fokus Hari Ini',
                        icon: Icons.center_focus_strong_rounded,
                        accentColor: AppColors.primary,
                      ),
                    ),
                  ),
                  SliverPadding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    sliver: _todayTasks.isEmpty
                        ? SliverToBoxAdapter(
                            child: Container(
                              padding: const EdgeInsets.all(20),
                              decoration: BoxDecoration(
                                color: AppColors.surface,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Center(
                                child: Text(
                                  'Belum ada tugas hari ini',
                                  style: AppTextStyles.bodyMedium,
                                ),
                              ),
                            ),
                          )
                        : SliverList(
                            delegate: SliverChildBuilderDelegate(
                              (context, index) {
                                final task = _todayTasks[index];
                                return _DashboardTaskItem(task: task);
                              },
                              childCount: _todayTasks.length > 4
                                  ? 4
                                  : _todayTasks.length,
                            ),
                          ),
                  ),

                  const SliverToBoxAdapter(child: SizedBox(height: 24)),

                  // Rencana Mendatang
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: SectionHeader(
                        title: 'Rencana Mendatang',
                        actionText: 'Lihat Semua',
                        onAction: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const AllUpcomingScreen(),
                            ),
                          );
                        },
                        accentColor: AppColors.primary,
                      ),
                    ),
                  ),
                  SliverToBoxAdapter(
                    child: SizedBox(
                      height: 170,
                      child: _upcomingTasks.isEmpty
                          ? Center(
                              child: Text(
                                'Belum ada rencana',
                                style: AppTextStyles.bodyMedium,
                              ),
                            )
                          : ListView.builder(
                              scrollDirection: Axis.horizontal,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20,
                              ),
                              itemCount: _upcomingTasks.length,
                              itemBuilder: (context, index) {
                                final task = _upcomingTasks[index];
                                final colors = [
                                  AppColors.primary,
                                  AppColors.accent,
                                  AppColors.categoryGreen,
                                  AppColors.categoryPurple,
                                ];
                                return UpcomingPlanCard(
                                  title: task.title,
                                  subtitle: task.subtitle,
                                  date: _formatShortDate(task.date),
                                  color: colors[index % colors.length],
                                );
                              },
                            ),
                    ),
                  ),

                  const SliverToBoxAdapter(child: SizedBox(height: 100)),
                ],
              ),
            ),
    );
  }

  String _formatShortDate(String dateStr) {
    try {
      final date = DateTime.parse(dateStr);
      return DateFormat('d MMM', 'id').format(date);
    } catch (_) {
      return dateStr;
    }
  }
}

class _DashboardTaskItem extends StatelessWidget {
  final Task task;
  const _DashboardTaskItem({required this.task});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: AppColors.cardShadow,
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: task.isCompleted
                  ? AppColors.success
                  : AppColors.textTertiary,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              task.title,
              style: AppTextStyles.bodyLarge.copyWith(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                decoration: task.isCompleted
                    ? TextDecoration.lineThrough
                    : TextDecoration.none,
                color: task.isCompleted
                    ? AppColors.textTertiary
                    : AppColors.textPrimary,
              ),
            ),
          ),
          Icon(
            task.category == 'pagi_siang'
                ? Icons.wb_sunny_rounded
                : Icons.nightlight_round,
            size: 16,
            color: task.category == 'pagi_siang'
                ? AppColors.accent
                : AppColors.primaryDark,
          ),
        ],
      ),
    );
  }
}
