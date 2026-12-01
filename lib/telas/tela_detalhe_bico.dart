import 'package:flutter/material.dart';

import '../componentes/botao_arredondado.dart';
import '../modelos/bico.dart';
import '../tema/cores.dart';
import '../tema/estilos_texto.dart';
import '../tema/icones.dart';

class TelaDetalheBico extends StatefulWidget {
  const TelaDetalheBico({super.key, required this.bico});

  final Bico bico;

  @override
  State<TelaDetalheBico> createState() => _EstadoTelaDetalheBico();
}

class _EstadoTelaDetalheBico extends State<TelaDetalheBico> {
  bool _interesseRegistrado = false;

  void _mostrarMensagem(String texto) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(texto)));
  }

  void _demonstrarInteresse() {
    // RN03: o usuário só pode se candidatar uma vez ao mesmo bico.
    if (_interesseRegistrado) {
      _mostrarMensagem('Você já demonstrou interesse neste bico.');
      return;
    }
    // TODO (Etapa 2): gravar a candidatura no Cloud Firestore.
    setState(() => _interesseRegistrado = true);
    _mostrarMensagem(
      'Interesse registrado! ${widget.bico.nomeAutor} poderá entrar em contato.',
    );
  }

  void _chamarNoWhatsApp() {
    // TODO (Etapa 2): abrir a conversa com url_launcher (https://wa.me/...).
    _mostrarMensagem(
      'O contato com ${widget.bico.nomeAutor} será aberto no WhatsApp.',
    );
  }

  String _formatarData(DateTime data) {
    final dia = data.day.toString().padLeft(2, '0');
    final mes = data.month.toString().padLeft(2, '0');
    return '$dia/$mes/${data.year}';
  }

  // ---------- Estrutura da tela ----------

  @override
  Widget build(BuildContext context) {
    final bico = widget.bico;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detalhes do bico'),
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
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _construirCartao(_construirCabecalho(bico)),
                  const SizedBox(height: 16),
                  _construirCartao(_construirInformacoes(bico)),
                  const SizedBox(height: 20),
                  const Text('Descrição', style: EstilosTexto.secao),
                  const SizedBox(height: 6),
                  Text(bico.descricao, style: EstilosTexto.corpo),
                  const SizedBox(height: 28),
                  BotaoArredondado(
                    texto: _interesseRegistrado
                        ? 'Interesse registrado'
                        : 'Tenho interesse',
                    cor: _interesseRegistrado ? Cores.turquesa : Cores.azul,
                    aoPressionar: _demonstrarInteresse,
                  ),
                  const SizedBox(height: 12),
                  BotaoArredondado(
                    texto: 'Chamar no WhatsApp',
                    cor: Cores.verde,
                    aoPressionar: _chamarNoWhatsApp,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _construirCartao(Widget filho) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Cores.cartao,
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [
          BoxShadow(
            color: Cores.sombra,
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: filho,
    );
  }

  Widget _construirCabecalho(Bico bico) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icones.daCategoria(bico.categoria), size: 22),
            const SizedBox(width: 8),
            Text(bico.categoria.rotulo, style: EstilosTexto.detalheBico),
          ],
        ),
        const SizedBox(height: 10),
        Text(bico.titulo, style: EstilosTexto.tituloTela),
        const SizedBox(height: 14),
        const Text('Valor', style: EstilosTexto.rotuloValor),
        Text(bico.valorFormatado, style: EstilosTexto.valorBico),
      ],
    );
  }

  Widget _construirInformacoes(Bico bico) {
    return Column(
      children: [
        _linhaInformacao(Icones.localizacao, 'Cidade', bico.cidade),
        const SizedBox(height: 10),
        _linhaInformacao(Icones.bairro, 'Bairro', bico.bairro),
        const SizedBox(height: 10),
        _linhaInformacao(Icones.autor, 'Publicado por', bico.nomeAutor),
        const SizedBox(height: 10),
        _linhaInformacao(
          Icones.data,
          'Data',
          _formatarData(bico.dataPublicacao),
        ),
      ],
    );
  }

  Widget _linhaInformacao(IconData icone, String rotulo, String valor) {
    return Row(
      children: [
        Icon(icone, size: 22, color: Cores.textoSecundario),
        const SizedBox(width: 10),
        Expanded(
          child: Text.rich(
            TextSpan(
              style: EstilosTexto.detalheBico,
              children: [
                TextSpan(
                  text: '$rotulo: ',
                  style: const TextStyle(color: Cores.textoSecundario),
                ),
                TextSpan(text: valor),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
