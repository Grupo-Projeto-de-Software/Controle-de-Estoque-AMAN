import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../services/produto_service.dart';
import 'produto_form_page.dart';

class ProdutosPage extends StatelessWidget {
  final String categoria;
  final String subcategoria;

  ProdutosPage({
    super.key,
    required this.categoria,
    required this.subcategoria,
  });

  final ProdutoService _produtoService = ProdutoService();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('$categoria - $subcategoria')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => ProdutoFormPage(
                categoria: categoria,
                subcategoria: subcategoria,
              ),
            ),
          );
        },
        icon: const Icon(Icons.add),
        label: const Text('Novo Produto'),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 700),
          child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
            stream: _produtoService.buscarProdutosPorSubcategoria(
              categoria: categoria,
              subcategoria: subcategoria,
            ),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              if (snapshot.hasError) {
                return const Center(child: Text('Erro ao carregar produtos.'));
              }

              final docs = snapshot.data?.docs ?? [];

              if (docs.isEmpty) {
                return const Center(
                  child: Text('Nenhum produto cadastrado nesta subcategoria.'),
                );
              }

              return ListView.builder(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 80),
                itemCount: docs.length,
                itemBuilder: (context, index) {
                  final doc = docs[index];
                  final dados = doc.data();
                  final String id = doc.id;
                  final String nome = dados['nomeProduto'] ?? '';
                  final double preco = (dados['preco'] ?? 0).toDouble();
                  final int quantidade = (dados['quantidade'] ?? 0).toInt();

                  return Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    child: ListTile(
                      title: Text(
                        nome,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: Text('R\$ ${preco.toStringAsFixed(2)}'),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.remove_circle_outline),
                            onPressed: quantidade > 0
                                ? () => _produtoService.atualizarQuantidade(
                                      id: id,
                                      novaQuantidade: quantidade - 1,
                                    )
                                : null,
                          ),
                          Text(
                            '$quantidade',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.add_circle_outline),
                            onPressed: () => _produtoService.atualizarQuantidade(
                              id: id,
                              novaQuantidade: quantidade + 1,
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.edit),
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => ProdutoFormPage(
                                    categoria: categoria,
                                    subcategoria: subcategoria,
                                    produtoId: id,
                                    dadosExistentes: dados,
                                  ),
                                ),
                              );
                            },
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete, color: Colors.red),
                            onPressed: () async {
                              await _produtoService.excluirProduto(id: id);
                            },
                          ),
                        ],
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ),
    );
  }
}