//model - colecao

class Colecao {
    //PRA LEMBRAR: o final é que só pode ser declarado uma vez, aqui seria algo tipo: criou a coleção? Agora ela sempre será assim
  final int? id;
  final String nome;
  final String descricao;
  final String tipo; // Selos, Moedas, HQs, etc.
  final DateTime dataCriacao;

  Colecao({
    this.id,
    required this.nome,
    required this.descricao,
    required this.tipo,
    DateTime? dataCriacao,
  }) : dataCriacao = dataCriacao ?? DateTime.now();

 //toMap
  Map<String, dynamic> toMap() {
  return {
    'id': id,
    'nome': nome,
    'descricao': descricao,
    'tipo': tipo,
    'data_criacao': dataCriacao.toIso8601String(), // faz a data ficar certa
  };
}
//fromMap
  factory Colecao.fromMap(Map<String, dynamic> map) {
    return Colecao(
      id: map['id'] as int?,
      nome: map['nome'] as String,
      descricao: map['descricao'] as String,
      tipo: map['tipo'] as String,
      dataCriacao: DateTime.parse(map['data_criacao'] as String),
    );
  }

  Colecao copyWith({int? id, String? nome, String? descricao, String? tipo}) {
  return Colecao(
    id: id ?? this.id,
    nome: nome ?? this.nome,
    descricao: descricao ?? this.descricao,
    tipo: tipo ?? this.tipo,
    dataCriacao: this.dataCriacao,
  );
}
}
