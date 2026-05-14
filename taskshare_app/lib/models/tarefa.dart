import 'usuario.dart';

class Tarefa {
  static const List<String> statusOptions = [
    'PENDENTE',
    'EM_ANDAMENTO',
    'CONCLUIDA',
  ];

  final int? id;
  final String titulo;
  final String descricao;
  final String status;
  final Usuario? dono;
  final List<Usuario> amigos;

  const Tarefa({
    this.id,
    required this.titulo,
    required this.descricao,
    this.status = 'PENDENTE',
    this.dono,
    this.amigos = const [],
  });

  factory Tarefa.fromJson(Map<String, dynamic> json) {
    return Tarefa(
      id: (json['id'] as num?)?.toInt(),
      titulo: json['titulo'] as String? ?? 'Sem titulo',
      descricao: json['descricao'] as String? ?? '',
      status: json['status'] as String? ?? 'PENDENTE',
      dono: _usuarioFromJson(json['dono']),
      amigos: _usuariosFromJson(json['amigos']),
    );
  }

  Map<String, dynamic> toJson({int? donoId}) {
    final data = <String, dynamic>{
      'titulo': titulo,
      'descricao': descricao,
      'status': status,
    };

    final idDono = donoId ?? dono?.id;
    if (idDono != null) {
      data['dono'] = {'id': idDono};
    }

    return data;
  }

  static Usuario? _usuarioFromJson(dynamic value) {
    if (value is Map<String, dynamic>) {
      return Usuario.fromJson(value);
    }
    return null;
  }

  static List<Usuario> _usuariosFromJson(dynamic value) {
    if (value is! List) {
      return const [];
    }

    return value
        .whereType<Map<String, dynamic>>()
        .map(Usuario.fromJson)
        .toList();
  }
}
