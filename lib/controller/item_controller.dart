import 'package:flutter/foundation.dart';
import '../service/service.dart';
import '../model/item.dart';

class ItemController extends ChangeNotifier {
  final DatabaseHelper _db = DatabaseHelper();

  List<Item> _itens = [];
  bool _carregando = false;
  String? _erro;

  List<Item> get itens => List.unmodifiable(_itens);
  bool get carregando => _carregando;
  String? get erro => _erro;

  // Soma direto da lista em memória — sem FutureBuilder, sem query extra
  double get valorTotal => _itens.fold(0.0, (soma, item) => soma + item.valor);

  Future<void> carregarItens(int colecaoId) async {
    _carregando = true;
    _erro = null;
    notifyListeners();

    try {
      _itens = await _db.buscarItensDaColecao(colecaoId);
    } catch (e) {
      _erro = e.toString();
    } finally {
      _carregando = false;
      notifyListeners();
    }
  }

  Future<bool> adicionarItem({
    required int colecaoId,
    required String nome,
    required String descricao,
    required DateTime dataAquisicao,
    required double valor,
    required String condicao,
    String? fotoPath,
  }) async {
    try {
      final item = Item(
        colecaoId: colecaoId,
        nome: nome.trim(),
        descricao: descricao.trim(),
        dataAquisicao: dataAquisicao,
        valor: valor,
        condicao: condicao,
        fotoPath: fotoPath,
      );
      final id = await _db.inserirItem(item);
      _itens.insert(0, item.copyWith(id: id)); // ← adiciona na lista local
      notifyListeners();
      return true;
    } catch (e) {
      _erro = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> atualizarItem(Item item) async {
    try {
      await _db.atualizarItem(item);
      final index = _itens.indexWhere((i) => i.id == item.id);
      if (index != -1) {
        _itens[index] = item;
        notifyListeners();
      }
      return true;
    } catch (e) {
      _erro = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> deletarItem(int id) async {
    try {
      await _db.deletarItem(id);
      _itens.removeWhere((i) => i.id == id);
      notifyListeners();
      return true;
    } catch (e) {
      _erro = e.toString();
      notifyListeners();
      return false;
    }
  }

  void limparErro() {
    _erro = null;
    notifyListeners();
  }

  void limpar() {
    _itens = [];
    notifyListeners();
  }

  
}