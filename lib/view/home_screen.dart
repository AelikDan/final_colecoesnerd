import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../controller/colecao_controller.dart';
import '../controller/theme_controller.dart'; 
import '../model/colecao.dart';
import '../model/item.dart';
import 'colecao_screen.dart';
import 'login_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ColecaoController>().carregarColecoes();
    });
  }

  void _abrirForm(BuildContext context, [Colecao? colecao]) {
    final nomeCtrl = TextEditingController(text: colecao?.nome);
    final descCtrl = TextEditingController(text: colecao?.descricao);
    String tipoSelecionado = colecao?.tipo ?? TipoColecao.valores.first;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => Padding(
        padding: EdgeInsets.only(
          left: 16, right: 16, top: 16,
          bottom: MediaQuery.of(context).viewInsets.bottom + 16,
        ),
        child: StatefulBuilder(
          builder: (context, setModalState) => Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(colecao == null ? 'Nova Coleção' : 'Editar Coleção',
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              TextField(controller: nomeCtrl, decoration: const InputDecoration(labelText: 'Nome')),
              TextField(controller: descCtrl, decoration: const InputDecoration(labelText: 'Descrição')),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                value: tipoSelecionado,
                items: TipoColecao.valores
                    .map((t) => DropdownMenuItem(value: t, child: Text(t)))
                    .toList(),
                onChanged: (v) => setModalState(() => tipoSelecionado = v!),
                decoration: const InputDecoration(labelText: 'Tipo'),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () async {
                  final ctrl = context.read<ColecaoController>();
                  if (colecao == null) {
                    await ctrl.adicionarColecao(
                      nome: nomeCtrl.text,
                      descricao: descCtrl.text,
                      tipo: tipoSelecionado,
                    );
                  } else {
                    await ctrl.atualizarColecao(colecao.copyWith(
                      nome: nomeCtrl.text,
                      descricao: descCtrl.text,
                      tipo: tipoSelecionado,
                    ));
                  }
                  if (context.mounted) Navigator.pop(context);
                },
                child: const Text('Salvar'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final themeCtrl = context.watch<ThemeController>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Minhas Coleções'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: Icon(themeCtrl.isDarkMode ? Icons.light_mode : Icons.dark_mode),
            onPressed: () => themeCtrl.alternarTema(),
            tooltip: themeCtrl.isDarkMode ? 'Ativar Modo Claro' : 'Ativar Modo Escuro',
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Sair da Conta',
            onPressed: () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const LoginScreen()),
              );
            },
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _abrirForm(context),
        child: const Icon(Icons.add),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(vertical: 16.0, horizontal: 8.0),
            color: Theme.of(context).colorScheme.primaryContainer.withOpacity(0.3),
            child: const Text(
              'Coleções Públicas',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 18, 
                fontWeight: FontWeight.bold,
                letterSpacing: 0.5,
              ),
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: Consumer<ColecaoController>(
              builder: (context, ctrl, _) {
                if (ctrl.carregando) return const Center(child: CircularProgressIndicator());
                if (ctrl.colecoes.isEmpty) return const Center(child: Text('Nenhuma coleção ainda.'));

                return ListView.builder(
                  itemCount: ctrl.colecoes.length,
                  itemBuilder: (context, i) {
                    final colecao = ctrl.colecoes[i];
                    return ListTile(
                      title: Text(colecao.nome),
                      subtitle: Text(colecao.tipo),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.edit),
                            onPressed: () => _abrirForm(context, colecao),
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete),
                            onPressed: () => ctrl.deletarColecao(colecao.id!),
                          ),
                        ],
                      ),
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => ColecaoScreen(colecao: colecao)),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}