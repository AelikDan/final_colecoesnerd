// lib/view/colecao_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../controller/item_controller.dart';
import '../model/colecao.dart';
import '../model/item.dart';

class ColecaoScreen extends StatefulWidget {
  final Colecao colecao;
  const ColecaoScreen({super.key, required this.colecao});

  @override
  State<ColecaoScreen> createState() => _ColecaoScreenState();
}

class _ColecaoScreenState extends State<ColecaoScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ItemController>().carregarItens(widget.colecao.id!);
    });
  }

  void _abrirForm(BuildContext context, [Item? item]) {
    final nomeCtrl = TextEditingController(text: item?.nome);
    final descCtrl = TextEditingController(text: item?.descricao);
    final valorCtrl = TextEditingController(text: item?.valor.toString());
    String condicaoSelecionada = item?.condicao ?? CondicaoItem.valores.first;
    DateTime dataSelecionada = item?.dataAquisicao ?? DateTime.now();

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
              Text(item == null ? 'Novo Item' : 'Editar Item',
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              TextField(controller: nomeCtrl, decoration: const InputDecoration(labelText: 'Nome')),
              TextField(controller: descCtrl, decoration: const InputDecoration(labelText: 'Descrição')),
              TextField(
                controller: valorCtrl,
                decoration: const InputDecoration(labelText: 'Valor (R\$)'),
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
              ),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                value: condicaoSelecionada,
                items: CondicaoItem.valores
                    .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                    .toList(),
                onChanged: (v) => setModalState(() => condicaoSelecionada = v!),
                decoration: const InputDecoration(labelText: 'Condição'),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Text('Data: ${dataSelecionada.day}/${dataSelecionada.month}/${dataSelecionada.year}'),
                  const SizedBox(width: 12),
                  TextButton(
                    onPressed: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: dataSelecionada,
                        firstDate: DateTime(1800),
                        lastDate: DateTime.now(),
                      );
                      if (picked != null) setModalState(() => dataSelecionada = picked);
                    },
                    child: const Text('Escolher data'),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () async {
                  final ctrl = context.read<ItemController>();
                  final valor = double.tryParse(valorCtrl.text.replaceAll(',', '.')) ?? 0.0;
                  if (item == null) {
                    await ctrl.adicionarItem(
                      colecaoId: widget.colecao.id!,
                      nome: nomeCtrl.text,
                      descricao: descCtrl.text,
                      dataAquisicao: dataSelecionada,
                      valor: valor,
                      condicao: condicaoSelecionada,
                    );
                  } else {
                    await ctrl.atualizarItem(item.copyWith(
                      nome: nomeCtrl.text,
                      descricao: descCtrl.text,
                      valor: valor,
                      condicao: condicaoSelecionada,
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
    return Scaffold(
      appBar: AppBar(title: Text(widget.colecao.nome)),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _abrirForm(context),
        child: const Icon(Icons.add),
      ),
      body: Consumer<ItemController>(
        builder: (context, ctrl, _) {
          if (ctrl.carregando) return const Center(child: CircularProgressIndicator());
          if (ctrl.itens.isEmpty) return const Center(child: Text('Nenhum item ainda.'));

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(12),
                child: Text(
                  //Formatação
                  'Total: R\$ ${ctrl.valorTotal.toStringAsFixed(2)}',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
              Expanded(
                child: ListView.builder(
                  itemCount: ctrl.itens.length,
                  itemBuilder: (context, i) {
                    final item = ctrl.itens[i];
                    return ListTile(
                      title: Text(item.nome),
                      //Formatação
                      subtitle: Text('${item.condicao} • R\$ ${item.valor.toStringAsFixed(2)}'),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.edit),
                            onPressed: () => _abrirForm(context, item),
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete),
                            onPressed: () => ctrl.deletarItem(item.id!),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}