// classe item
class Item {
  final int? id;
  final int colecaoId;
  final String nome;
  final String descricao;
  final DateTime dataAquisicao;
  final double valor;
  final String condicao;
  final String? fotoPath;

  const Item({
    //required é que é realmente necessário - id (já é preenchido automáticamente) foto (não obrigatório) os outros (precisa)
    this.id,
    required this.colecaoId,
    required this.nome,
    required this.descricao,
    required this.dataAquisicao,
    required this.valor,
    required this.condicao,
    this.fotoPath,
  });

  //toMap
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'colecao_id': colecaoId,
      'nome': nome,
      'descricao': descricao,
      'data_aquisicao': dataAquisicao.toIso8601String(), // faz a data ficar certinha 
      'valor': valor,
      'condicao': condicao,
      'foto_path': fotoPath,
    };
  }

  //fromMap (precisa do factory)
  factory Item.fromMap(Map<String, dynamic> map) {
    return Item(
      id: map['id'] as int?,
      colecaoId: map['colecao_id'] as int,
      nome: map['nome'] as String,
      descricao: map['descricao'] as String,
      dataAquisicao: DateTime.parse(map['data_aquisicao'] as String),
      valor: (map['valor'] as num).toDouble(),
      condicao: map['condicao'] as String,
      fotoPath: map['foto_path'] as String?,
    );
  }

  Item copyWith({int? id, String? nome, String? descricao, double? valor, String? condicao, String? fotoPath}) {
    return Item(
      id: id ?? this.id,
      colecaoId: colecaoId,
      nome: nome ?? this.nome,
      descricao: descricao ?? this.descricao,
      dataAquisicao: dataAquisicao,
      valor: valor ?? this.valor,
      condicao: condicao ?? this.condicao,
      fotoPath: fotoPath ?? this.fotoPath,
    );
  }
}
//fiz com lista (estática e constante)
class CondicaoItem {
  static const List<String> valores = [
    'Mint', 'Excelente', 'Bom', 'Regular', 'Ruim',
  ];
}

//também com lista (estática e constante)
class TipoColecao {
  static const List<String> valores = [
    'Moedas', 'Selos', 'HQs', 'Cards', 'Figuras', 'Outro',
  ];
}