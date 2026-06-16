import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../model/colecao.dart';
import '../model/item.dart';

class DatabaseHelper {
  // singleton é o que permite apenas uma instância por vez
  static final DatabaseHelper _instance = DatabaseHelper._internal();

  DatabaseHelper._internal();
  factory DatabaseHelper() => _instance;

  // Conexão privada com o banco (para prática, banco é privado)
  Database? _database;

  // getter da conexão, verifica se existe ele já ou não sem precisar de if e else
  Future<Database> get database async {
    if (_database != null) return _database!; 
    _database = await _initDb();             
    return _database!;
  }

  Future<Database> _initDb() async {
    String path = join(await getDatabasesPath(), "colecoes_nerd.db");
    return await openDatabase(
      path,
      version: 2,
      
      // Criar tabelas do zero (caso o app seja limpo ou instalado do zero)
      onCreate: (db, version) async {
        await db.execute(
          '''CREATE TABLE usuarios(
            id       INTEGER PRIMARY KEY AUTOINCREMENT,
            usuario  TEXT UNIQUE NOT NULL,
            senha    TEXT NOT NULL)'''
        );

        await db.execute(
          '''CREATE TABLE colecoes(
            id           INTEGER PRIMARY KEY AUTOINCREMENT,
            nome         TEXT NOT NULL,
            descricao    TEXT NOT NULL,
            tipo         TEXT NOT NULL,
            data_criacao TEXT NOT NULL)''');

        await db.execute(
          '''CREATE TABLE itens(
            id                 INTEGER PRIMARY KEY AUTOINCREMENT,
            colecao_id         INTEGER NOT NULL,
            nome               TEXT NOT NULL,
            descricao          TEXT NOT NULL,
            data_aquisicao     TEXT NOT NULL,
            valor              REAL NOT NULL,
            condicao           TEXT NOT NULL,
            foto_path          TEXT,
            FOREIGN KEY(colecao_id) REFERENCES colecoes(id) ON DELETE CASCADE)''');
      },
      
      // Executa caso o emulador já tenha o banco na versão 1 rodando
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await db.execute(
            '''CREATE TABLE IF NOT EXISTS usuarios(
              id       INTEGER PRIMARY KEY AUTOINCREMENT,
              usuario  TEXT UNIQUE NOT NULL,
              senha    TEXT NOT NULL)'''
          );
        }
      },
      
      // Habilita o ON DELETE CASCADE
      onConfigure: (db) async => await db.execute("PRAGMA foreign_keys = ON"),
    );
  }

  // Métodos de autenticação

  // Inserir novo usuário (Cadastro)
  Future<int> inserirUsuario(String usuario, String senha) async {
    final db = await database;
    return await db.insert("usuarios", {
      "usuario": usuario,
      "senha": senha,
    });
  }

  // Buscar usuário e senha (Login)
  Future<bool> loginUsuario(String usuario, String senha) async {
    final db = await database;
    final List<Map<String, dynamic>> resultado = await db.query(
      "usuarios",
      where: "usuario = ? AND senha = ?",
      whereArgs: [usuario, senha],
    );
    return resultado.isNotEmpty;
  }

  // Verificar se o nome de usuário já existe no cadastro
  Future<bool> usuarioExiste(String usuario) async {
    final db = await database;
    final List<Map<String, dynamic>> resultado = await db.query(
      "usuarios",
      where: "usuario = ?",
      whereArgs: [usuario],
    );
    return resultado.isNotEmpty;
  }

  //Para as coleções
  Future<int> inserirColecao(Colecao colecao) async =>
      (await database).insert("colecoes", colecao.toMap()..remove('id'));

  Future<List<Colecao>> buscarTodasColecoes() async {
    final List<Map<String, dynamic>> maps =
        await (await database).query("colecoes", orderBy: "data_criacao DESC");
    return List.generate(maps.length, (i) => Colecao.fromMap(maps[i]));
  }

  Future<int> atualizarColecao(Colecao colecao) async =>
      (await database).update(
        "colecoes",
        colecao.toMap(),
        where: "id = ?",
        whereArgs: [colecao.id],
      );

  Future<int> deletarColecao(int id) async =>
      (await database).delete("colecoes", where: "id = ?", whereArgs: [id]);

  //Para os itens

  Future<int> inserirItem(Item item) async =>
      (await database).insert("itens", item.toMap()..remove('id'));

  Future<List<Item>> buscarItensDaColecao(int colecaoId) async {
    final List<Map<String, dynamic>> maps =
        await (await database).query(
          "itens",
          where: "colecao_id = ?",
          whereArgs: [colecaoId],
          orderBy: "data_aquisicao DESC",
        );
    return List.generate(maps.length, (i) => Item.fromMap(maps[i]));
  }

  Future<int> atualizarItem(Item item) async =>
      (await database).update(
        "itens",
        item.toMap(),
        where: "id = ?",
        whereArgs: [item.id],
      );

  Future<int> deletarItem(int id) async =>
      (await database).delete("itens", where: "id = ?", whereArgs: [id]);
}