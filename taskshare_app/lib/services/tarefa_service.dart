import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import '../models/tarefa.dart';

class TarefaService {
  String get _url => '${ApiConfig.baseUrl}/tarefas';

  static const Map<String, String> _headers = {
    'Accept': 'application/json',
    'Content-Type': 'application/json; charset=UTF-8',
  };

  Future<List<Tarefa>> listarTarefas() async {
    final response = await http.get(Uri.parse(_url), headers: _headers);

    if (response.statusCode == 200) {
      final dados =
          jsonDecode(utf8.decode(response.bodyBytes)) as List<dynamic>;
      return dados
          .whereType<Map<String, dynamic>>()
          .map(Tarefa.fromJson)
          .toList();
    }

    throw Exception('Erro ao buscar tarefas. Status: ${response.statusCode}');
  }

  Future<Tarefa> criar({
    required String titulo,
    required String descricao,
    required int donoId,
    String status = 'PENDENTE',
  }) async {
    final tarefa = Tarefa(titulo: titulo, descricao: descricao, status: status);

    final response = await http.post(
      Uri.parse(_url),
      headers: _headers,
      body: jsonEncode(tarefa.toJson(donoId: donoId)),
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      return Tarefa.fromJson(
        jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>,
      );
    }

    throw Exception('Erro ao cadastrar tarefa. Status: ${response.statusCode}');
  }

  Future<Tarefa> compartilhar({
    required int tarefaId,
    required int amigoId,
  }) async {
    final response = await http.put(
      Uri.parse('$_url/$tarefaId/compartilhar/$amigoId'),
      headers: _headers,
    );

    if (response.statusCode == 200) {
      return Tarefa.fromJson(
        jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>,
      );
    }

    throw Exception(
      'Erro ao compartilhar tarefa. Status: ${response.statusCode}',
    );
  }

  Future<Tarefa> atualizarStatus({
    required int tarefaId,
    required String status,
  }) async {
    final response = await http.patch(
      Uri.parse('$_url/$tarefaId/status'),
      headers: _headers,
      body: jsonEncode({'status': status}),
    );

    if (response.statusCode == 200) {
      return Tarefa.fromJson(
        jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>,
      );
    }

    throw Exception('Erro ao atualizar status. Status: ${response.statusCode}');
  }
}
