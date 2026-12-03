import 'package:flutter/material.dart';
import '../services/produto_service.dart';

class ProdutoFormPage extends StatefulWidget {
  final String categoria;
  final String subcategoria;
  final String? produtoId;
  final Map<String, dynamic>? dadosExistentes;

  const ProdutoFormPage({
    super.key,
    required this.categoria,
    required this.subcategoria,
    this.produtoId,
    this.dadosExistentes,
  });

  @override
  State<ProdutoFormPage> createState() => _ProdutoFormPageState();
}

class _ProdutoFormPageState extends State<ProdutoFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _produtoService = ProdutoService();

  late final TextEditingController _nomeController;
  late final TextEditingController _precoController;
  late final TextEditingController _quantidadeController;
  late final TextEditingController _codigoController;

  bool _salvando = false;

  @override
  void initState() {
    super.initState();
    final dados = widget.dadosExistentes;
    _nomeController = TextEditingController(text: dados?['nomeProduto'] ?? '');
    _precoController = TextEditingController(
      text: dados != null ? dados['preco'].toString() : '',
    );
    _quantidadeController = TextEditingController(
      text: dados != null ? dados['quantidade'].toString() : '',
    );
    _codigoController = TextEditingController(
      text: dados?['codigoProduto'] ?? '',
    );
  }

  @override
  void dispose() {
    _nomeController.dispose();
    _precoController.dispose();
    _quantidadeController.dispose();
    _codigoController.dispose();
    super.dispose();
  }

  Future<void> _salvar() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _salvando = true);

    final nome = _nomeController.text;
    final preco = double.parse(_precoController.text.replaceAll(',', '.'));
    final quantidade = int.parse(_quantidadeController.text);
    final codigo = _codigoController.text;

    if (widget.produtoId == null) {
      await _produtoService.cadastrarProduto(
        nomeProduto: nome,
        categoria: widget.categoria,
        subcategoria: widget.subcategoria,
        preco: preco,
        quantidade: quantidade,
        codigoProduto: codigo,
      );
    } else {
      await _produtoService.atualizarProduto(
        id: widget.produtoId!,
        nomeProduto: nome,
        categoria: widget.categoria,
        subcategoria: widget.subcategoria,
        preco: preco,
        quantidade: quantidade,
        codigoProduto: codigo,
      );
    }

    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final editando = widget.produtoId != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(editando ? 'Editar Produto' : 'Novo Produto'),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 500),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    '${widget.categoria} > ${widget.subcategoria}',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _nomeController,
                    decoration: const InputDecoration(
                      labelText: 'Nome do produto',
                      border: OutlineInputBorder(),
                    ),
                    validator: (v) =>
                        (v == null || v.trim().isEmpty) ? 'Informe o nome' : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _precoController,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(
                      labelText: 'Preço (R\$)',
                      border: OutlineInputBorder(),
                    ),
                    validator: (v) {
                      if (v == null || v.trim().isEmpty) return 'Informe o preço';
                      if (double.tryParse(v.replaceAll(',', '.')) == null) {
                        return 'Número inválido';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _quantidadeController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Quantidade em estoque',
                      border: OutlineInputBorder(),
                    ),
                    validator: (v) {
                      if (v == null || v.trim().isEmpty) return 'Informe a quantidade';
                      if (int.tryParse(v) == null) return 'Digite um número inteiro';
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _codigoController,
                    decoration: const InputDecoration(
                      labelText: 'Código do produto (opcional)',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: _salvando ? null : _salvar,
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    child: Text(_salvando ? 'Salvando...' : 'Salvar Produto'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}