import 'dart:convert';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:path_provider/path_provider.dart';
import '../models/models.dart';
import '../providers/app_provider.dart';
import '../services/groq_service.dart';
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
    final prov   = context.watch<AppProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
      children: [
        Text('🎯 Master Activity', style: Theme.of(context).textTheme.headlineMedium),
        const SizedBox(height: 16),

        // ── Add form ─────────────────────────────────────────────────────
        AppCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('➕ Aktivitas Baru', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
          const SizedBox(height: 14),
          const SectionLabel('Nama Aktivitas'),
          TextField(controller: _name, decoration: const InputDecoration(hintText: 'Coding, Riset, Meeting...')),
          const SizedBox(height: 12),
          Row(children: [
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const SectionLabel('Kategori'),
              DropdownButtonFormField<TaskCategory>(
                value: _cat,
                items: TaskCategory.values.map((c) =>
                    DropdownMenuItem(value: c, child: Text('${c.emoji} ${c.label}', style: const TextStyle(fontSize: 13)))).toList(),
                onChanged: (v) => setState(() => _cat = v!),
                decoration: const InputDecoration(),
              ),
            ])),
            const SizedBox(width: 10),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const SectionLabel('Durasi (menit)'),
              TextField(controller: _duration, keyboardType: TextInputType.number, decoration: const InputDecoration(hintText: '30')),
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
              ),
            ),
          )).toList()),
          const SizedBox(height: 16),
          GradientButton(label: '+ Tambah Aktivitas', onTap: () {
            final name = _name.text.trim();
            if (name.isEmpty) { ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Nama aktivitas wajib!'))); return; }
            prov.addActivity(MasterActivity(name: name, category: _cat, duration: int.tryParse(_duration.text) ?? 30, color: _color));
            _name.clear(); _duration.text = '30';
            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('✅ Aktivitas ditambahkan!')));
          }),
        ])),

        // ── List ─────────────────────────────────────────────────────────
        AppCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('📋 Daftar Aktivitas', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
          const SizedBox(height: 12),
          if (prov.activities.isEmpty)
            const EmptyState(emoji: '🎯', text: 'Belum ada aktivitas.')
          else
            ...prov.activities.map((a) => Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: AppColors.surface2Dark,
                border: Border.all(color: AppColors.borderDark),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(children: [
                ActivityDot(hex: a.color, size: 10),
                const SizedBox(width: 10),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(a.name, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                  Text('${a.category.label} · ${a.duration} menit', style: const TextStyle(fontSize: 11, color: AppColors.text3Dark)),
                ])),
                GestureDetector(
                  onTap: () => prov.deleteActivity(a.id),
                  child: const Icon(Icons.close, size: 18, color: AppColors.text3Dark),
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
    final prov   = context.watch<AppProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
      children: [
        Text('⚙️ Pengaturan', style: Theme.of(context).textTheme.headlineMedium),
        const SizedBox(height: 16),

        // ── API Key ──────────────────────────────────────────────────────
        _ApiKeyCard(keyCtrl: _keyCtrl, keyVisible: _keyVisible,
          onToggleVisible: () => setState(() => _keyVisible = !_keyVisible),
          prov: prov, isDark: isDark),

        // ── Appearance ───────────────────────────────────────────────────
        AppCard(child: Column(children: [
          const Align(alignment: Alignment.centerLeft,
              child: Text('🎨 Tampilan', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700))),
          const SizedBox(height: 12),
          _ToggleRow(label: 'Mode Gelap', value: prov.isDark, onChanged: (_) => prov.toggleTheme()),
          _ToggleRow(label: 'Suara Notifikasi', value: prov.soundEnabled, onChanged: (_) => prov.toggleSound()),
        ])),

        // ── Backup / Restore ─────────────────────────────────────────────
        AppCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('💾 Backup & Restore', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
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

        // ── Export ───────────────────────────────────────────────────────
        AppCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('📤 Export Data', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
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

        // ── Danger zone ───────────────────────────────────────────────────
        AppCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('⚠️ Zona Berbahaya', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.accent4)),
          const SizedBox(height: 12),
          SizedBox(width: double.infinity,
            child: _OutlineBtn(label: '🗑 Reset Semua Data', color: AppColors.accent4, onTap: () {
              showDialog(context: context, builder: (_) => AlertDialog(
                title: const Text('Hapus semua data?'),
                content: const Text('Tindakan ini tidak bisa dibatalkan!'),
                actions: [
                  TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
                  TextButton(onPressed: () { Navigator.pop(context); prov.resetAll(); }, child: const Text('Reset', style: TextStyle(color: AppColors.accent4))),
                ],
              ));
            }),
          ),
        ])),

        const Center(child: Text('DEEPWORK × MAGIC V5 · Flutter Edition', style: TextStyle(fontSize: 10, color: AppColors.text3Dark, fontFamily: 'monospace'))),
      ],
    );
  }

  Future<void> _exportExcel(AppProvider prov, BuildContext ctx) async {
    // Simple CSV export (excel package for proper xlsx)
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


// ── Smart API Key card ────────────────────────────────────────────────────────
// Kalau .env sudah dikonfigurasi → tampilkan "Production Mode" badge
// Kalau belum → tampilkan input field untuk developer/self-hosted mode
class _ApiKeyCard extends StatelessWidget {
  final TextEditingController keyCtrl;
  final bool keyVisible;
  final VoidCallback onToggleVisible;
  final AppProvider prov;
  final bool isDark;
  const _ApiKeyCard({
    required this.keyCtrl, required this.keyVisible,
    required this.onToggleVisible, required this.prov, required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final envReady = GroqService.isEnvKeyConfigured;
    final tx  = isDark ? AppColors.textDark  : AppColors.textLight;
    final tx2 = isDark ? AppColors.text2Dark : AppColors.text2Light;
    final tx3 = isDark ? AppColors.text3Dark : AppColors.text3Light;

    return AppCard(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Text('🔑 AI Coach',
              style: GoogleFonts.spaceGrotesk(fontSize: 14, fontWeight: FontWeight.w700, color: tx)),
          const Spacer(),
          // Status badge
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
            decoration: BoxDecoration(
              gradient: envReady
                  ? const LinearGradient(colors: AppColors.gradientSuccess)
                  : LinearGradient(colors: [AppColors.accent5.withOpacity(0.3), AppColors.orange.withOpacity(0.2)]),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              Icon(
                envReady ? Icons.verified_rounded : Icons.key_rounded,
                size: 11, color: envReady ? Colors.white : AppColors.accent5,
              ),
              const SizedBox(width: 4),
              Text(
                envReady ? 'PRODUCTION' : 'DEV MODE',
                style: GoogleFonts.jetBrainsMono(
                  fontSize: 9, fontWeight: FontWeight.w700,
                  color: envReady ? Colors.white : AppColors.accent5,
                  letterSpacing: 0.5,
                ),
              ),
            ]),
          ),
        ]),
        const SizedBox(height: 8),

        if (envReady) ...[
          // Production mode — key tersimpan di .env, user tidak bisa lihat
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.green.withOpacity(isDark ? 0.07 : 0.06),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.green.withOpacity(0.2)),
            ),
            child: Row(children: [
              Icon(Icons.check_circle_rounded, color: AppColors.green, size: 18),
              const SizedBox(width: 10),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('API Key dikonfigurasi via .env',
                    style: GoogleFonts.plusJakartaSans(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.green)),
                Text('AI Coach siap digunakan. Key dikelola developer.',
                    style: GoogleFonts.plusJakartaSans(fontSize: 11, color: tx3, height: 1.4)),
              ])),
            ]),
          ),
        ] else ...[
          // Dev/self-hosted mode — user bisa input key sendiri
          Text('Belum ada key dari developer. Isi key kamu sendiri:',
              style: GoogleFonts.plusJakartaSans(fontSize: 11, color: tx3)),
          const SizedBox(height: 10),
          TextField(
            controller: keyCtrl,
            obscureText: !keyVisible,
            style: GoogleFonts.plusJakartaSans(fontSize: 13),
            decoration: InputDecoration(
              hintText: 'gsk_...',
              suffixIcon: IconButton(
                icon: Icon(keyVisible ? Icons.visibility_off_rounded : Icons.visibility_rounded, size: 18),
                onPressed: onToggleVisible,
              ),
            ),
            onChanged: (v) => prov.setGroqKey(v.trim()),
          ),
          const SizedBox(height: 8),
          Row(children: [
            Icon(Icons.info_outline_rounded, size: 12, color: tx3),
            const SizedBox(width: 5),
            Expanded(child: Text(
              'Gratis di console.groq.com/keys',
              style: GoogleFonts.plusJakartaSans(fontSize: 10, color: tx3),
            )),
          ]),
        ],
      ]),
    );
  }
}

class _ToggleRow extends StatelessWidget {
  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;
  const _ToggleRow({required this.label, required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) => Row(children: [
    Expanded(child: Text(label, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500))),
    Switch(value: value, onChanged: onChanged, activeColor: AppColors.accent),
  ]);
}

class _OutlineBtn extends StatelessWidget {
  final String label;
  final Color color;
  final VoidCallback onTap;
  const _OutlineBtn({required this.label, required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      height: 42,
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        border: Border.all(color: color.withOpacity(0.3)),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Center(child: Text(label, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: color))),
    ),
  );
}
