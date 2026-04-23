import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/models.dart';
import '../providers/app_provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../utils/theme.dart';
import '../widgets/widgets.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Shared helper — build a themed TextField
// ─────────────────────────────────────────────────────────────────────────────
Widget _field(
  TextEditingController ctrl, {
  required bool isDark,
  String? hint,
  int? maxLines,
  TextInputType? keyboardType,
  TextStyle? style,
}) {
  final tx  = isDark ? AppColors.textDark  : AppColors.textLight;
  final tx3 = isDark ? AppColors.text3Dark : AppColors.text3Light;
  final bg  = isDark ? AppColors.bg2Dark   : AppColors.bg2Light;

  return TextField(
    controller: ctrl,
    maxLines: maxLines,
    minLines: 1,
    keyboardType: keyboardType,
    style: style ?? GoogleFonts.plusJakartaSans(fontSize: 14, color: tx),
    decoration: InputDecoration(
      hintText: hint,
      hintStyle: GoogleFonts.plusJakartaSans(fontSize: 14, color: tx3),
      filled: true,
      fillColor: bg,
    ),
  );
}

// ─────────────────────────────────────────────────────────────────────────────
// ADD PROJECT
// ─────────────────────────────────────────────────────────────────────────────
class AddProjectSheet extends StatefulWidget {
  const AddProjectSheet({super.key});
  @override State<AddProjectSheet> createState() => _AddProjectSheetState();
}

class _AddProjectSheetState extends State<AddProjectSheet> {
  final _name = TextEditingController();
  final _desc = TextEditingController();
  String? _start, _end;

  @override
  void dispose() { _name.dispose(); _desc.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final tx = isDark ? AppColors.textDark : AppColors.textLight;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        const SheetHandle(),
        Text('📌 Project Baru', style: GoogleFonts.spaceGrotesk(fontSize: 17, fontWeight: FontWeight.w700, color: tx)),
        const SizedBox(height: 16),
        const SectionLabel('Nama Project *'),
        _field(_name, isDark: isDark, hint: 'Nama project...'),
        const SizedBox(height: 12),
        const SectionLabel('Deskripsi'),
        _field(_desc, isDark: isDark, hint: 'Deskripsi singkat...', maxLines: 3),
        const SizedBox(height: 12),
        Row(children: [
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const SectionLabel('Mulai'),
            _DatePicker(value: _start, onPick: (d) => setState(() => _start = d)),
          ])),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const SectionLabel('Target Selesai'),
            _DatePicker(value: _end, onPick: (d) => setState(() => _end = d)),
          ])),
        ]),
        const SizedBox(height: 20),
        Row(children: [
          Expanded(child: GradientButton(label: '+ Buat Project', onTap: () {
            final name = _name.text.trim();
            if (name.isEmpty) { _showSnack(context, '⚠ Nama project wajib!'); return; }
            context.read<AppProvider>().addProject(Project(
              name: name,
              description: _desc.text.trim().isEmpty ? null : _desc.text.trim(),
              startDate: _start, endDate: _end,
            ));
            Navigator.pop(context);
          })),
          const SizedBox(width: 12),
          GhostButton(label: 'Batal', onTap: () => Navigator.pop(context)),
        ]),
      ]),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// EDIT PROJECT
// ─────────────────────────────────────────────────────────────────────────────
class EditProjectSheet extends StatefulWidget {
  final Project proj;
  const EditProjectSheet({super.key, required this.proj});
  @override State<EditProjectSheet> createState() => _EditProjectSheetState();
}

class _EditProjectSheetState extends State<EditProjectSheet> {
  late final TextEditingController _name;
  late final TextEditingController _desc;
  String? _start, _end;

  @override
  void initState() {
    super.initState();
    _name  = TextEditingController(text: widget.proj.name);
    _desc  = TextEditingController(text: widget.proj.description ?? '');
    _start = widget.proj.startDate;
    _end   = widget.proj.endDate;
  }
  @override void dispose() { _name.dispose(); _desc.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final tx = isDark ? AppColors.textDark : AppColors.textLight;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        const SheetHandle(),
        Text('✏️ Edit Project', style: GoogleFonts.spaceGrotesk(fontSize: 17, fontWeight: FontWeight.w700, color: tx)),
        const SizedBox(height: 16),
        const SectionLabel('Nama Project *'),
        _field(_name, isDark: isDark, hint: 'Nama project...'),
        const SizedBox(height: 12),
        const SectionLabel('Deskripsi'),
        _field(_desc, isDark: isDark, hint: 'Deskripsi...', maxLines: 5),
        const SizedBox(height: 12),
        Row(children: [
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const SectionLabel('Mulai'),
            _DatePicker(value: _start, onPick: (d) => setState(() => _start = d)),
          ])),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const SectionLabel('Target Selesai'),
            _DatePicker(value: _end, onPick: (d) => setState(() => _end = d)),
          ])),
        ]),
        const SizedBox(height: 20),
        Row(children: [
          Expanded(child: GradientButton(label: '💾 Simpan', onTap: () {
            final name = _name.text.trim();
            if (name.isEmpty) return;
            widget.proj.name        = name;
            widget.proj.description = _desc.text.trim().isEmpty ? null : _desc.text.trim();
            widget.proj.startDate   = _start;
            widget.proj.endDate     = _end;
            context.read<AppProvider>().updateProject(widget.proj);
            Navigator.pop(context);
          })),
          const SizedBox(width: 12),
          GhostButton(label: 'Batal', onTap: () => Navigator.pop(context)),
        ]),
      ]),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// ADD TASK (standalone tab screen)
// ─────────────────────────────────────────────────────────────────────────────
class AddTaskScreen extends StatefulWidget {
  const AddTaskScreen({super.key});
  @override State<AddTaskScreen> createState() => _AddTaskScreenState();
}

class _AddTaskScreenState extends State<AddTaskScreen> {
  final _taskName = TextEditingController();
  final _taskPlan = TextEditingController(text: '30');
  String? _taskStart, _taskEnd;
  TaskCategory _taskCat   = TaskCategory.menengah;
  String? _taskActivityId;
  String? _taskProjectId;

  final _subName = TextEditingController();
  final _subPlan = TextEditingController(text: '15');
  TaskCategory _subCat   = TaskCategory.ringan;
  String? _subActivityId;
  String? _subProjectId;
  String? _subTaskId;

  @override
  void dispose() {
    _taskName.dispose(); _taskPlan.dispose();
    _subName.dispose();  _subPlan.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final prov    = context.watch<AppProvider>();
    final isDark  = Theme.of(context).brightness == Brightness.dark;
    final tx      = isDark ? AppColors.textDark  : AppColors.textLight;
    final active  = prov.activeProjects;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 100),
      children: [
        Text('➕ Tambah Task / Subtask',
            style: GoogleFonts.spaceGrotesk(fontSize: 20, fontWeight: FontWeight.w700, color: tx)),
        const SizedBox(height: 18),

        // ── Task card ─────────────────────────────────────────────────
        AppCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          NeonBadge(text: '⚡ TASK BARU', color: AppColors.accent),
          const SizedBox(height: 14),
          const SectionLabel('Project'),
          if (active.isEmpty)
            _EmptyHint(text: 'Belum ada project aktif', isDark: isDark)
          else
            _StyledDropdown<String>(
              value: _taskProjectId ?? active.first.id,
              isDark: isDark,
              items: active.map((p) => DropdownMenuItem(
                value: p.id,
                child: Text(p.name, overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.plusJakartaSans(fontSize: 13)),
              )).toList(),
              onChanged: (v) => setState(() => _taskProjectId = v),
            ),
          const SizedBox(height: 12),
          const SectionLabel('Nama Task *'),
          _field(_taskName, isDark: isDark, hint: 'Nama task...'),
          const SizedBox(height: 12),
          Row(children: [
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const SectionLabel('Mulai'),
              _DatePicker(value: _taskStart, onPick: (d) => setState(() => _taskStart = d)),
            ])),
            const SizedBox(width: 10),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const SectionLabel('Target'),
              _DatePicker(value: _taskEnd, onPick: (d) => setState(() => _taskEnd = d)),
            ])),
          ]),
          const SizedBox(height: 12),
          const SectionLabel('Aktivitas'),
          _ActivityPicker(
            activities: prov.activities, selected: _taskActivityId,
            isDark: isDark,
            onSelect: (id) => setState(() => _taskActivityId = id),
          ),
          const SizedBox(height: 12),
          Row(children: [
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const SectionLabel('Kategori'),
              _CategoryDropdown(value: _taskCat, isDark: isDark,
                  onChanged: (v) => setState(() => _taskCat = v!)),
            ])),
            const SizedBox(width: 10),
            SizedBox(width: 100, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const SectionLabel('Menit'),
              _field(_taskPlan, isDark: isDark, hint: '30', keyboardType: TextInputType.number),
            ])),
          ]),
          const SizedBox(height: 16),
          GradientButton(label: '+ Tambah Task', onTap: () {
            final name   = _taskName.text.trim();
            final projId = _taskProjectId ?? (active.isNotEmpty ? active.first.id : null);
            if (name.isEmpty || projId == null) { _showSnack(context, '⚠ Lengkapi nama task & project!'); return; }
            prov.addTask(projId, Task(
              name: name, category: _taskCat,
              plannedDuration: double.tryParse(_taskPlan.text) ?? 30,
              activityId: _taskActivityId,
              startDate: _taskStart, endDate: _taskEnd,
            ));
            _taskName.clear(); _taskPlan.text = '30';
            setState(() { _taskStart = null; _taskEnd = null; _taskActivityId = null; });
            _showSnack(context, '✅ Task ditambahkan!');
          }),
        ])),

        // ── SubTask card ──────────────────────────────────────────────
        AppCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          NeonBadge(text: '📎 SUBTASK BARU', color: AppColors.purple),
          const SizedBox(height: 14),
          const SectionLabel('Project'),
          if (active.isEmpty)
            _EmptyHint(text: 'Belum ada project aktif', isDark: isDark)
          else
            _StyledDropdown<String>(
              value: _subProjectId ?? active.first.id,
              isDark: isDark,
              items: active.map((p) => DropdownMenuItem(
                value: p.id,
                child: Text(p.name, overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.plusJakartaSans(fontSize: 13)),
              )).toList(),
              onChanged: (v) => setState(() { _subProjectId = v; _subTaskId = null; }),
            ),
          const SizedBox(height: 12),
          const SectionLabel('Parent Task'),
          Builder(builder: (ctx) {
            final projId = _subProjectId ?? (active.isNotEmpty ? active.first.id : null);
            final proj   = projId != null
                ? active.firstWhere((p) => p.id == projId, orElse: () => active.first)
                : null;
            final tasks  = proj?.tasks ?? [];
            if (tasks.isEmpty) return _EmptyHint(text: 'Belum ada task di project ini', isDark: isDark);
            return _StyledDropdown<String>(
              value: _subTaskId ?? tasks.first.id,
              isDark: isDark,
              items: tasks.map((t) => DropdownMenuItem(
                value: t.id,
                child: Text(t.name, overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.plusJakartaSans(fontSize: 13)),
              )).toList(),
              onChanged: (v) => setState(() => _subTaskId = v),
            );
          }),
          const SizedBox(height: 12),
          const SectionLabel('Nama SubTask *'),
          _field(_subName, isDark: isDark, hint: 'Nama subtask...'),
          const SizedBox(height: 12),
          const SectionLabel('Aktivitas'),
          _ActivityPicker(
            activities: prov.activities, selected: _subActivityId,
            isDark: isDark,
            onSelect: (id) => setState(() => _subActivityId = id),
          ),
          const SizedBox(height: 12),
          Row(children: [
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const SectionLabel('Kategori'),
              _CategoryDropdown(value: _subCat, isDark: isDark,
                  onChanged: (v) => setState(() => _subCat = v!)),
            ])),
            const SizedBox(width: 10),
            SizedBox(width: 100, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const SectionLabel('Menit'),
              _field(_subPlan, isDark: isDark, hint: '15', keyboardType: TextInputType.number),
            ])),
          ]),
          const SizedBox(height: 16),
          GradientButton(label: '+ Tambah SubTask', onTap: () {
            final name   = _subName.text.trim();
            final projId = _subProjectId ?? (active.isNotEmpty ? active.first.id : null);
            if (name.isEmpty || projId == null) return;
            final proj   = active.firstWhere((p) => p.id == projId, orElse: () => active.first);
            final taskId = _subTaskId ?? (proj.tasks.isNotEmpty ? proj.tasks.first.id : null);
            if (taskId == null) return;
            prov.addSubTask(projId, taskId, SubTask(
              name: name, category: _subCat,
              plannedDuration: double.tryParse(_subPlan.text) ?? 15,
              activityId: _subActivityId,
            ));
            _subName.clear(); _subPlan.text = '15';
            setState(() { _subActivityId = null; });
            _showSnack(context, '✅ SubTask ditambahkan!');
          }),
        ])),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// EDIT TASK SHEET
// ─────────────────────────────────────────────────────────────────────────────
class EditTaskSheet extends StatefulWidget {
  final Project proj;
  final Task task;
  const EditTaskSheet({super.key, required this.proj, required this.task});
  @override State<EditTaskSheet> createState() => _EditTaskSheetState();
}

class _EditTaskSheetState extends State<EditTaskSheet> {
  late final TextEditingController _name;
  late final TextEditingController _plan;
  late TaskCategory _cat;
  String? _start, _end, _actId;

  @override
  void initState() {
    super.initState();
    _name  = TextEditingController(text: widget.task.name);
    _plan  = TextEditingController(text: widget.task.plannedDuration.round().toString());
    _cat   = widget.task.category;
    _start = widget.task.startDate;
    _end   = widget.task.endDate;
    _actId = widget.task.activityId;
  }
  @override void dispose() { _name.dispose(); _plan.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final prov   = context.watch<AppProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final tx     = isDark ? AppColors.textDark : AppColors.textLight;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        const SheetHandle(),
        Text('✏️ Edit Task', style: GoogleFonts.spaceGrotesk(fontSize: 17, fontWeight: FontWeight.w700, color: tx)),
        const SizedBox(height: 16),
        const SectionLabel('Nama Task *'),
        _field(_name, isDark: isDark, hint: 'Nama task...'),
        const SizedBox(height: 12),
        Row(children: [
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const SectionLabel('Mulai'),
            _DatePicker(value: _start, onPick: (d) => setState(() => _start = d)),
          ])),
          const SizedBox(width: 10),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const SectionLabel('Target'),
            _DatePicker(value: _end, onPick: (d) => setState(() => _end = d)),
          ])),
        ]),
        const SizedBox(height: 12),
        const SectionLabel('Aktivitas'),
        _ActivityPicker(
          activities: prov.activities, selected: _actId, isDark: isDark,
          onSelect: (id) => setState(() => _actId = id),
        ),
        const SizedBox(height: 12),
        Row(children: [
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const SectionLabel('Kategori'),
            _CategoryDropdown(value: _cat, isDark: isDark,
                onChanged: (v) => setState(() => _cat = v!)),
          ])),
          const SizedBox(width: 10),
          SizedBox(width: 100, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const SectionLabel('Menit'),
            _field(_plan, isDark: isDark, hint: '30', keyboardType: TextInputType.number),
          ])),
        ]),
        const SizedBox(height: 20),
        Row(children: [
          Expanded(child: GradientButton(label: '💾 Simpan', onTap: () {
            final name = _name.text.trim(); if (name.isEmpty) return;
            widget.task.name            = name;
            widget.task.category        = _cat;
            widget.task.plannedDuration = double.tryParse(_plan.text) ?? widget.task.plannedDuration;
            widget.task.startDate       = _start;
            widget.task.endDate         = _end;
            widget.task.activityId      = _actId;
            context.read<AppProvider>().updateTask(widget.proj.id, widget.task);
            Navigator.pop(context);
          })),
          const SizedBox(width: 12),
          GhostButton(label: 'Batal', onTap: () => Navigator.pop(context)),
        ]),
      ]),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// EDIT SUBTASK SHEET
// ─────────────────────────────────────────────────────────────────────────────
class EditSubSheet extends StatefulWidget {
  final Project proj;
  final Task task;
  final SubTask sub;
  const EditSubSheet({super.key, required this.proj, required this.task, required this.sub});
  @override State<EditSubSheet> createState() => _EditSubSheetState();
}

class _EditSubSheetState extends State<EditSubSheet> {
  late final TextEditingController _name;
  late final TextEditingController _plan;
  late TaskCategory _cat;
  String? _actId;

  @override
  void initState() {
    super.initState();
    _name  = TextEditingController(text: widget.sub.name);
    _plan  = TextEditingController(text: widget.sub.plannedDuration.round().toString());
    _cat   = widget.sub.category;
    _actId = widget.sub.activityId;
  }
  @override void dispose() { _name.dispose(); _plan.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final prov   = context.watch<AppProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final tx     = isDark ? AppColors.textDark : AppColors.textLight;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        const SheetHandle(),
        Text('✏️ Edit SubTask', style: GoogleFonts.spaceGrotesk(fontSize: 17, fontWeight: FontWeight.w700, color: tx)),
        const SizedBox(height: 16),
        const SectionLabel('Nama SubTask *'),
        _field(_name, isDark: isDark),
        const SizedBox(height: 12),
        const SectionLabel('Aktivitas'),
        _ActivityPicker(
          activities: prov.activities, selected: _actId, isDark: isDark,
          onSelect: (id) => setState(() => _actId = id),
        ),
        const SizedBox(height: 12),
        Row(children: [
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const SectionLabel('Kategori'),
            _CategoryDropdown(value: _cat, isDark: isDark,
                onChanged: (v) => setState(() => _cat = v!)),
          ])),
          const SizedBox(width: 10),
          SizedBox(width: 100, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const SectionLabel('Menit'),
            _field(_plan, isDark: isDark, keyboardType: TextInputType.number),
          ])),
        ]),
        const SizedBox(height: 20),
        Row(children: [
          Expanded(child: GradientButton(label: '💾 Simpan', onTap: () {
            final name = _name.text.trim(); if (name.isEmpty) return;
            final updated = widget.sub.copyWith(
              name: name, category: _cat,
              plannedDuration: double.tryParse(_plan.text) ?? widget.sub.plannedDuration,
              activityId: _actId,
            );
            context.read<AppProvider>().updateSubTask(widget.proj.id, widget.task.id, updated);
            Navigator.pop(context);
          })),
          const SizedBox(width: 12),
          GhostButton(label: 'Batal', onTap: () => Navigator.pop(context)),
        ]),
      ]),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// NOTE SHEET
// ─────────────────────────────────────────────────────────────────────────────
class NoteSheet extends StatefulWidget {
  final String projId, taskId;
  final String? subId;
  final Note? existingNote;
  const NoteSheet({super.key, required this.projId, required this.taskId, this.subId, this.existingNote});
  @override State<NoteSheet> createState() => _NoteSheetState();
}

class _NoteSheetState extends State<NoteSheet> {
  late final TextEditingController _text;
  @override void initState() { super.initState(); _text = TextEditingController(text: widget.existingNote?.text ?? ''); }
  @override void dispose() { _text.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final tx     = isDark ? AppColors.textDark : AppColors.textLight;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        const SheetHandle(),
        Text(widget.existingNote != null ? '✏️ Edit Catatan' : '📝 Tambah Catatan',
            style: GoogleFonts.spaceGrotesk(fontSize: 17, fontWeight: FontWeight.w700, color: tx)),
        const SizedBox(height: 16),
        _field(_text, isDark: isDark, hint: 'Tulis catatan...', maxLines: 6),
        const SizedBox(height: 16),
        Row(children: [
          Expanded(child: GradientButton(label: 'Simpan', onTap: () {
            final txt = _text.text.trim(); if (txt.isEmpty) return;
            final prov = context.read<AppProvider>();
            if (widget.existingNote != null) {
              prov.editNote(widget.projId, widget.taskId, widget.subId, widget.existingNote!.id, txt);
            } else {
              prov.addNote(widget.projId, widget.taskId, widget.subId, Note(text: txt));
            }
            Navigator.pop(context);
          })),
          const SizedBox(width: 12),
          GhostButton(label: 'Batal', onTap: () => Navigator.pop(context)),
        ]),
      ]),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Reusable form sub-widgets
// ─────────────────────────────────────────────────────────────────────────────

class _DatePicker extends StatelessWidget {
  final String? value;
  final ValueChanged<String> onPick;
  const _DatePicker({required this.value, required this.onPick});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final tx     = isDark ? AppColors.textDark  : AppColors.textLight;
    final tx3    = isDark ? AppColors.text3Dark : AppColors.text3Light;
    final bg     = isDark ? AppColors.bg2Dark   : AppColors.bg2Light;
    final border = isDark ? AppColors.borderDark : AppColors.borderLight;

    return GestureDetector(
      onTap: () async {
        final d = await showDatePicker(
          context: context,
          initialDate: DateTime.now(),
          firstDate: DateTime(2020), lastDate: DateTime(2035),
        );
        if (d != null) onPick(
          '${d.year}-${d.month.toString().padLeft(2,'0')}-${d.day.toString().padLeft(2,'0')}');
      },
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        decoration: BoxDecoration(
          color: bg,
          border: Border.all(color: border),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(children: [
          Expanded(child: Text(
            value ?? 'Pilih tanggal',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 13,
              color: value != null ? tx : tx3,
            ),
            overflow: TextOverflow.ellipsis,
          )),
          Icon(Icons.calendar_today_rounded, size: 14, color: tx3),
        ]),
      ),
    );
  }
}

class _CategoryDropdown extends StatelessWidget {
  final TaskCategory value;
  final bool isDark;
  final ValueChanged<TaskCategory?> onChanged;
  const _CategoryDropdown({required this.value, required this.isDark, required this.onChanged});

  @override
  Widget build(BuildContext context) => DropdownButtonFormField<TaskCategory>(
    value: value,
    isExpanded: true,
    items: TaskCategory.values.map((c) => DropdownMenuItem(value: c,
        child: Text('${c.emoji} ${c.label}',
            style: GoogleFonts.plusJakartaSans(fontSize: 13)))).toList(),
    onChanged: onChanged,
    decoration: const InputDecoration(),
  );
}

class _ActivityPicker extends StatelessWidget {
  final List<MasterActivity> activities;
  final String? selected;
  final bool isDark;
  final ValueChanged<String?> onSelect;
  const _ActivityPicker({required this.activities, required this.selected,
    required this.isDark, required this.onSelect});

  @override
  Widget build(BuildContext context) {
    final tx3  = isDark ? AppColors.text3Dark : AppColors.text3Light;
    final surf = isDark ? AppColors.surface2Dark : AppColors.surface2Light;
    final bord = isDark ? AppColors.borderDark   : AppColors.borderLight;

    if (activities.isEmpty) return _EmptyHint(text: 'Belum ada aktivitas — tambah di tab Master', isDark: isDark);
    return Wrap(spacing: 8, runSpacing: 6, children: activities.map((a) {
      final sel = selected == a.id;
      return GestureDetector(
        onTap: () => onSelect(sel ? null : a.id),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            gradient: sel ? const LinearGradient(colors: AppColors.gradientPrimary) : null,
            color: sel ? null : surf,
            border: Border.all(color: sel ? Colors.transparent : bord),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Container(width: 8, height: 8, decoration: BoxDecoration(
              color: AppColors.hexToColor(a.color), shape: BoxShape.circle)),
            const SizedBox(width: 6),
            Text(a.name, style: GoogleFonts.plusJakartaSans(
              fontSize: 12, fontWeight: FontWeight.w600,
              color: sel ? Colors.white : (isDark ? AppColors.text2Dark : AppColors.text2Light),
            )),
          ]),
        ),
      );
    }).toList());
  }
}

class _StyledDropdown<T> extends StatelessWidget {
  final T value;
  final bool isDark;
  final List<DropdownMenuItem<T>> items;
  final ValueChanged<T?> onChanged;
  const _StyledDropdown({required this.value, required this.isDark,
    required this.items, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final bg   = isDark ? AppColors.bg2Dark   : AppColors.bg2Light;
    final bord = isDark ? AppColors.borderDark : AppColors.borderLight;
    final tx3  = isDark ? AppColors.text3Dark  : AppColors.text3Light;

    return Container(
      decoration: BoxDecoration(
        color: bg,
        border: Border.all(color: bord),
        borderRadius: BorderRadius.circular(14),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<T>(
          value: value,
          isExpanded: true,
          icon: Icon(Icons.keyboard_arrow_down_rounded, size: 18, color: tx3),
          items: items,
          onChanged: onChanged,
          dropdownColor: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
        ),
      ),
    );
  }
}

class _EmptyHint extends StatelessWidget {
  final String text;
  final bool isDark;
  const _EmptyHint({required this.text, required this.isDark});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 8),
    child: Text(text, style: GoogleFonts.plusJakartaSans(
      fontSize: 12,
      color: isDark ? AppColors.text3Dark : AppColors.text3Light,
    )),
  );
}

void _showSnack(BuildContext context, String msg) =>
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg, style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w600)),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      duration: const Duration(seconds: 2),
    ));
