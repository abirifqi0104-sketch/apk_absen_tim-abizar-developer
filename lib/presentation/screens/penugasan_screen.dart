import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/date_helper.dart';
import '../../data/models/task_models.dart';
import '../../data/services/attendance_api_service.dart';
import '../../providers/app_provider.dart';
import '../widgets/shimmer_widgets.dart';

class PenugasanScreen extends StatelessWidget {
  const PenugasanScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();

    if (provider.isLoadingTasks && provider.tasksBoard == null) {
      return const KanbanShimmer();
    }

    if (provider.tasksBoard == null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.assignment_late_outlined,
                size: 48,
                color: AppColors.textMuted,
              ),
              const SizedBox(height: 12),
              Text(
                provider.tasksError ?? 'Gagal memuat daftar penugasan.',
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppColors.textSecondary),
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: () => provider.loadTasks(),
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('Muat Ulang'),
              ),
            ],
          ),
        ),
      );
    }

    final board = provider.tasksBoard!;
    final showProjectSubtitle = board.projects.length > 1;
    final screenWidth = MediaQuery.of(context).size.width;
    final columnWidth = (screenWidth * 0.78).clamp(270.0, 340.0);

    return Column(
      children: [
        if (provider.selectedProjectId != null)
          Container(
            width: double.infinity,
            margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.hariKerjaBg,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.filter_alt_outlined,
                  size: 16,
                  color: AppColors.primary,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Proyek: ${board.projects.where((p) => p.id == provider.selectedProjectId).map((p) => p.namaProyek).firstOrNull ?? 'Terpilih'}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primary,
                    ),
                  ),
                ),
                GestureDetector(
                  onTap: () => provider.loadTasks(projectId: ''),
                  child: const Icon(
                    Icons.close_rounded,
                    size: 18,
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),
          ),
        Expanded(
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 108),
            children: [
              _KanbanColumn(
                title: 'TODO',
                columnKey: 'todo',
                width: columnWidth,
                cards: board.todo,
                showProjectSubtitle: showProjectSubtitle,
                onRefresh: () => provider.loadTasks(),
                onMenuAction: () => _showColumnMenu(context, board.projects),
                onAddTask: () =>
                    _showAddTaskSheet(context, 'todo', board.projects),
                onCardTap: (card) => _showTaskDetailSheet(context, card),
              ),
              const SizedBox(width: 14),
              _KanbanColumn(
                title: 'DOING',
                columnKey: 'doing',
                width: columnWidth,
                cards: board.doing,
                showProjectSubtitle: showProjectSubtitle,
                onRefresh: () => provider.loadTasks(),
                onMenuAction: () => _showColumnMenu(context, board.projects),
                onAddTask: () =>
                    _showAddTaskSheet(context, 'doing', board.projects),
                onCardTap: (card) => _showTaskDetailSheet(context, card),
              ),
              const SizedBox(width: 14),
              _KanbanColumn(
                title: 'DONE',
                columnKey: 'done',
                width: columnWidth,
                cards: board.done,
                showProjectSubtitle: showProjectSubtitle,
                onRefresh: () => provider.loadTasks(),
                onMenuAction: () => _showColumnMenu(context, board.projects),
                onAddTask: () =>
                    _showAddTaskSheet(context, 'done', board.projects),
                onCardTap: (card) => _showTaskDetailSheet(context, card),
              ),
            ],
          ),
        ),
      ],
    );
  }

  void _showColumnMenu(BuildContext context, List<ProjectModel> projects) {
    final provider = context.read<AppProvider>();
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              const SizedBox(height: 12),
              ListTile(
                leading: const Icon(Icons.refresh_rounded),
                title: const Text('Refresh Papan Penugasan'),
                onTap: () {
                  Navigator.pop(ctx);
                  provider.loadTasks();
                },
              ),
              if (projects.isNotEmpty) ...[
                const Divider(),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Filter Proyek',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                ),
                ListTile(
                  leading: Icon(
                    provider.selectedProjectId == null
                        ? Icons.radio_button_checked
                        : Icons.radio_button_off,
                    color: AppColors.primary,
                  ),
                  title: const Text('Semua Proyek'),
                  onTap: () {
                    Navigator.pop(ctx);
                    provider.loadTasks(projectId: '');
                  },
                ),
                ...projects.map(
                  (p) => ListTile(
                    leading: Icon(
                      provider.selectedProjectId == p.id
                          ? Icons.radio_button_checked
                          : Icons.radio_button_off,
                      color: AppColors.primary,
                    ),
                    title: Text(p.namaProyek),
                    subtitle: p.statusPengerjaan.isNotEmpty
                        ? Text(p.statusPengerjaan)
                        : null,
                    onTap: () {
                      Navigator.pop(ctx);
                      provider.loadTasks(projectId: p.id);
                    },
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  void _showAddTaskSheet(
    BuildContext context,
    String column,
    List<ProjectModel> projects,
  ) {
    final provider = context.read<AppProvider>();
    final titleCtrl = TextEditingController();
    final noteCtrl = TextEditingController();
    String priority = 'Medium';
    final hasMatchingProject = projects.any(
      (p) => p.id == provider.selectedProjectId,
    );
    String? selectedProject = hasMatchingProject
        ? provider.selectedProjectId
        : (projects.isNotEmpty ? projects.first.id : null);
    DateTime? dueDate;
    bool isSaving = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            18,
            20,
            MediaQuery.of(ctx).viewInsets.bottom + 24,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Tambah Tugas (${column.toUpperCase()})',
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 16),
                if (projects.isNotEmpty) ...[
                  DropdownButtonFormField<String>(
                    initialValue: selectedProject,
                    decoration: const InputDecoration(labelText: 'Proyek'),
                    items: projects
                        .map(
                          (p) => DropdownMenuItem(
                            value: p.id,
                            child: Text(
                              p.namaProyek,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        )
                        .toList(),
                    onChanged: (v) => setModalState(() => selectedProject = v),
                  ),
                  const SizedBox(height: 12),
                ],
                TextField(
                  controller: titleCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Judul Tugas',
                    hintText: 'Mis. Selesaikan fitur login',
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: noteCtrl,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Catatan (opsional)',
                    hintText: 'Detail pekerjaan...',
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        initialValue: priority,
                        decoration:
                            const InputDecoration(labelText: 'Prioritas'),
                        items: const [
                          DropdownMenuItem(value: 'High', child: Text('High')),
                          DropdownMenuItem(
                              value: 'Medium', child: Text('Medium')),
                          DropdownMenuItem(value: 'Low', child: Text('Low')),
                        ],
                        onChanged: (v) {
                          if (v != null) setModalState(() => priority = v);
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: InkWell(
                        onTap: () async {
                          final picked = await showDatePicker(
                            context: ctx,
                            initialDate: dueDate ?? DateTime.now(),
                            firstDate: DateTime(2024),
                            lastDate: DateTime(2030),
                          );
                          if (picked != null) {
                            setModalState(() => dueDate = picked);
                          }
                        },
                        child: InputDecorator(
                          decoration:
                              const InputDecoration(labelText: 'Tenggat'),
                          child: Text(
                            dueDate == null
                                ? 'Pilih tanggal'
                                : DateHelper.formatShortDate(
                                    DateHelper.formatIsoDate(dueDate!),
                                  ),
                            style: TextStyle(
                              fontSize: 13.5,
                              color: dueDate == null
                                  ? AppColors.textMuted
                                  : AppColors.textPrimary,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                SizedBox(
                  height: 48,
                  child: ElevatedButton(
                    onPressed: isSaving
                        ? null
                        : () async {
                            if (titleCtrl.text.trim().isEmpty) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Judul tugas wajib diisi.'),
                                ),
                              );
                              return;
                            }
                            setModalState(() => isSaving = true);
                            try {
                              await provider.createTask(
                                projectId: selectedProject,
                                judul: titleCtrl.text.trim(),
                                catatan: noteCtrl.text.trim(),
                                column: column,
                                priority: priority,
                                dueDate: dueDate != null
                                    ? DateHelper.formatIsoDate(dueDate!)
                                    : null,
                              );
                              if (ctx.mounted) Navigator.pop(ctx);
                            } on ApiException catch (e) {
                              setModalState(() => isSaving = false);
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text(e.message)),
                                );
                              }
                            } catch (_) {
                              setModalState(() => isSaving = false);
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                      'Gagal menyimpan tugas. Periksa koneksi Anda.',
                                    ),
                                  ),
                                );
                              }
                            }
                          },
                    child: isSaving
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.2,
                              color: Colors.white,
                            ),
                          )
                        : const Text('Simpan Tugas'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ).whenComplete(() {
      titleCtrl.dispose();
      noteCtrl.dispose();
    });
  }

  String _normalizePriority(String raw) {
    switch (raw.trim().toLowerCase()) {
      case 'high':
      case 'tinggi':
        return 'High';
      case 'low':
      case 'rendah':
        return 'Low';
      default:
        return 'Medium';
    }
  }

  String _normalizeColumn(String raw) {
    switch (raw.trim().toLowerCase()) {
      case 'doing':
        return 'doing';
      case 'done':
        return 'done';
      default:
        return 'todo';
    }
  }

  void _showTaskDetailSheet(BuildContext context, TaskCardModel card) {
    final provider = context.read<AppProvider>();
    String selectedColumn = _normalizeColumn(card.column);
    String selectedPriority = _normalizePriority(card.priorityLabel);
    DateTime? selectedDue =
        card.dueDate != null ? DateTime.tryParse(card.dueDate!) : null;
    final checklist = List<ChecklistItemModel>.from(card.checklist);
    bool isSaving = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.72,
          minChildSize: 0.45,
          maxChildSize: 0.92,
          builder: (_, scrollCtrl) => Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Expanded(
                  child: ListView(
                    controller: scrollCtrl,
                    children: [
                      if (card.projectName.isNotEmpty)
                        Text(
                          card.projectName,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: AppColors.primary,
                          ),
                        ),
                      const SizedBox(height: 4),
                      Text(
                        card.judul,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      if (card.catatan.trim().isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Text(
                          card.catatan,
                          style: const TextStyle(
                            fontSize: 13.5,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                      const SizedBox(height: 18),
                      const Text(
                        'Status Kolom',
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 8),
                      SegmentedButton<String>(
                        segments: const [
                          ButtonSegment(value: 'todo', label: Text('TODO')),
                          ButtonSegment(value: 'doing', label: Text('DOING')),
                          ButtonSegment(value: 'done', label: Text('DONE')),
                        ],
                        selected: {selectedColumn},
                        onSelectionChanged: (v) {
                          setModalState(() => selectedColumn = v.first);
                        },
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: DropdownButtonFormField<String>(
                              initialValue: selectedPriority,
                              decoration:
                                  const InputDecoration(labelText: 'Prioritas'),
                              items: const [
                                DropdownMenuItem(
                                    value: 'High', child: Text('High')),
                                DropdownMenuItem(
                                    value: 'Medium', child: Text('Medium')),
                                DropdownMenuItem(
                                    value: 'Low', child: Text('Low')),
                              ],
                              onChanged: (v) {
                                if (v != null) {
                                  setModalState(() => selectedPriority = v);
                                }
                              },
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: InkWell(
                              onTap: () async {
                                final picked = await showDatePicker(
                                  context: ctx,
                                  initialDate: selectedDue ?? DateTime.now(),
                                  firstDate: DateTime(2024),
                                  lastDate: DateTime(2030),
                                );
                                if (picked != null) {
                                  setModalState(() => selectedDue = picked);
                                }
                              },
                              child: InputDecorator(
                                decoration:
                                    const InputDecoration(labelText: 'Tenggat'),
                                child: Text(
                                  selectedDue == null
                                      ? 'Tanpa tenggat'
                                      : DateHelper.formatShortDate(
                                          DateHelper.formatIsoDate(
                                              selectedDue!),
                                        ),
                                  style: const TextStyle(fontSize: 13.5),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      if (checklist.isNotEmpty) ...[
                        const SizedBox(height: 20),
                        Text(
                          'Checklist (${checklist.where((c) => c.done).length}/${checklist.length})',
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 6),
                        ...checklist.asMap().entries.map((entry) {
                          final idx = entry.key;
                          final item = entry.value;
                          return CheckboxListTile(
                            contentPadding: EdgeInsets.zero,
                            controlAffinity: ListTileControlAffinity.leading,
                            activeColor: AppColors.primary,
                            value: item.done,
                            title: Text(
                              item.text,
                              style: TextStyle(
                                fontSize: 13.5,
                                decoration: item.done
                                    ? TextDecoration.lineThrough
                                    : null,
                                color: item.done
                                    ? AppColors.textMuted
                                    : AppColors.textPrimary,
                              ),
                            ),
                            onChanged: (checked) {
                              setModalState(() {
                                checklist[idx] =
                                    item.copyWith(done: checked ?? false);
                              });
                            },
                          );
                        }),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 48,
                  child: ElevatedButton(
                    onPressed: isSaving
                        ? null
                        : () async {
                            setModalState(() => isSaving = true);
                            try {
                              await provider.updateTask(
                                cardId: card.id,
                                column: selectedColumn,
                                priority: selectedPriority,
                                dueDate: selectedDue != null
                                    ? DateHelper.formatIsoDate(selectedDue!)
                                    : null,
                                checklist: checklist,
                              );
                              if (ctx.mounted) Navigator.pop(ctx);
                            } on ApiException catch (e) {
                              setModalState(() => isSaving = false);
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text(e.message)),
                                );
                              }
                            } catch (_) {
                              setModalState(() => isSaving = false);
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                      'Gagal menyimpan perubahan. Periksa koneksi Anda.',
                                    ),
                                  ),
                                );
                              }
                            }
                          },
                    child: isSaving
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.2,
                              color: Colors.white,
                            ),
                          )
                        : const Text('Simpan Perubahan'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _KanbanColumn extends StatelessWidget {
  final String title;
  final String columnKey;
  final double width;
  final List<TaskCardModel> cards;
  final bool showProjectSubtitle;
  final Future<void> Function() onRefresh;
  final VoidCallback onMenuAction;
  final VoidCallback onAddTask;
  final ValueChanged<TaskCardModel> onCardTap;

  const _KanbanColumn({
    required this.title,
    required this.columnKey,
    required this.width,
    required this.cards,
    required this.showProjectSubtitle,
    required this.onRefresh,
    required this.onMenuAction,
    required this.onAddTask,
    required this.onCardTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
      decoration: BoxDecoration(
        color: AppColors.kanbanColumnBg,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.4,
                  color: Color(0xFF1F2A44),
                ),
              ),
              const SizedBox(width: 6),
              if (cards.isNotEmpty)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.8),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    '${cards.length}',
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
              const Spacer(),
              InkWell(
                onTap: onMenuAction,
                borderRadius: BorderRadius.circular(8),
                child: const Padding(
                  padding: EdgeInsets.all(4),
                  child: Icon(
                    Icons.more_horiz_rounded,
                    color: Color(0xFF1F2A44),
                    size: 20,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Expanded(
            child: RefreshIndicator(
              color: AppColors.primary,
              onRefresh: onRefresh,
              child: cards.isEmpty
                  ? ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      children: [
                        const SizedBox(height: 120),
                        Center(
                          child: Text(
                            'Belum ada tugas',
                            style: TextStyle(
                              fontSize: 12.5,
                              color: AppColors.textMuted.withValues(alpha: 0.9),
                            ),
                          ),
                        ),
                      ],
                    )
                  : ListView.separated(
                      physics: const AlwaysScrollableScrollPhysics(),
                      itemCount: cards.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 10),
                      itemBuilder: (_, idx) => _TaskCard(
                        card: cards[idx],
                        showProjectSubtitle: showProjectSubtitle,
                        onTap: () => onCardTap(cards[idx]),
                      ),
                    ),
            ),
          ),
          const SizedBox(height: 8),
          InkWell(
            onTap: onAddTask,
            borderRadius: BorderRadius.circular(12),
            child: const Padding(
              padding: EdgeInsets.symmetric(vertical: 8, horizontal: 4),
              child: Row(
                children: [
                  Icon(
                    Icons.add_rounded,
                    size: 20,
                    color: Color(0xFF5A6478),
                  ),
                  SizedBox(width: 8),
                  Text(
                    'Tambah tugas',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF5A6478),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TaskCard extends StatelessWidget {
  final TaskCardModel card;
  final bool showProjectSubtitle;
  final VoidCallback onTap;

  const _TaskCard({
    required this.card,
    required this.showProjectSubtitle,
    required this.onTap,
  });

  (Color, Color) _priorityColors(String label) {
    switch (label.toLowerCase()) {
      case 'high':
      case 'tinggi':
        return (AppColors.priorityHighBg, AppColors.priorityHighFg);
      case 'low':
      case 'rendah':
        return (AppColors.priorityLowBg, AppColors.priorityLowFg);
      default:
        return (AppColors.priorityMediumBg, AppColors.priorityMediumFg);
    }
  }

  @override
  Widget build(BuildContext context) {
    final (pillBg, pillFg) = _priorityColors(card.priorityLabel);
    final memberAvatar =
        card.members.isNotEmpty ? card.members.first.avatarUrl : '';

    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(14),
      elevation: 0,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.03),
                blurRadius: 8,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Priority pill
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: pillBg,
                  borderRadius: BorderRadius.circular(7),
                ),
                child: Text(
                  card.priorityLabel,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: pillFg,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              // Title
              Text(
                card.judul,
                style: const TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              if (showProjectSubtitle && card.projectName.isNotEmpty) ...[
                const SizedBox(height: 3),
                Text(
                  card.projectName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11.5,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
              const SizedBox(height: 12),
              Row(
                children: [
                  const Icon(
                    Icons.access_time_rounded,
                    size: 15,
                    color: AppColors.textSecondary,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      DateHelper.formatRelativeDueDate(card.dueDate),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                  if (card.checklistTotal > 0) ...[
                    Icon(
                      Icons.check_box_outlined,
                      size: 14,
                      color: AppColors.textMuted,
                    ),
                    const SizedBox(width: 3),
                    Text(
                      '${card.checklistDone}/${card.checklistTotal}',
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(width: 8),
                  ],
                  // Circular avatar on bottom right (matching screenshot)
                  Container(
                    width: 26,
                    height: 26,
                    decoration: const BoxDecoration(
                      color: AppColors.primary,
                      shape: BoxShape.circle,
                    ),
                    child: ClipOval(
                      child: memberAvatar.isNotEmpty
                          ? Image.network(
                              memberAvatar,
                              fit: BoxFit.cover,
                              errorBuilder: (_, _, _) => const Icon(
                                Icons.person_rounded,
                                size: 16,
                                color: Colors.white,
                              ),
                            )
                          : const Icon(
                              Icons.person_rounded,
                              size: 16,
                              color: Colors.white,
                            ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
