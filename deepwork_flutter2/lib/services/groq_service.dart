import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;
import '../models/models.dart';

// ─────────────────────────────────────────────────────────────────────────────
// GroqService
//
// API key priority:
//   1. .env file  → GROQ_API_KEY  (untuk production / monetize)
//   2. user input → fallback kalau .env kosong (dev mode)
//
// Strategi monetisasi:
//   - Kamu isi GROQ_API_KEY di .env sebelum build APK
//   - User tidak perlu isi key sendiri
//   - Key tidak exposed di UI
//   - Kalau mau rate-limit per user → tambahkan backend proxy
// ─────────────────────────────────────────────────────────────────────────────
class GroqService {
  // Baca dari .env, fallback ke string kosong
  static String get _envKey =>
      dotenv.env['GROQ_API_KEY'] ?? '';

  static String get _model =>
      dotenv.env['GROQ_MODEL'] ?? 'llama-3.3-70b-versatile';

  static const _url = 'https://api.groq.com/openai/v1/chat/completions';

  /// Resolve key: env key takes priority over user-provided key
  static String _resolveKey(String? userKey) {
    final env = _envKey.trim();
    // .env key ada dan valid → pakai .env (production mode)
    if (env.isNotEmpty && env != 'gsk_YourKeyHere' && env.startsWith('gsk_')) {
      return env;
    }
    // Fallback ke user key (dev/self-hosted mode)
    final user = (userKey ?? '').trim();
    return user;
  }

  // userKey = null artinya pakai mode production (.env only)
  static Future<MagicResult> analyze(String problem, {String? userKey}) async {
    final key = _resolveKey(userKey);

    if (key.isEmpty) {
      throw Exception(
        'Groq API Key tidak ditemukan.\n'
        'Hubungi developer atau isi key di Pengaturan.',
      );
    }

    final client = http.Client();
    try {
      final request = http.Request('POST', Uri.parse(_url))
        ..headers.addAll({
          'Authorization': 'Bearer $key',
          'Content-Type':  'application/json; charset=utf-8',
          'Accept':        'application/json',
        })
        ..body = jsonEncode({
          'model':           _model,
          'messages':        [{'role': 'user', 'content': _buildPrompt(problem)}],
          'temperature':     0.4,
          'max_tokens':      3000,
          'response_format': {'type': 'json_object'},
        });

      final streamed = await client.send(request).timeout(
        const Duration(seconds: 60),
        onTimeout: () => throw TimeoutException(
          'Koneksi timeout. Periksa koneksi internet kamu.'),
      );

      final body = await streamed.stream.bytesToString();

      if (streamed.statusCode == 401) {
        throw Exception('API Key tidak valid. Hubungi developer.');
      }
      if (streamed.statusCode == 429) {
        throw Exception('Rate limit tercapai. Tunggu sebentar lalu coba lagi.');
      }
      if (streamed.statusCode != 200) {
        throw Exception('Error ${streamed.statusCode}: $body');
      }

      final data    = jsonDecode(body) as Map<String, dynamic>;
      final content = data['choices'][0]['message']['content'] as String;
      final clean   = content
          .replaceAll('```json', '')
          .replaceAll('```', '')
          .trim();
      final parsed  = jsonDecode(clean) as Map<String, dynamic>;

      // Normalise: pastikan subtasks selalu ada
      if (parsed['quickwin_tasks'] != null) {
        for (final t in (parsed['quickwin_tasks'] as List)) {
          t['subtasks'] ??= [];
        }
      }

      return MagicResult.fromJson(parsed);

    } on SocketException catch (e) {
      throw Exception('Tidak bisa konek ke internet: ${e.message}');
    } on TimeoutException catch (e) {
      throw Exception(e.message ?? 'Request timeout');
    } on HandshakeException catch (e) {
      throw Exception('SSL error: ${e.message}. Coba restart app.');
    } finally {
      client.close();
    }
  }

  static String _buildPrompt(String problem) => '''Kamu adalah seorang coach dan konsultan produktivitas untuk millenial yang hangat dan juga teman baik user. User memiliki masalah: "$problem"

Bantu user dengan nada yang bijak dan friendly dengan format JSON EXACT berikut. JANGAN tambahkan teks apapun di luar JSON.

{
  "definisi_masalah": "string 150-170 kata, nada coach yang peduli, identifikasi akar masalah",
  "strategi_gap": "string 150-170 kata, goal ideal + gap analysis + 1 insight menarik",
  "tujuan_utama": ["tujuan 1","tujuan 2","tujuan 3"],
  "quickwin_tasks": [
    {
      "task": "aksi konkret minimal 10 kata relevan tujuan",
      "duration_minutes": 30,
      "subtasks": [
        {"name": "langkah mikro 1 spesifik", "duration_minutes": 10},
        {"name": "langkah mikro 2 spesifik", "duration_minutes": 10},
        {"name": "langkah mikro 3 spesifik", "duration_minutes": 10}
      ]
    }
  ]
}

ATURAN: 3-5 tujuan. 5-7 tasks. Setiap task WAJIB punya 2-4 subtasks. Bahasa Indonesia natural.''';

  /// Cek apakah .env key sudah dikonfigurasi (untuk UI info)
  static bool get isEnvKeyConfigured {
    final k = _envKey.trim();
    return k.isNotEmpty && k.startsWith('gsk_') && k != 'gsk_YourKeyHere';
  }
}
