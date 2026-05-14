class Usuario {
  final int? id;
  final String nome;
  final String email;
  final String? senha;

  const Usuario({this.id, required this.nome, required this.email, this.senha});

  factory Usuario.fromJson(Map<String, dynamic> json) {
    return Usuario(
      id: (json['id'] as num?)?.toInt(),
      nome: json['nome'] as String? ?? '',
      email: json['email'] as String? ?? '',
      senha: json['senha'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    final data = <String, dynamic>{'nome': nome, 'email': email};

    if (senha != null && senha!.isNotEmpty) {
      data['senha'] = senha;
    }

    return data;
  }
}
