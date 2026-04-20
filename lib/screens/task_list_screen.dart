import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../config/app_theme.dart';
import '../database/database_helper.dart';
import '../models/task_model.dart';
import '../widgets/task_tile.dart';
import '../widgets/section_header.dart';
import '../widgets/upcoming_plan_card.dart';
import 'all_upcoming_screen.dart';

class TaskListScreen extends StatefulWidget {
  const TaskListScreen({super.key});

  @override
  State<TaskListScreen> createState() => _TaskListScreenState();
}

class _TaskListScreenState extends State<TaskListScreen> {
  final _db = DatabaseHelper.instance;
  List<Task> _pagiTasks = [];
  List<Task> _malamTasks = [];
  List<Task> _upcomingTasks = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final today = DateFormat('yyyy-MM-dd').format(DateTime.now());
    final pagi = await _db.getTasksByDateAndCategory(today, 'pagi_siang');
    final malam = await _db.getTasksByDateAndCategory(today, 'malam');
    final upcoming = await _db.getUpcomingTasks(today);

    if (mounted) {
      setState(() {
        _pagiTasks = pagi;
        _malamTasks = malam;
        _upcomingTasks = upcoming;
        _isLoading = false;
      });
    }
  }

  Future<void> _toggleTask(Task task) async {
    await _db.toggleTask(task.id!, !task.isCompleted);
    _loadData();
  }

  Future<void> _deleteTask(Task task) async {
    await _db.deleteTask(task.id!);
    _loadData();
  }

  void _showAddTaskDialog() {
    final titleController = TextEditingController();
    final subtitleController = TextEditingController();
    String category = 'pagi_siang';
    DateTime selectedDate = DateTime.now();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Container(
          padding: EdgeInsets.only(
            left: 24,
            right: 24,
            top: 24,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
          ),
          decoration: const BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Handle bar
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.divider,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Text('Tambah Tugas Baru', style: AppTextStyles.heading2),
              const SizedBox(height: 20),
              TextField(
                controller: titleController,
                decoration: const InputDecoration(
                  hintText: 'Judul tugas',
                  prefixIcon: Icon(Icons.task_alt_rounded),
                ),
                textCapitalization: TextCapitalization.sentences,
              ),
              const SizedBox(height: 12),
              TextField(
                controller: subtitleController,
                decoration: const InputDecoration(
                  hintText: 'Deskripsi (opsional)',
                  prefixIcon: Icon(Icons.notes_rounded),
                ),
                textCapitalization: TextCapitalization.sentences,
              ),
              const SizedBox(height: 12),
              // Date selector
              GestureDetector(
                onTap: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: selectedDate,
                    firstDate: DateTime(2000),
                    lastDate: DateTime(2101),
                    builder: (context, child) {
                      return Theme(
                        data: Theme.of(context).copyWith(
                          colorScheme: ColorScheme.light(
                            primary: AppColors.primary,
                            onPrimary: Colors.white,
                            onSurface: AppColors.textPrimary,
                          ),
                        ),
                        child: child!,
                      );
                    },
                  );
                  if (picked != null) {
                    setModalState(() => selectedDate = picked);
                  }
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: AppColors.divider,
                      width: 1,
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.calendar_today_rounded,
                        color: AppColors.textTertiary,
                        size: 22,
                      ),
                      const SizedBox(width: 12),
                      Text(
                        DateFormat('EEEE, d MMMM yyyy', 'id').format(selectedDate),
                        style: AppTextStyles.bodyLarge.copyWith(
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              // Category selector
              Row(
                children: [
                  Expanded(
                    child: _CategoryChip(
                      label: 'Pagi & Siang',
                      icon: Icons.wb_sunny_rounded,
                      isSelected: category == 'pagi_siang',
                      onTap: () => setModalState(() => category = 'pagi_siang'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _CategoryChip(
                      label: 'Malam',
                      icon: Icons.nightlight_round,
                      isSelected: category == 'malam',
                      onTap: () => setModalState(() => category = 'malam'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: () async {
                    if (titleController.text.trim().isEmpty) return;
                    final dateStr = DateFormat('yyyy-MM-dd').format(selectedDate);
                    await _db.insertTask(Task(
                      title: titleController.text.trim(),
                      subtitle: subtitleController.text.trim().isEmpty
                          ? null
                          : subtitleController.text.trim(),
                      category: category,
                      date: dateStr,
                    ));
                    if (ctx.mounted) Navigator.pop(ctx);
                    _loadData();
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    elevation: 0,
                  ),
                  child: Text('Simpan', style: AppTextStyles.button),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final today = DateTime.now();
    final dayFormat = DateFormat('EEEE, d MMMM yyyy', 'id');

    return Scaffold(
      backgroundColor: AppColors.background,
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddTaskDialog,
        child: const Icon(Icons.add_rounded, size: 28),
      ),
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
                    child: Padding(
                      padding: EdgeInsets.only(
                        left: 20,
                        right: 20,
                        top: MediaQuery.of(context).padding.top + 20,
                        bottom: 8,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.accentLight,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              'Semangatt Gaiss 🔥',
                              style: AppTextStyles.labelBold,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text('Fokus Hari Ini', style: AppTextStyles.heading1),
                          const SizedBox(height: 4),
                          Text(
                            dayFormat.format(today),
                            style: AppTextStyles.bodyMedium,
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SliverToBoxAdapter(child: SizedBox(height: 20)),

                  // Pagi & Siang section
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: SectionHeader(
                        title: 'Pagi & Siang',
                        icon: Icons.wb_sunny_rounded,
                        accentColor: AppColors.accent,
                      ),
                    ),
                  ),
                  SliverPadding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    sliver: _pagiTasks.isEmpty
                        ? SliverToBoxAdapter(
                            child: _EmptyState(message: 'Belum ada tugas pagi'),
                          )
                        : SliverList(
                            delegate: SliverChildBuilderDelegate(
                              (context, index) {
                                final task = _pagiTasks[index];
                                return TaskTile(
                                  title: task.title,
                                  subtitle: task.subtitle,
                                  isCompleted: task.isCompleted,
                                  onToggle: (_) => _toggleTask(task),
                                  onDismissed: () => _deleteTask(task),
                                );
                              },
                              childCount: _pagiTasks.length,
                            ),
                          ),
                  ),

                  const SliverToBoxAdapter(child: SizedBox(height: 20)),

                  // Malam section
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: SectionHeader(
                        title: 'Malam',
                        icon: Icons.nightlight_round,
                        accentColor: AppColors.primaryDark,
                      ),
                    ),
                  ),
                  SliverPadding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    sliver: _malamTasks.isEmpty
                        ? SliverToBoxAdapter(
                            child: _EmptyState(message: 'Belum ada tugas malam'),
                          )
                        : SliverList(
                            delegate: SliverChildBuilderDelegate(
                              (context, index) {
                                final task = _malamTasks[index];
                                return TaskTile(
                                  title: task.title,
                                  subtitle: task.subtitle,
                                  isCompleted: task.isCompleted,
                                  onToggle: (_) => _toggleTask(task),
                                  onDismissed: () => _deleteTask(task),
                                );
                              },
                              childCount: _malamTasks.length,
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
                                'Belum ada rencana mendatang',
                                style: AppTextStyles.bodyMedium,
                              ),
                            )
                          : ListView.builder(
                              scrollDirection: Axis.horizontal,
                              padding: const EdgeInsets.symmetric(horizontal: 20),
                              itemCount: _upcomingTasks.length,
                              itemBuilder: (context, index) {
                                final task = _upcomingTasks[index];
                                final colors = [
                                  AppColors.primary,
                                  AppColors.accent,
                                  AppColors.categoryGreen,
                                  AppColors.categoryPurple,
                                ];
                                final icons = [
                                  Icons.event_note_rounded,
                                  Icons.library_books_rounded,
                                  Icons.school_rounded,
                                  Icons.star_rounded,
                                ];
                                return UpcomingPlanCard(
                                  title: task.title,
                                  subtitle: task.subtitle,
                                  date: _formatShortDate(task.date),
                                  color: colors[index % colors.length],
                                  icon: icons[index % icons.length],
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

class _CategoryChip extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  const _CategoryChip({
    required this.label,
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primarySurface : AppColors.background,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isSelected ? AppColors.primary : AppColors.divider,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 18,
              color: isSelected ? AppColors.primary : AppColors.textTertiary,
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: AppTextStyles.bodySmall.copyWith(
                color: isSelected ? AppColors.primary : AppColors.textSecondary,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final String message;
  const _EmptyState({required this.message});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.divider, width: 1),
      ),
      child: Center(
        child: Text(message, style: AppTextStyles.bodyMedium),
      ),
    );
  }
}
