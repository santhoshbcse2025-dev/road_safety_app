import 'dart:convert';
import 'package:http/http.dart' as http;

class AgentResponse {
  final String handledBy;
  final String response;

  AgentResponse({required this.handledBy, required this.response});

  factory AgentResponse.fromJson(Map<String, dynamic> json) {
    return AgentResponse(
      handledBy: json['handled_by'] ?? 'Unknown',
      response: json['response'] ?? '',
    );
  }
}

class AgentService {
  // Windows desktop + server on same machine -> localhost works directly.
  static const String _baseUrl = 'http://localhost:8000';

  /// Send free-text input (e.g. chat message, transcribed speech) to the swarm.
  static Future<AgentResponse> decide({
    String input = '',
    Map<String, dynamic>? sensorData,
  }) async {
    final uri = Uri.parse('$_baseUrl/decide');

    try {
      final res = await http
          .post(
            uri,
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'input': input,
              'sensor_data': sensorData ?? {},
            }),
          )
          .timeout(const Duration(seconds: 10));

      if (res.statusCode == 200) {
        return AgentResponse.fromJson(jsonDecode(res.body));
      } else {
        return AgentResponse(
          handledBy: 'Error',
          response: 'Server returned ${res.statusCode}',
        );
      }
    } catch (e) {
      return AgentResponse(
        handledBy: 'Error',
        response: 'Could not reach agent server: $e',
      );
    }
  }

  /// Quick health check, e.g. to show a "server connected" indicator.
  static Future<bool> isServerHealthy() async {
    try {
      final res = await http
          .get(Uri.parse('$_baseUrl/health'))
          .timeout(const Duration(seconds: 5));
      return res.statusCode == 200;
    } catch (_) {
      return false;
    }
  }
}