import 'dart:convert';
import 'package:http/http.dart' as http;

/// URL base de la API Node.js + Express
/// Cambia esta IP si usas un emulador Android (usa 10.0.2.2) o un dispositivo real
const String _baseUrl = 'http://localhost:5000/api';

/// Cliente HTTP compartido
final http.Client _client = http.Client();

/// Lanza una excepción si la respuesta no es exitosa
void _validarRespuesta(http.Response response) {
  if (response.statusCode >= 400) {
    final body = jsonDecode(response.body) as Map<String, dynamic>?;
    throw Exception(body?['error'] ?? 'Error ${response.statusCode}');
  }
}

/// POST genérico
Future<Map<String, dynamic>> post(String path, {Map<String, dynamic>? body}) async {
  final uri = Uri.parse('$_baseUrl$path');
  final response = await _client.post(
    uri,
    headers: {'Content-Type': 'application/json'},
    body: body != null ? jsonEncode(body) : null,
  );
  _validarRespuesta(response);
  return jsonDecode(response.body) as Map<String, dynamic>;
}

/// GET genérico
Future<Map<String, dynamic>> get(String path) async {
  final uri = Uri.parse('$_baseUrl$path');
  final response = await _client.get(uri);
  _validarRespuesta(response);
  return jsonDecode(response.body) as Map<String, dynamic>;
}

/// PUT genérico
Future<Map<String, dynamic>> put(String path, {Map<String, dynamic>? body}) async {
  final uri = Uri.parse('$_baseUrl$path');
  final response = await _client.put(
    uri,
    headers: {'Content-Type': 'application/json'},
    body: body != null ? jsonEncode(body) : null,
  );
  _validarRespuesta(response);
  return jsonDecode(response.body) as Map<String, dynamic>;
}

/// PATCH genérico
Future<Map<String, dynamic>> patch(String path, {Map<String, dynamic>? body}) async {
  final uri = Uri.parse('$_baseUrl$path');
  final response = await _client.patch(
    uri,
    headers: {'Content-Type': 'application/json'},
    body: body != null ? jsonEncode(body) : null,
  );
  _validarRespuesta(response);
  return jsonDecode(response.body) as Map<String, dynamic>;
}

/// DELETE genérico
Future<Map<String, dynamic>> delete(String path) async {
  final uri = Uri.parse('$_baseUrl$path');
  final response = await _client.delete(uri);
  _validarRespuesta(response);
  return jsonDecode(response.body) as Map<String, dynamic>;
}