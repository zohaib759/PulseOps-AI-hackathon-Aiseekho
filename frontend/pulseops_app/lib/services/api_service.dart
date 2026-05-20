import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:file_picker/file_picker.dart';

/// API client for PulseOps FastAPI backend.
/// Default: Android emulator → 10.0.2.2:8000 | iOS sim → localhost | desktop → 127.0.0.1
class ApiService {
  // ignore: constant_identifier_names
  static const String baseUrl = String.fromEnvironment(
    'PULSEOPS_API',
    defaultValue: 'http://127.0.0.1:8000',
  );

  final http.Client _client = http.Client();

  Future<Map<String, dynamic>> getRoot() async {
    final r = await _client.get(Uri.parse(baseUrl));
    return jsonDecode(r.body) as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> getDashboard() async {
    final r = await _client.get(Uri.parse('$baseUrl/dashboard'));
    if (r.statusCode == 200) {
      return jsonDecode(r.body) as Map<String, dynamic>;
    }
    throw Exception('Dashboard fetch failed');
  }

  Future<Map<String, dynamic>> uploadFiles(List<PlatformFile> files) async {
    final req = http.MultipartRequest('POST', Uri.parse('$baseUrl/upload'));
    for (final f in files) {
      if (f.bytes != null) {
        req.files.add(http.MultipartFile.fromBytes('files', f.bytes!, filename: f.name));
      } else if (f.path != null) {
        req.files.add(await http.MultipartFile.fromPath('files', f.path!, filename: f.name));
      }
    }
    final streamed = await req.send();
    final body = await streamed.stream.bytesToString();
    if (streamed.statusCode >= 400) throw Exception(body);
    return jsonDecode(body) as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> analyze({bool simulateFailure = false}) async {
    final uri = Uri.parse('$baseUrl/analyze').replace(
      queryParameters: {'simulate_failure': simulateFailure.toString()},
    );
    final r = await _client.post(uri);
    if (r.statusCode >= 400) throw Exception(r.body);
    return jsonDecode(r.body) as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> simulate({
    String scenarioId = 'supplier_failure',
    bool injectFailure = true,
  }) async {
    final uri = Uri.parse('$baseUrl/simulate').replace(
      queryParameters: {
        'scenario_id': scenarioId,
        'inject_failure': injectFailure.toString(),
      },
    );
    final r = await _client.post(uri);
    if (r.statusCode >= 400) throw Exception(r.body);
    return jsonDecode(r.body) as Map<String, dynamic>;
  }

  Future<List<Map<String, dynamic>>> getLogs({int limit = 200}) async {
    final r = await _client.get(Uri.parse('$baseUrl/logs?limit=$limit'));
    final data = jsonDecode(r.body) as Map<String, dynamic>;
    return List<Map<String, dynamic>>.from(data['traces'] as List? ?? []);
  }

  Future<List<Map<String, dynamic>>> getScenarios() async {
    final r = await _client.get(Uri.parse('$baseUrl/scenarios'));
    final data = jsonDecode(r.body) as Map<String, dynamic>;
    return List<Map<String, dynamic>>.from(data['scenarios'] as List? ?? []);
  }
}
