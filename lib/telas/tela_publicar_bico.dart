import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../componentes/botao_arredondado.dart';
import '../componentes/campo_texto.dart';
import '../modelos/categoria.dart';
import '../servicos/servico_bicos.dart';
import '../tema/cores.dart';
import '../tema/estilos_texto.dart';
import '../tema/icones.dart';

class TelaPublicarBico extends StatefulWidget {
  const TelaPublicarBico({super.key});

  @override
  State<TelaPublicarBico> createState() => _EstadoTelaPublicarBico();
}

class _EstadoTelaPublicarBico extends State<TelaPublicarBico> {
  final _formulario = GlobalKey<FormState>();

  final _titulo = TextEditingController();
  final _descricao = TextEditingController();
  final _valor = TextEditingController();
  final _cidade = TextEditingController(text: 'Rio do Sul, SC');
  final _bairro = TextEditingController();

  Categoria? _categoria;

  @override
  void dispose() {
    for (final controlador in [_titulo, _descricao, _valor, _cidade, _bairro]) {
      controlador.dispose();
    }
    super.dispose();
  }

  // ---------- Validadores ----------

  String? _validarObrigatorio(String? valor) {
    return (valor == null || valor.trim().isEmpty)
        ? 'Campo obrigatório'
        : null;
  }

  /// O valor é opcional: se ficar vazio, o bico é "a combinar".
  double? _converterValor(String texto) {
    final limpo = texto.trim().replaceAll(',', '.');
    if (limpo.isEmpty) return null;
    return double.tryParse(limpo);
  }

  String? _validarValor(String? texto) {
    if (texto == null || texto.trim().isEmpty) return null;
    final valor = _converterValor(texto);
    if (valor == null || valor <= 0) return 'Informe um valor válido';
    return null;
  }

  // ---------- Ação ----------

  bool _salvando = false;

  Future<void> _publicar() async {
    if (_salvando || !_formulario.currentState!.validate()) return;
    setState(() => _salvando = true);
    try {
      await ServicoBicos().publicar(
        titulo: _titulo.text.trim(),
        categoria: _categoria!,
        descricao: _descricao.text.trim(),
        valor: _converterValor(_valor.text),
        cidade: _cidade.text.trim(),
        bairro: _bairro.text.trim(),
      );
      if (mounted) Navigator.of(context).pop(true);
    } on ErroBico catch (erro) {
      if (!mounted) return;
      setState(() => _salvando = false);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(erro.mensagem)));
    }
  }

  // ---------- Estrutura da tela ----------

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Publicar bico'),
        centerTitle: true,
        backgroundColor: Cores.fundo,
        scrolledUnderElevation: 0,
      ),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
              child: Form(
                key: _formulario,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _campo(
                      'Título',
                      CampoTexto(
                        controlador: _titulo,
                        dica: 'Ex.: Troca de chuveiro',
                        icone: Icones.titulo,
                        validador: _validarObrigatorio,
                      ),
                    ),
                    _campo('Categoria', _construirSeletorCategoria()),
                    _campo(
                      'Descrição',
                      CampoTexto(
                        controlador: _descricao,
                        dica: 'Descreva o serviço',
                        icone: Icones.descricao,
                        teclado: TextInputType.multiline,
                        linhas: 4,
                        validador: _validarObrigatorio,
                      ),
                    ),
                    _campo(
                      'Valor em reais (opcional)',
                      CampoTexto(
                        controlador: _valor,
                        dica: 'Vazio = a combinar',
                        icone: Icones.valor,
                        teclado: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        formatadores: [
                          FilteringTextInputFormatter.allow(RegExp(r'[0-9,]')),
                        ],
                        validador: _validarValor,
                      ),
                    ),
                    _campo(
                      'Cidade',
                      CampoTexto(
                        controlador: _cidade,
                        dica: 'Cidade, UF',
                        icone: Icones.localizacao,
                        validador: _validarObrigatorio,
                      ),
                    ),
                    _campo(
                      'Bairro',
                      CampoTexto(
                        controlador: _bairro,
                        dica: 'Bairro',
                        icone: Icones.bairro,
                        validador: _validarObrigatorio,
                      ),
                    ),
                    const SizedBox(height: 8),
                    if (_salvando) const LinearProgressIndicator(),
                    BotaoArredondado(
                      texto: 'Publicar bico',
                      cor: Cores.azul,
                      aoPressionar: _publicar,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Rótulo pequeno acima de cada campo do formulário.
  Widget _campo(String rotulo, Widget campo) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(rotulo, style: EstilosTexto.secao),
          const SizedBox(height: 6),
          campo,
        ],
      ),
    );
  }

  Widget _construirSeletorCategoria() {
    return DropdownButtonFormField<Categoria>(
      decoration: InputDecoration(
        hintText: 'Selecione a categoria',
        hintStyle: EstilosTexto.dicaCampo,
        filled: true,
        fillColor: Cores.campo,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
      ),
      items: [
        for (final categoria in Categoria.values)
          DropdownMenuItem(
            value: categoria,
            child: Row(
              children: [
                Icon(Icones.daCategoria(categoria), size: 20),
                const SizedBox(width: 8),
                Text(categoria.rotulo),
              ],
            ),
          ),
      ],
      onChanged: (categoria) => _categoria = categoria,
      validator: (categoria) =>
          categoria == null ? 'Selecione a categoria' : null,
    );
  }
}
