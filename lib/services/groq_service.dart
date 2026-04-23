import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../models/models.dart';

class GroqService {
  static const _model = 'llama-3.3-70b-versatile';
  static const _url   = 'https://api.groq.com/openai/v1/chat/completions';

  final String apiKey;
  GroqService(this.apiKey);

  Future<MagicResult> analyze(String problem) async {
    if (apiKey.trim().isEmpty) {
      throw Exception('Groq API Key belum diisi di tab Pengaturan.');
    }

    final prompt = _buildPrompt(problem);

    // Use a dedicated client with timeout — fixes Android SSL/timeout issues
    final client = http.Client();
    try {
      final request = http.Request('POST', Uri.parse(_url))
        ..headers.addAll({
          'Authorization': 'Bearer $apiKey',
          'Content-Type': 'application/json; charset=utf-8',
          'Accept': 'application/json',
        })
        ..body = jsonEncode({
          'model': _model,
          'messages': [{'role': 'user', 'content': prompt}],
          'temperature': 0.4,
          'max_tokens': 3000,
          'response_format': {'type': 'json_object'},
        });

      final streamed = await client.send(request).timeout(
        const Duration(seconds: 60),
        onTimeout: () => throw TimeoutException('Koneksi timeout. Cek internet kamu.'),
      );

      final body = await streamed.stream.bytesToString();

      if (streamed.statusCode == 401) {
        throw Exception('API Key tidak valid. Cek di console.groq.com/keys');
      }
      if (streamed.statusCode == 429) {
        throw Exception('Rate limit Groq. Tunggu sebentar lalu coba lagi.');
      }
      if (streamed.statusCode != 200) {
        throw Exception('Error ${streamed.statusCode}: $body');
      }

      final data    = jsonDecode(body) as Map<String, dynamic>;
      final content = data['choices'][0]['message']['content'] as String;
      final clean   = content.replaceAll('```json', '').replaceAll('```', '').trim();
      final parsed  = jsonDecode(clean) as Map<String, dynamic>;

      // Normalise subtasks
      if (parsed['quickwin_tasks'] != null) {
        for (final t in (parsed['quickwin_tasks'] as List)) {
          if (t['subtasks'] == null) t['subtasks'] = [];
        }
      }
      return MagicResult.fromJson(parsed);

    } on SocketException catch (e) {
      throw Exception('Tidak bisa terhubung ke internet: ${e.message}');
    } on TimeoutException catch (e) {
      throw Exception(e.message ?? 'Request timeout');
    } on HandshakeException catch (e) {
      throw Exception('SSL error: ${e.message}. Coba restart app.');
    } finally {
      client.close();
    }
  }

  String _buildPrompt(String problem) => '''Kamu adalah seorang coach dan konsultan produktivitas untuk millenial yang hangat dan juga teman baik user. User memiliki masalah: "$problem"

Bantu user dengan nada yang bijak dan friendly dengan format JSON EXACT berikut. JANGAN tambahkan teks apapun di luar JSON.

{
  "definisi_masalah": "string — 150-170 kata. Tulis dengan nada seperti coach yang peduli. Definisikan ulang masalah user dengan cara yang memberdayakan. uji pernyataan user dan berikan pendapat terbaikmu.- Mulai dengan empati
   - Validasi perasaan user
   - Identifikasi 2-3 akar masalah sebenarnya (bukan gejalanya)
   - Gunakan bahasa sehari-hari, hindari jargon kaku",
  "strategi_gap": "string — 150-170 kata. Jelaskan goals yang harus dituju serta berikan 1 framework strategi yg relevan untuk mencapainya.
   - Kasih 1 insight menarik yang mungkin belum user sadari",
  "tujuan_utama": ["string — tujuan 1 relevan dengan strategi_gap","string — tujuan 2 relevan dengan strategi_gap","string — tujuan 3 relevan dengan strategi_gap", "string - tujuan 4 - relevan dengan strategi_gap", "string - tujuan 5 relevan dengan strategi_gap"],
  "quickwin_tasks": [
    {
      "task": "aksi konkret dalam 10 kata atau lebih, relevan tujuan_utama",
      "duration_minutes": 30,
      "subtasks": [
        {"name": "langkah mikro pertama yang spesifik dan actionable", "duration_minutes": 10},
        {"name": "langkah mikro kedua yang spesifik dan actionable", "duration_minutes": 10},
        {"name": "langkah mikro ketiga yang spesifik dan actionable", "duration_minutes": 10}
      ]
    }
  ]
}

ATURAN PENTING:
- 3-5 tujuan utama
- 5-7 quickwin_tasks
- Setiap task minimal 10 kata, durasi 20-120 menit
- Setiap task WAJIB punya 2-4 subtasks yang merupakan langkah mikro konkret dari task tersebut
- Total durasi subtasks harus = duration_minutes task induknya
- Subtask harus spesifik, actionable, bukan generic (hindari "riset", "review", "buat")
- Gunakan bahasa Indonesia yang natural`;''';
}
