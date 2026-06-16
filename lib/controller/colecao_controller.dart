// lib/controllers/colecao_controller.dart

import 'package:flutter/foundation.dart';
import '../service/service.dart';
import '../model/colecao.dart';

class ColecaoController extends ChangeNotifier {
  final DatabaseHelper _db = DatabaseHelper();

  List<Colecao> _colecoes = [];
  bool _carregando = false;
  String? _erro;

  List<Colecao> get colecoes => List.unmodifiable(_colecoes);
  bool get carregando => _carregando;
  String? get erro => _erro;

  Future<void> carregarColecoes() async {
    _carregando = true;
    _erro = null;
    notifyListeners();

    try {
      _colecoes = await _db.buscarTodasColecoes();
    } catch (e) {
      _erro = e.toString();
    } finally {
      _carregando = false;
      notifyListeners();
    }
  }

  Future<bool> adicionarColecao({
    required String nome,
    required String descricao,
    required String tipo,
  }) async {
    try {
      final colecao = Colecao(
        nome: nome.trim(),
        descricao: descricao.trim(),
        tipo: tipo,
      );
      final id = await _db.inserirColecao(colecao);
      final nova = colecao.copyWith(id: id);
      _colecoes.insert(0, nova);
      notifyListeners();
      return true;
    } catch (e) {
      _erro = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> atualizarColecao(Colecao colecao) async {
    try {
      await _db.atualizarColecao(colecao);
      final index = _colecoes.indexWhere((c) => c.id == colecao.id);
      if (index != -1) {
        _colecoes[index] = colecao;
        notifyListeners();
      }
      return true;
    } catch (e) {
      _erro = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> deletarColecao(int id) async {
    try {
      await _db.deletarColecao(id);
      _colecoes.removeWhere((c) => c.id == id);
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
}
