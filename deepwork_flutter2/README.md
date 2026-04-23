# Magic DeepWork — Flutter Edition 🧠

Port lengkap dari `deepwork_magic_v5.html` ke Flutter Android.

---

## ✅ Fitur yang diport

| Fitur | Status |
|---|---|
| 6 tab navigasi (Dashboard, Magic, Projects, Tambah, Master, Settings) | ✅ |
| Dashboard dengan stats hari ini / 7 hari / 30 hari / total | ✅ |
| Donut chart distribusi fokus (fl_chart) | ✅ |
| Burndown chart 7 hari | ✅ |
| Project management (add/edit/delete/archive/unarchive) | ✅ |
| Task dengan timer (start/stop), kategori, aktivitas | ✅ |
| SubTask 3 level (Project → Task → SubTask) | ✅ |
| Drag reorder tasks | ✅ |
| Check/done task & subtask + konfeti animasi | ✅ |
| Catatan (notes) per task & subtask | ✅ |
| Arsip project (archived section collapsible) | ✅ |
| Magic AI Coach (Groq API llama-3.3-70b) | ✅ |
| AI generate task + subtask langsung | ✅ |
| Kirim task/subtask ke DeepWork dari Magic | ✅ |
| Master Activity (add/delete, warna, kategori) | ✅ |
| Dark / Light mode | ✅ |
| Sound toggle | ✅ |
| Global timer pill di AppBar | ✅ |
| Backup JSON (share) | ✅ |
| Restore JSON (file picker) | ✅ |
| Export CSV | ✅ |
| Reset semua data | ✅ |
| Persist ke SharedPreferences | ✅ |

---

## 🚀 Cara Run

### Prerequisites
```bash
# Flutter SDK 3.x
flutter --version

# Android SDK (API 21+)
flutter doctor
```

### 1. Clone / extract project
```bash
cd deepwork_flutter
```

### 2. Install dependencies
```bash
flutter pub get
```

### 3. Buat assets folder (wajib)
```bash
mkdir -p assets
touch assets/.gitkeep
```

### 4. Jalankan di Android
```bash
# Pastikan device/emulator terhubung
flutter devices

# Run
flutter run
```

### 5. Build APK
```bash
flutter build apk --release
# Output: build/app/outputs/flutter-apk/app-release.apk
```

---

## 🔑 Setup Groq API Key

1. Buka app → tab **Sett.** (Settings)
2. Paste API key Groq kamu di field "Groq API Key"
3. Gratis di: https://console.groq.com/keys
4. Key tersimpan otomatis di device

---

## 📁 Struktur Project

```
lib/
├── main.dart                    # Entry point + HomeShell + bottom nav
├── models/
│   └── models.dart              # Project, Task, SubTask, Note, MasterActivity, MagicResult
├── providers/
│   └── app_provider.dart        # Central state (ChangeNotifier)
├── services/
│   └── groq_service.dart        # Groq API HTTP call
├── utils/
│   └── theme.dart               # AppColors + ThemeData dark/light
├── widgets/
│   └── widgets.dart             # Reusable: AppCard, GradientButton, TimerChip, dll
└── screens/
    ├── dashboard_screen.dart    # Tab Dashboard
    ├── magic_screen.dart        # Tab Magic (AI Coach)
    ├── projects_screen.dart     # Tab Projects (full task tree)
    ├── forms.dart               # Semua bottom sheet forms
    └── master_settings_screen.dart  # Tab Master + Tab Settings
```

---

## 📦 Dependencies

```yaml
provider: ^6.1.1          # State management
shared_preferences: ^2.2.2 # Local storage
http: ^1.2.0              # Groq API calls
fl_chart: ^0.68.0         # Charts
path_provider: ^2.1.2     # File paths
share_plus: ^7.2.2        # Share files (backup/export)
file_picker: ^8.0.3       # Import JSON
confetti: ^0.7.0          # Animasi konfeti saat check task
uuid: ^4.3.3              # Generate unique IDs
intl: ^0.19.0             # Date formatting
```

---

## 💡 Tips

- Timer berjalan di background (app stay active), kalau app di-kill timer berhenti
- Data tersimpan di `SharedPreferences` — tidak hilang saat app restart
- Backup JSON sebelum uninstall app

---

## 🐛 Troubleshooting

**`flutter pub get` error package not found:**
```bash
flutter pub cache repair
flutter pub get
```

**Gradle build error:**
```bash
cd android && ./gradlew clean && cd ..
flutter clean && flutter pub get && flutter run
```

**File picker tidak muncul:**
Pastikan permission storage di AndroidManifest sudah benar (sudah ada di project ini).
