import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import '../models/usuario.dart';

class UsuarioService {
  String get _url => '${ApiConfig.baseUrl}/usuarios';

  static const Map<String, String> _headers = {
    'Accept': 'application/json',
    'Content-Type': 'application/json; charset=UTF-8',
  };

  Future<List<Usuario>> listar() async {
    final response = await http.get(Uri.parse(_url), headers: _headers);

    if (response.statusCode == 200) {
      final body = jsonDecode(utf8.decode(response.bodyBytes)) as List<dynamic>;
      return body
          .whereType<Map<String, dynamic>>()
          .map(Usuario.fromJson)
          .toList();
    }

    throw Exception('Erro ao buscar usuarios. Status: ${response.statusCode}');
  }

  Future<Usuario> criar(Usuario usuario) async {
    final response = await http.post(
      Uri.parse(_url),
      headers: _headers,
      body: jsonEncode(usuario.toJson()),
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      return Usuario.fromJson(
        jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>,
      );
    }

    throw Exception(
      'Erro ao cadastrar usuario. Status: ${response.statusCode}',
    );
  }
}
