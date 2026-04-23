import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'providers/app_provider.dart';
import 'utils/theme.dart';
import 'screens/dashboard_screen.dart';
import 'screens/magic_screen.dart';
import 'screens/projects_screen.dart';
import 'screens/pomodoro_screen.dart';
import 'screens/master_settings_screen.dart';
import 'screens/splash_screen.dart';
import 'screens/analytics_screen.dart';
import 'screens/forms.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Load .env file — contains GROQ_API_KEY for production
  await dotenv.load(fileName: '.env').catchError((_) {
    // .env tidak wajib ada — fallback ke user key di settings
  });
  SystemChrome.setPreferredOrientations(
      [DeviceOrientation.portraitUp, DeviceOrientation.portraitDown]);
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
    systemNavigationBarColor: Color(0xFF111827),
    systemNavigationBarIconBrightness: Brightness.light,
  ));
  final prov = AppProvider();
  await prov.load();
  runApp(ChangeNotifierProvider.value(value: prov, child: const DeepWorkApp()));
}

class DeepWorkApp extends StatelessWidget {
  const DeepWorkApp({super.key});
  @override
  Widget build(BuildContext context) {
    final prov = context.watch<AppProvider>();
    return MaterialApp(
      title: 'Magic DeepWork',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: prov.themeMode,
      home: const _AppEntry(),
    );
  }
}


// ─────────────────────────────────────────────────────────────────────────────
// App entry — shows SplashScreen first, then HomeShell
// ─────────────────────────────────────────────────────────────────────────────
class _AppEntry extends StatefulWidget {
  const _AppEntry();
  @override State<_AppEntry> createState() => _AppEntryState();
}

class _AppEntryState extends State<_AppEntry> {
  bool _ready = false;

  @override
  Widget build(BuildContext context) {
    if (!_ready) {
      return SplashScreen(onComplete: () => setState(() => _ready = true));
    }
    return const HomeShell();
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// 5-tab shell
// Tab 0 → Dashboard (Overview + Analytics combined, tab inside)
// Tab 1 → Magic
// Tab 2 → Pomodoro / Focus
// Tab 3 → Projects (includes Add Task button inside)
// Tab 4 → Settings (includes Master Activity inside)
// ─────────────────────────────────────────────────────────────────────────────
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});
  @override State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell>
    with WidgetsBindingObserver {
  int _idx = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  /// Dipanggil saat app kembali dari background (layar menyala lagi)
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      // Recalculate pomodoro dari wall-clock deadline
      context.read<AppProvider>().resumePomodoro();
    }
  }

  static final _pages = [
    const DashboardTabShell(),  // 0 — Overview + Analytics tabs inside
    const MagicScreen(),        // 1
    const PomodoroScreen(),     // 2
    const ProjectsTabShell(),   // 3 — Projects + Add Task tabs inside
    const SettingsTabShell(),   // 4 — Settings + Master tabs inside
  ];

  static const _navDests = [
    NavigationDestination(
      icon: Icon(Icons.bar_chart_rounded),
      selectedIcon: Icon(Icons.bar_chart_rounded),
      label: 'Overview',
    ),
    NavigationDestination(
      icon: Icon(Icons.auto_awesome_rounded),
      selectedIcon: Icon(Icons.auto_awesome_rounded),
      label: 'Magic',
    ),
    NavigationDestination(
      icon: Icon(Icons.timer_rounded),
      selectedIcon: Icon(Icons.timer_rounded),
      label: 'Fokus',
    ),
    NavigationDestination(
      icon: Icon(Icons.folder_open_rounded),
      selectedIcon: Icon(Icons.folder_rounded),
      label: 'Projects',
    ),
    NavigationDestination(
      icon: Icon(Icons.settings_outlined),
      selectedIcon: Icon(Icons.settings_rounded),
      label: 'Settings',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final prov   = context.watch<AppProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: _buildAppBar(prov, isDark),
      body: Stack(children: [
        if (isDark) _AmbientGlow(tabIndex: _idx),
        IndexedStack(index: _idx, children: _pages),
      ]),
      bottomNavigationBar: _buildNav(isDark),
    );
  }

  PreferredSizeWidget _buildAppBar(AppProvider prov, bool isDark) {
    final surfBg = isDark ? AppColors.bgDark : AppColors.bgLight;
    final border = isDark ? AppColors.borderDark : AppColors.borderLight;

    return AppBar(
      backgroundColor: surfBg,
      titleSpacing: 16,
      title: Row(children: [
        Container(
          width: 36, height: 36,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
                colors: AppColors.gradientPrimary,
                begin: Alignment.topLeft, end: Alignment.bottomRight),
            borderRadius: BorderRadius.circular(11),
            boxShadow: [BoxShadow(
              color: AppColors.accent.withOpacity(0.38), blurRadius: 12, offset: const Offset(0, 3))],
          ),
          child: const Icon(Icons.psychology_rounded, color: Colors.white, size: 20),
        ),
        const SizedBox(width: 10),
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          ShaderMask(
            shaderCallback: (r) => const LinearGradient(
              colors: [AppColors.accent, AppColors.accentCyan],
            ).createShader(r),
            child: Text('Magic Deepwork',
                style: AppTypography.brand(14).copyWith(color: Colors.white)),
          ),
          Text('AI PRODUCTIVITY',
              style: GoogleFonts.jetBrainsMono(
                  fontSize: 7, color: isDark ? AppColors.text3Dark : AppColors.text3Light,
                  letterSpacing: 1.8)),
        ]),
      ]),
      actions: [
        // Task timer pill
        if (prov.isTimerRunning)
          GestureDetector(
            onTap: () => setState(() => _idx = 3),
            child: Container(
              margin: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
              padding: const EdgeInsets.symmetric(horizontal: 10),
              decoration: BoxDecoration(
                gradient: const LinearGradient(colors: [AppColors.accent, AppColors.accentCyan]),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [BoxShadow(color: AppColors.accent.withOpacity(0.4), blurRadius: 10)],
              ),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                const Icon(Icons.timer_rounded, color: Colors.white, size: 12),
                const SizedBox(width: 4),
                Text(prov.currentTimerLabel,
                    style: AppTypography.monoTimer(Colors.white, 11)),
              ]),
            ).animate(onPlay: (c) => c.repeat())
             .shimmer(duration: 2.seconds, color: Colors.white20),
          ),

        // Pomodoro pill
        if (prov.pomodoroActive)
          GestureDetector(
            onTap: () => setState(() => _idx = 2),
            child: Container(
              margin: const EdgeInsets.symmetric(vertical: 10, horizontal: 2),
              padding: const EdgeInsets.symmetric(horizontal: 10),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                    colors: prov.pomodoroIsBreak
                        ? AppColors.gradientSuccess
                        : [AppColors.orange, AppColors.accent4]),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                Text(prov.pomodoroIsBreak ? '☕' : '🍅',
                    style: const TextStyle(fontSize: 11)),
                const SizedBox(width: 4),
                Text(prov.pomodoroLabel,
                    style: AppTypography.monoTimer(Colors.white, 11)),
              ]),
            ),
          ),

        // Theme toggle
        Padding(
          padding: const EdgeInsets.only(right: 10),
          child: GestureDetector(
            onTap: prov.toggleTheme,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 280),
              width: 36, height: 36,
              decoration: BoxDecoration(
                color: isDark ? AppColors.surface2Dark : AppColors.surface2Light,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: isDark ? AppColors.borderDark : AppColors.borderLight),
              ),
              child: Icon(
                isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
                size: 16,
                color: isDark ? AppColors.accent5 : AppColors.accent2OnLight,
              ),
            ),
          ),
        ),
      ],
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(0.5),
        child: Container(height: 0.5, color: border.withOpacity(0.5)),
      ),
    );
  }

  Widget _buildNav(bool isDark) => Container(
    decoration: BoxDecoration(
      color: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
      border: Border(top: BorderSide(
        color: isDark ? AppColors.borderDark : AppColors.borderLight,
        width: 0.5,
      )),
      boxShadow: isDark
          ? [const BoxShadow(color: Color(0x55000000), blurRadius: 20, offset: Offset(0, -3))]
          : [BoxShadow(color: AppColors.borderLight.withOpacity(0.5), blurRadius: 10, offset: const Offset(0, -2))],
    ),
    child: NavigationBar(
      selectedIndex: _idx,
      onDestinationSelected: (i) => setState(() => _idx = i),
      destinations: _navDests,
      backgroundColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      shadowColor: Colors.transparent,
      animationDuration: const Duration(milliseconds: 260),
      labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
    ),
  );
}

// ─────────────────────────────────────────────────────────────────────────────
// Tab shell: Dashboard (Overview + Analytics)
// ─────────────────────────────────────────────────────────────────────────────
class DashboardTabShell extends StatefulWidget {
  const DashboardTabShell({super.key});
  @override State<DashboardTabShell> createState() => _DashboardTabShellState();
}

class _DashboardTabShellState extends State<DashboardTabShell>
    with SingleTickerProviderStateMixin {
  late TabController _tc;
  @override void initState() { super.initState(); _tc = TabController(length: 2, vsync: this); }
  @override void dispose() { _tc.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Column(children: [
      _InnerTabBar(
        controller: _tc,
        isDark: isDark,
        tabs: const ['📊 Overview', '📈 Analytics'],
      ),
      Expanded(
        child: TabBarView(
          controller: _tc,
          physics: const ClampingScrollPhysics(),
          children: const [DashboardScreen(), AnalyticsScreen()],
        ),
      ),
    ]);
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Tab shell: Projects (Projects list + Add Task)
// ─────────────────────────────────────────────────────────────────────────────
class ProjectsTabShell extends StatefulWidget {
  const ProjectsTabShell({super.key});
  @override State<ProjectsTabShell> createState() => _ProjectsTabShellState();
}

class _ProjectsTabShellState extends State<ProjectsTabShell>
    with SingleTickerProviderStateMixin {
  late TabController _tc;
  @override void initState() { super.initState(); _tc = TabController(length: 2, vsync: this); }
  @override void dispose() { _tc.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Column(children: [
      _InnerTabBar(
        controller: _tc,
        isDark: isDark,
        tabs: const ['📋 Projects', '➕ Tambah'],
      ),
      Expanded(
        child: TabBarView(
          controller: _tc,
          physics: const ClampingScrollPhysics(),
          children: const [ProjectsScreen(), AddTaskScreen()],
        ),
      ),
    ]);
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Tab shell: Settings (Settings + Master Activity)
// ─────────────────────────────────────────────────────────────────────────────
class SettingsTabShell extends StatefulWidget {
  const SettingsTabShell({super.key});
  @override State<SettingsTabShell> createState() => _SettingsTabShellState();
}

class _SettingsTabShellState extends State<SettingsTabShell>
    with SingleTickerProviderStateMixin {
  late TabController _tc;
  @override void initState() { super.initState(); _tc = TabController(length: 2, vsync: this); }
  @override void dispose() { _tc.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Column(children: [
      _InnerTabBar(
        controller: _tc,
        isDark: isDark,
        tabs: const ['⚙️ Settings', '🎯 Master'],
      ),
      Expanded(
        child: TabBarView(
          controller: _tc,
          physics: const ClampingScrollPhysics(),
          children: const [SettingsScreen(), MasterScreen()],
        ),
      ),
    ]);
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Inner tab bar — minimal pill style
// ─────────────────────────────────────────────────────────────────────────────
class _InnerTabBar extends StatelessWidget {
  final TabController controller;
  final bool isDark;
  final List<String> tabs;
  const _InnerTabBar({required this.controller, required this.isDark, required this.tabs});

  @override
  Widget build(BuildContext context) {
    final bg      = isDark ? AppColors.surfaceDark : AppColors.surfaceLight;
    final border  = isDark ? AppColors.borderDark  : AppColors.borderLight;

    return Container(
      color: bg,
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
      child: Column(children: [
        TabBar(
          controller: controller,
          indicator: BoxDecoration(
            gradient: const LinearGradient(colors: AppColors.gradientPrimary),
            borderRadius: BorderRadius.circular(10),
            boxShadow: [BoxShadow(color: AppColors.accent.withOpacity(0.25), blurRadius: 8)],
          ),
          indicatorSize: TabBarIndicatorSize.tab,
          dividerColor: Colors.transparent,
          labelPadding: EdgeInsets.zero,
          labelStyle: GoogleFonts.plusJakartaSans(fontSize: 12, fontWeight: FontWeight.w700),
          unselectedLabelStyle: GoogleFonts.plusJakartaSans(fontSize: 12, fontWeight: FontWeight.w500),
          labelColor: Colors.white,
          unselectedLabelColor: isDark ? AppColors.text2Dark : AppColors.text2Light,
          tabs: tabs.map((t) => Tab(height: 36, text: t)).toList(),
        ),
        Container(height: 0.5, margin: const EdgeInsets.only(top: 8), color: border.withOpacity(0.4)),
      ]),
    );
  }
}

// ── Ambient glow ──────────────────────────────────────────────────────────────
class _AmbientGlow extends StatelessWidget {
  final int tabIndex;
  const _AmbientGlow({required this.tabIndex});

  Color get _c {
    switch (tabIndex) {
      case 2: return AppColors.orange.withOpacity(0.045);
      case 1: return AppColors.magic.withOpacity(0.04);
      case 3: return AppColors.accent.withOpacity(0.035);
      default: return AppColors.accent2.withOpacity(0.025);
    }
  }

  @override
  Widget build(BuildContext context) => AnimatedContainer(
    duration: const Duration(milliseconds: 500),
    curve: Curves.easeInOut,
    decoration: BoxDecoration(gradient: RadialGradient(
      center: const Alignment(0, -0.6), radius: 1.3,
      colors: [_c, Colors.transparent],
    )),
  );
}
