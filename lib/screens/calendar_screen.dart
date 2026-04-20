import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../config/app_theme.dart';
import '../database/database_helper.dart';
import '../models/agenda_model.dart';
import '../models/task_model.dart';
import '../services/notification_service.dart';
import '../widgets/mini_calendar.dart';
import '../widgets/section_header.dart';
import '../widgets/agenda_card.dart';

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  final _db = DatabaseHelper.instance;
  final _notif = NotificationService.instance;
  DateTime _currentMonth = DateTime(DateTime.now().year, DateTime.now().month);
  DateTime _selectedDate = DateTime.now();
  Set<int> _eventDays = {};
  List<Task> _selectedDateTasks = [];
  List<Agenda> _selectedDateAgendas = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    await _loadEventDays();
    await _loadSelectedDateData();
    if (mounted) {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _loadEventDays() async {
    final agendaDates = await _db.getAgendaDatesInMonth(
      _currentMonth.year,
      _currentMonth.month,
    );
    if (mounted) {
      setState(() {
        _eventDays =
            agendaDates.map((d) => int.parse(d.split('-').last)).toSet();
      });
    }
  }

  Future<void> _loadSelectedDateData() async {
    final dateStr = DateFormat('yyyy-MM-dd').format(_selectedDate);
    final tasks = await _db.getTasksByDate(dateStr);
    final agendas = await _db.getAgendasByDate(dateStr);
    if (mounted) {
      setState(() {
        _selectedDateTasks = tasks;
        _selectedDateAgendas = agendas;
      });
    }
  }

  /// Schedule alarm for an agenda
  Future<void> _scheduleAlarm(int agendaId, String title, String? description,
      String date, String time, [String sound = 'default']) async {
    try {
      // Parse date and time
      final parts = time.split(':');
      if (parts.length != 2) return;
      final hour = int.parse(parts[0]);
      final minute = int.parse(parts[1]);
      final dateParts = date.split('-');
      final scheduledDate = DateTime(
        int.parse(dateParts[0]),
        int.parse(dateParts[1]),
        int.parse(dateParts[2]),
        hour,
        minute,
      );

      await _notif.scheduleAgendaAlarm(
        id: agendaId,
        title: title,
        body: description ?? 'Waktunya untuk: $title',
        scheduledDate: scheduledDate,
        sound: sound,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.alarm_on_rounded, color: Colors.white, size: 18),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Alarm diset untuk $time',
                    style: const TextStyle(color: Colors.white),
                  ),
                ),
              ],
            ),
            backgroundColor: AppColors.primary,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
            duration: const Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      debugPrint('Error scheduling alarm: $e');
    }
  }

  void _showAddAgendaDialog() {
    final titleController = TextEditingController();
    final descController = TextEditingController();
    TimeOfDay? selectedTime;
    int selectedColor = 0xFF2E6BC6;
    String selectedSound = 'default';

    final colorOptions = [
      0xFF2E6BC6,
      0xFFE8732A,
      0xFF2ECC71,
      0xFF8E44AD,
      0xFFE74C3C,
    ];

    final soundOptions = [
      {'key': 'default', 'label': 'Default', 'icon': Icons.notifications_rounded},
      {'key': 'alarm_gentle', 'label': 'Lembut', 'icon': Icons.music_note_rounded},
      {'key': 'alarm_classic', 'label': 'Klasik', 'icon': Icons.alarm_rounded},
      {'key': 'alarm_urgent', 'label': 'Mendesak', 'icon': Icons.priority_high_rounded},
      {'key': 'alarm_chime', 'label': 'Bel', 'icon': Icons.doorbell_rounded},
    ];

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
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(ctx).size.height * 0.88,
          ),
          decoration: const BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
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
                Text('Tambah Agenda', style: AppTextStyles.heading2),
                const SizedBox(height: 6),
                Text(
                  DateFormat('d MMMM yyyy', 'id').format(_selectedDate),
                  style: AppTextStyles.bodyMedium,
                ),
                const SizedBox(height: 20),
                TextField(
                  controller: titleController,
                  decoration: const InputDecoration(
                    hintText: 'Judul agenda',
                    prefixIcon: Icon(Icons.event_rounded),
                  ),
                  textCapitalization: TextCapitalization.sentences,
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: descController,
                  decoration: const InputDecoration(
                    hintText: 'Deskripsi (opsional)',
                    prefixIcon: Icon(Icons.notes_rounded),
                  ),
                  textCapitalization: TextCapitalization.sentences,
                ),
                const SizedBox(height: 12),

                // Time picker button
                GestureDetector(
                  onTap: () async {
                    final picked = await showTimePicker(
                      context: ctx,
                      initialTime: TimeOfDay.now(),
                      builder: (context, child) {
                        return Theme(
                          data: Theme.of(context).copyWith(
                            colorScheme: ColorScheme.light(
                              primary: AppColors.primary,
                              onSurface: AppColors.textPrimary,
                            ),
                          ),
                          child: child!,
                        );
                      },
                    );
                    if (picked != null) {
                      setModalState(() => selectedTime = picked);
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
                        color: selectedTime != null
                            ? AppColors.primary
                            : AppColors.divider,
                        width: selectedTime != null ? 2 : 1,
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.access_time_rounded,
                          color: selectedTime != null
                              ? AppColors.primary
                              : AppColors.textTertiary,
                          size: 22,
                        ),
                        const SizedBox(width: 12),
                        Text(
                          selectedTime != null
                              ? '${selectedTime!.hour.toString().padLeft(2, '0')}:${selectedTime!.minute.toString().padLeft(2, '0')}'
                              : 'Pilih waktu alarm',
                          style: AppTextStyles.bodyLarge.copyWith(
                            color: selectedTime != null
                                ? AppColors.textPrimary
                                : AppColors.textTertiary,
                          ),
                        ),
                        const Spacer(),
                        if (selectedTime != null)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.primarySurface,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.alarm_rounded,
                                  size: 14,
                                  color: AppColors.primary,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  'Alarm aktif',
                                  style: AppTextStyles.bodySmall.copyWith(
                                    color: AppColors.primary,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 10,
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                ),

                // Alarm sound selector (only visible when time is set)
                if (selectedTime != null) ...[
                  const SizedBox(height: 14),
                  Text(
                    'Bunyi Alarm 🔔',
                    style: AppTextStyles.bodyMedium.copyWith(
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    height: 44,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: soundOptions.length,
                      itemBuilder: (context, index) {
                        final sound = soundOptions[index];
                        final isSelected = selectedSound == sound['key'];
                        return GestureDetector(
                          onTap: () => setModalState(
                              () => selectedSound = sound['key'] as String),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            margin: const EdgeInsets.only(right: 8),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 14, vertical: 8),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? AppColors.primary
                                  : AppColors.primarySurface,
                              borderRadius: BorderRadius.circular(22),
                              border: Border.all(
                                color: isSelected
                                    ? AppColors.primary
                                    : AppColors.divider,
                                width: 1.5,
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  sound['icon'] as IconData,
                                  size: 16,
                                  color: isSelected
                                      ? Colors.white
                                      : AppColors.primary,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  sound['label'] as String,
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: isSelected
                                        ? Colors.white
                                        : AppColors.primary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
                const SizedBox(height: 14),

                // Color picker
                Text('Warna Agenda', style: AppTextStyles.bodyMedium),
                const SizedBox(height: 8),
                Row(
                  children: colorOptions.map((c) {
                    final isSelected = c == selectedColor;
                    return Padding(
                      padding: const EdgeInsets.only(right: 10),
                      child: GestureDetector(
                        onTap: () => setModalState(() => selectedColor = c),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: Color(c),
                            shape: BoxShape.circle,
                            border: isSelected
                                ? Border.all(color: Colors.white, width: 3)
                                : null,
                            boxShadow: isSelected
                                ? [
                                    BoxShadow(
                                      color: Color(c).withOpacity(0.5),
                                      blurRadius: 8,
                                      spreadRadius: 2,
                                    ),
                                  ]
                                : null,
                          ),
                          child: isSelected
                              ? const Icon(
                                  Icons.check,
                                  color: Colors.white,
                                  size: 18,
                                )
                              : null,
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: () async {
                      if (titleController.text.trim().isEmpty) return;

                      final dateStr =
                          DateFormat('yyyy-MM-dd').format(_selectedDate);
                      final timeStr = selectedTime != null
                          ? '${selectedTime!.hour.toString().padLeft(2, '0')}:${selectedTime!.minute.toString().padLeft(2, '0')}'
                          : null;

                      // Insert agenda to DB
                      final agendaId = await _db.insertAgenda(Agenda(
                        title: titleController.text.trim(),
                        description: descController.text.trim().isEmpty
                            ? null
                            : descController.text.trim(),
                        date: dateStr,
                        time: timeStr,
                        color: selectedColor,
                      ));

                      // Schedule alarm if time is set
                      if (timeStr != null && agendaId > 0) {
                        await _scheduleAlarm(
                          agendaId,
                          titleController.text.trim(),
                          descController.text.trim().isEmpty
                              ? null
                              : descController.text.trim(),
                          dateStr,
                          timeStr,
                          selectedSound,
                        );
                      }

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
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        if (selectedTime != null) ...[
                          const Icon(Icons.alarm_rounded, size: 18),
                          const SizedBox(width: 8),
                        ],
                        Text(
                          selectedTime != null
                              ? 'Simpan dengan Alarm'
                              : 'Simpan',
                          style: AppTextStyles.button,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddAgendaDialog,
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
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.only(
                        left: 20,
                        right: 20,
                        top: MediaQuery.of(context).padding.top + 20,
                        bottom: 16,
                      ),
                      child: Text('Kalender', style: AppTextStyles.heading1),
                    ),
                  ),

                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: MiniCalendar(
                        currentMonth: _currentMonth,
                        selectedDate: _selectedDate,
                        eventDays: _eventDays,
                        onDateSelected: (date) {
                          setState(() => _selectedDate = date);
                          _loadSelectedDateData();
                        },
                        onPreviousMonth: () {
                          setState(() {
                            _currentMonth = DateTime(
                              _currentMonth.year,
                              _currentMonth.month - 1,
                            );
                          });
                          _loadEventDays();
                        },
                        onNextMonth: () {
                          setState(() {
                            _currentMonth = DateTime(
                              _currentMonth.year,
                              _currentMonth.month + 1,
                            );
                          });
                          _loadEventDays();
                        },
                      ),
                    ),
                  ),

                  const SliverToBoxAdapter(child: SizedBox(height: 24)),

                  // Catatan Hari Ini
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: SectionHeader(
                        title: 'Catatan Hari Ini',
                        icon: Icons.sticky_note_2_rounded,
                        accentColor: AppColors.accent,
                      ),
                    ),
                  ),
                  SliverPadding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    sliver: _selectedDateTasks.isEmpty
                        ? SliverToBoxAdapter(
                            child: Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: AppColors.surface,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Center(
                                child: Text(
                                  'Tidak ada catatan untuk tanggal ini',
                                  style: AppTextStyles.bodyMedium,
                                ),
                              ),
                            ),
                          )
                        : SliverList(
                            delegate: SliverChildBuilderDelegate(
                              (context, index) {
                                final task = _selectedDateTasks[index];
                                return Container(
                                  margin: const EdgeInsets.only(bottom: 8),
                                  padding: const EdgeInsets.all(14),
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
                                              : AppColors.primary,
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              task.title,
                                              style: AppTextStyles.bodyLarge
                                                  .copyWith(
                                                fontSize: 13,
                                                fontWeight: FontWeight.w500,
                                              ),
                                            ),
                                            if (task.subtitle != null)
                                              Text(
                                                task.subtitle!,
                                                style: AppTextStyles.bodySmall,
                                              ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              },
                              childCount: _selectedDateTasks.length,
                            ),
                          ),
                  ),

                  const SliverToBoxAdapter(child: SizedBox(height: 24)),

                  // Fokus Agenda
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: SectionHeader(
                        title: 'Fokus Agenda',
                        icon: Icons.calendar_today_rounded,
                        accentColor: AppColors.primary,
                      ),
                    ),
                  ),
                  SliverPadding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    sliver: _selectedDateAgendas.isEmpty
                        ? SliverToBoxAdapter(
                            child: Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: AppColors.surface,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Center(
                                child: Text(
                                  'Tidak ada agenda untuk tanggal ini',
                                  style: AppTextStyles.bodyMedium,
                                ),
                              ),
                            ),
                          )
                        : SliverList(
                            delegate: SliverChildBuilderDelegate(
                              (context, index) {
                                final agenda = _selectedDateAgendas[index];
                                return Dismissible(
                                  key: ValueKey(agenda.id),
                                  direction: DismissDirection.endToStart,
                                  onDismissed: (_) async {
                                    // Cancel alarm when deleting agenda
                                    await _notif.cancelAlarm(agenda.id!);
                                    await _db.deleteAgenda(agenda.id!);
                                    _loadData();
                                  },
                                  background: Container(
                                    alignment: Alignment.centerRight,
                                    padding: const EdgeInsets.only(right: 16),
                                    margin: const EdgeInsets.only(bottom: 10),
                                    decoration: BoxDecoration(
                                      color: AppColors.error.withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Icon(
                                      Icons.delete_outline_rounded,
                                      color: AppColors.error,
                                    ),
                                  ),
                                  child: AgendaCard(
                                    title: agenda.title,
                                    description: agenda.description,
                                    time: agenda.time,
                                    sideColor: Color(agenda.color),
                                  ),
                                );
                              },
                              childCount: _selectedDateAgendas.length,
                            ),
                          ),
                  ),

                  const SliverToBoxAdapter(child: SizedBox(height: 100)),
                ],
              ),
            ),
    );
  }
}
