import 'dart:convert';
import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:path_provider/path_provider.dart';
import '../models/models.dart';
import '../providers/app_provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../utils/theme.dart';
import '../widgets/widgets.dart';

// ═══════════════════════════════════════════════════════════════════════════════
// MASTER ACTIVITY SCREEN
// ═══════════════════════════════════════════════════════════════════════════════
class MasterScreen extends StatefulWidget {
  const MasterScreen({super.key});
  @override State<MasterScreen> createState() => _MasterScreenState();
}

class _MasterScreenState extends State<MasterScreen> {
  final _name     = TextEditingController();
  final _duration = TextEditingController(text: '30');
  TaskCategory _cat   = TaskCategory.menengah;
  String _color = '#4f8dff';

  static const _colors = [
    '#4f8dff','#00c896','#ffd166','#ff8c42','#a78bfa','#ff6b6b','#c8f060','#ff9fbb',
  ];

  @override void dispose() { _name.dispose(); _duration.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final prov = context.watch<AppProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
      children: [
        Text('🎯 Master Activity', style: Theme.of(context).textTheme.headlineMedium),
        const SizedBox(height: 16),

        // ── Add form (Light Mode Enhanced) ───────────────────────────────
        AppCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('➕ Aktivitas Baru', 
              style: TextStyle(
                fontSize: 14, 
                fontWeight: FontWeight.w700,
                color: isDark ? AppColors.textDark : AppColors.textLight,
              )),
          const SizedBox(height: 14),
          const SectionLabel('Nama Aktivitas'),
          TextField(
            controller: _name, 
            style: TextStyle(color: isDark ? AppColors.textDark : AppColors.textLight),
            decoration: InputDecoration(
              hintText: 'Coding, Riset, Meeting...',
              hintStyle: TextStyle(color: isDark ? AppColors.text3Dark : AppColors.text3Light),
              filled: true,
              fillColor: isDark ? AppColors.surface2Dark : Colors.grey.shade50,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: isDark ? AppColors.borderDark : AppColors.borderLight),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: isDark ? AppColors.borderDark : AppColors.borderLight.withOpacity(0.5)),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: AppColors.accent, width: 1.5),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(children: [
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const SectionLabel('Kategori'),
              DropdownButtonFormField<TaskCategory>(
                value: _cat,
                items: TaskCategory.values.map((c) =>
                    DropdownMenuItem(value: c, child: Text('${c.emoji} ${c.label}', 
                        style: const TextStyle(fontSize: 13)))).toList(),
                onChanged: (v) => setState(() => _cat = v!),
                decoration: InputDecoration(
                  filled: true,
                  fillColor: isDark ? AppColors.surface2Dark : Colors.grey.shade50,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: isDark ? AppColors.borderDark : AppColors.borderLight),
                  ),
                ),
              ),
            ])),
            const SizedBox(width: 10),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const SectionLabel('Durasi (menit)'),
              TextField(
                controller: _duration, 
                keyboardType: TextInputType.number, 
                style: TextStyle(color: isDark ? AppColors.textDark : AppColors.textLight),
                decoration: InputDecoration(
                  hintText: '30',
                  hintStyle: TextStyle(color: isDark ? AppColors.text3Dark : AppColors.text3Light),
                  filled: true,
                  fillColor: isDark ? AppColors.surface2Dark : Colors.grey.shade50,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: isDark ? AppColors.borderDark : AppColors.borderLight),
                  ),
                ),
              ),
            ])),
          ]),
          const SizedBox(height: 12),
          const SectionLabel('Warna'),
          Wrap(spacing: 10, runSpacing: 8, children: _colors.map((c) => GestureDetector(
            onTap: () => setState(() => _color = c),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              width: 28, height: 28,
              decoration: BoxDecoration(
                color: AppColors.hexToColor(c),
                shape: BoxShape.circle,
                border: Border.all(
                  color: _color == c ? Colors.white : Colors.transparent,
                  width: 3,
                ),
                boxShadow: _color == c && !isDark
                    ? [BoxShadow(color: AppColors.hexToColor(c).withOpacity(0.3), blurRadius: 6)]
                    : [],
              ),
            ),
          )).toList()),
          const SizedBox(height: 16),
          GradientButton(label: '+ Tambah Aktivitas', onTap: () {
            final name = _name.text.trim();
            if (name.isEmpty) { 
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Nama aktivitas wajib!'))); 
              return; 
            }
            prov.addActivity(MasterActivity(name: name, category: _cat, duration: int.tryParse(_duration.text) ?? 30, color: _color));
            _name.clear(); _duration.text = '30';
            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('✅ Aktivitas ditambahkan!')));
          }),
        ])),

        // ── List (Light Mode Enhanced) ───────────────────────────────────
        AppCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('📋 Daftar Aktivitas', 
              style: TextStyle(
                fontSize: 14, 
                fontWeight: FontWeight.w700,
                color: isDark ? AppColors.textDark : AppColors.textLight,
              )),
          const SizedBox(height: 12),
          if (prov.activities.isEmpty)
            const EmptyState(emoji: '🎯', text: 'Belum ada aktivitas.')
          else
            ...prov.activities.map((a) => Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: isDark ? AppColors.surface2Dark : Colors.grey.shade50,
                border: Border.all(color: isDark ? AppColors.borderDark : AppColors.borderLight.withOpacity(0.5)),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(children: [
                ActivityDot(hex: a.color, size: 10),
                const SizedBox(width: 10),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(a.name, 
                      style: TextStyle(
                        fontSize: 13, 
                        fontWeight: FontWeight.w600,
                        color: isDark ? AppColors.textDark : AppColors.textLight,
                      )),
                  Text('${a.category.label} · ${a.duration} menit', 
                      style: TextStyle(
                        fontSize: 11, 
                        color: isDark ? AppColors.text3Dark : AppColors.text3Light,
                      )),
                ])),
                GestureDetector(
                  onTap: () => prov.deleteActivity(a.id),
                  child: Icon(Icons.close, size: 18, 
                      color: isDark ? AppColors.text3Dark : AppColors.text3Light),
                ),
              ]),
            )),
        ])),
      ],
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════════
// SETTINGS SCREEN
// ═══════════════════════════════════════════════════════════════════════════════
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});
  @override State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _keyCtrl = TextEditingController();
  bool _keyVisible = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _keyCtrl.text = context.read<AppProvider>().groqApiKey;
    });
  }

  @override void dispose() { _keyCtrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final prov = context.watch<AppProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
      children: [
        Text('⚙️ Pengaturan', style: Theme.of(context).textTheme.headlineMedium),
        const SizedBox(height: 16),

        // ── API Key (Light Mode Enhanced) ─────────────────────────────────
        AppCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('🔑 Groq API Key', 
              style: TextStyle(
                fontSize: 14, 
                fontWeight: FontWeight.w700,
                color: isDark ? AppColors.textDark : AppColors.textLight,
              )),
          const SizedBox(height: 4),
          Text('Gratis di console.groq.com/keys', 
              style: TextStyle(
                fontSize: 11, 
                color: isDark ? AppColors.text3Dark : AppColors.text3Light,
              )),
          const SizedBox(height: 12),
          TextField(
            controller: _keyCtrl,
            obscureText: !_keyVisible,
            style: TextStyle(color: isDark ? AppColors.textDark : AppColors.textLight),
            decoration: InputDecoration(
              hintText: 'gsk_...',
              hintStyle: TextStyle(color: isDark ? AppColors.text3Dark : AppColors.text3Light),
              filled: true,
              fillColor: isDark ? AppColors.surface2Dark : Colors.grey.shade50,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: isDark ? AppColors.borderDark : AppColors.borderLight),
              ),
              suffixIcon: IconButton(
                icon: Icon(_keyVisible ? Icons.visibility_off : Icons.visibility, 
                    size: 18, color: isDark ? AppColors.text3Dark : AppColors.text3Light),
                onPressed: () => setState(() => _keyVisible = !_keyVisible),
              ),
            ),
            onChanged: (v) => prov.setGroqKey(v.trim()),
          ),
        ])),

        // ── Appearance (Light Mode Enhanced) ─────────────────────────────
        AppCard(child: Column(children: [
          Align(alignment: Alignment.centerLeft,
              child: Text('🎨 Tampilan', 
                  style: TextStyle(
                    fontSize: 14, 
                    fontWeight: FontWeight.w700,
                    color: isDark ? AppColors.textDark : AppColors.textLight,
                  ))),
          const SizedBox(height: 12),
          _ToggleRow(label: 'Mode Gelap', value: prov.isDark, onChanged: (_) => prov.toggleTheme()),
          _ToggleRow(label: 'Suara Notifikasi', value: prov.soundEnabled, onChanged: (_) => prov.toggleSound()),
        ])),

        // ── Backup / Restore (Light Mode Enhanced) ────────────────────────
        AppCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('💾 Backup & Restore', 
              style: TextStyle(
                fontSize: 14, 
                fontWeight: FontWeight.w700,
                color: isDark ? AppColors.textDark : AppColors.textLight,
              )),
          const SizedBox(height: 14),
          Row(children: [
            Expanded(child: _OutlineBtn(label: '📥 Backup', color: AppColors.green, onTap: () async {
              final json = jsonEncode(prov.exportJson());
              final dir  = await getTemporaryDirectory();
              final file = File('${dir.path}/deepwork_backup_${DateTime.now().toIso8601String().substring(0,10)}.json');
              await file.writeAsString(json);
              await Share.shareXFiles([XFile(file.path)], text: 'DeepWork Backup');
            })),
            const SizedBox(width: 10),
            Expanded(child: _OutlineBtn(label: '📂 Restore', color: AppColors.accent, onTap: () async {
              final res = await FilePicker.platform.pickFiles(type: FileType.custom, allowedExtensions: ['json']);
              if (res == null || res.files.single.path == null) return;
              final raw = await File(res.files.single.path!).readAsString();
              final data = jsonDecode(raw) as Map<String, dynamic>;
              prov.importJson(data);
              if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('✅ Restore berhasil!')));
            })),
          ]),
        ])),

        // ── Export (Light Mode Enhanced) ──────────────────────────────────
        AppCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('📤 Export Data', 
              style: TextStyle(
                fontSize: 14, 
                fontWeight: FontWeight.w700,
                color: isDark ? AppColors.textDark : AppColors.textLight,
              )),
          const SizedBox(height: 14),
          Row(children: [
            Expanded(child: _OutlineBtn(label: '📎 Excel', color: AppColors.green, onTap: () => _exportExcel(prov, context))),
            const SizedBox(width: 10),
            Expanded(child: _OutlineBtn(label: '📋 JSON', color: AppColors.accent, onTap: () async {
              final json = const JsonEncoder.withIndent('  ').convert(prov.exportJson());
              final dir  = await getTemporaryDirectory();
              final file = File('${dir.path}/deepwork_export.json');
              await file.writeAsString(json);
              await Share.shareXFiles([XFile(file.path)]);
            })),
          ]),
        ])),

        // ── Danger zone (Light Mode Enhanced) ────────────────────────────
        AppCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('⚠️ Zona Berbahaya', 
              style: TextStyle(
                fontSize: 14, 
                fontWeight: FontWeight.w700, 
                color: AppColors.accent4,
              )),
          const SizedBox(height: 12),
          SizedBox(width: double.infinity,
            child: _OutlineBtn(label: '🗑 Reset Semua Data', color: AppColors.accent4, onTap: () {
              showDialog(context: context, builder: (_) => AlertDialog(
                title: Text('Hapus semua data?', 
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: isDark ? AppColors.textDark : AppColors.textLight,
                    )),
                content: Text('Tindakan ini tidak bisa dibatalkan!',
                    style: TextStyle(
                      color: isDark ? AppColors.text2Dark : AppColors.text2Light,
                    )),
                backgroundColor: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(context), 
                    child: Text('Batal',
                        style: TextStyle(
                          color: isDark ? AppColors.text2Dark : AppColors.text2Light,
                        )),
                  ),
                  TextButton(
                    onPressed: () { Navigator.pop(context); prov.resetAll(); }, 
                    child: const Text('Reset', style: TextStyle(color: AppColors.accent4)),
                  ),
                ],
              ));
            }),
          ),
        ])),

        // ── Footer (Light Mode Enhanced) ─────────────────────────────────
        Center(
          child: Text('DEEPWORK × MAGIC V5 · Flutter Edition', 
              style: TextStyle(
                fontSize: 10, 
                color: isDark ? AppColors.text3Dark : AppColors.text3Light,
                fontFamily: 'monospace',
              )),
        ),
        const SizedBox(height: 20),
      ],
    );
  }

  Future<void> _exportExcel(AppProvider prov, BuildContext ctx) async {
    final sb = StringBuffer();
    sb.writeln('Project,Task,SubTask,Kategori,Start,Target,Rencana(m),Real(m),Progress(%),FromMagic');
    for (final p in prov.projects) {
      for (final t in p.tasks) {
        if (t.subtasks.isNotEmpty) {
          for (final s in t.subtasks) {
            sb.writeln('"${p.name}","${t.name}","${s.name}",${s.category.name},${t.startDate ?? ''},${t.endDate ?? ''},${s.plannedDuration.round()},${s.actualDuration.toStringAsFixed(1)},${s.progress.toStringAsFixed(1)},${t.fromMagic}');
          }
        } else {
          sb.writeln('"${p.name}","${t.name}","",${t.category.name},${t.startDate ?? ''},${t.endDate ?? ''},${t.leafPlanned.round()},${t.leafActual.toStringAsFixed(1)},${t.progress.toStringAsFixed(1)},${t.fromMagic}');
        }
      }
    }
    final dir  = await getTemporaryDirectory();
    final file = File('${dir.path}/deepwork_${DateTime.now().toIso8601String().substring(0,10)}.csv');
    await file.writeAsString(sb.toString());
    await Share.shareXFiles([XFile(file.path)], text: 'DeepWork Export');
  }
}

// ── Toggle Row (Light Mode Enhanced) ─────────────────────────────────────────
class _ToggleRow extends StatelessWidget {
  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;
  const _ToggleRow({required this.label, required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Row(children: [
      Expanded(child: Text(label, 
          style: TextStyle(
            fontSize: 13, 
            fontWeight: FontWeight.w500,
            color: isDark ? AppColors.textDark : AppColors.textLight,
          ))),
      Switch(
        value: value, 
        onChanged: onChanged, 
        activeColor: AppColors.accent,
        activeTrackColor: AppColors.accent.withOpacity(0.5),
        inactiveThumbColor: isDark ? AppColors.text3Dark : AppColors.text3Light,
      ),
    ]);
  }
}

// ── Outline Button (Light Mode Enhanced) ─────────────────────────────────────
class _OutlineBtn extends StatelessWidget {
  final String label;
  final Color color;
  final VoidCallback onTap;
  const _OutlineBtn({required this.label, required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 42,
        decoration: BoxDecoration(
          color: color.withOpacity(isDark ? 0.1 : 0.08),
          border: Border.all(color: color.withOpacity(isDark ? 0.3 : 0.25)),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Center(child: Text(label, 
            style: TextStyle(
              fontSize: 13, 
              fontWeight: FontWeight.w600, 
              color: color,
            ))),
      ),
    );
  }
}