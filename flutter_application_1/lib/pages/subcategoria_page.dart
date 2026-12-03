import 'package:flutter/material.dart';
import 'produtos_page.dart';
import '../data/categorias.dart';

class SubcategoriaPage extends StatelessWidget {
  final String categoria;

  const SubcategoriaPage({super.key, required this.categoria});

  @override
  Widget build(BuildContext context) {

    final List<String> subcategorias = Categorias.dados[categoria] ?? [];

    return Scaffold(
      appBar: AppBar(title: Text(categoria)),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: subcategorias.isEmpty
              ? const Center(
                  child: Text('Nenhuma subcategoria encontrada.'),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: subcategorias.length,
                  itemBuilder: (context, index) {
                    final subcategoria = subcategorias[index];

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => ProdutosPage(
                                categoria: categoria,
                                subcategoria: subcategoria,
                              ),
                            ),
                          );
                        },
                        child: Text(
                          subcategoria,
                          style: const TextStyle(fontSize: 20),
                        ),
                      ),
                    );
                  },
                ),
        ),
      ),
    );
  }
}
