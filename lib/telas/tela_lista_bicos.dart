import 'package:flutter/material.dart';

import '../componentes/barra_navegacao.dart';
import '../componentes/campo_texto.dart';
import '../componentes/cartao_bico.dart';
import '../componentes/filtro_categorias.dart';
import '../componentes/logotipo.dart';
import '../modelos/bico.dart';
import '../modelos/categoria.dart';
import '../servicos/servico_autenticacao.dart';
import '../servicos/servico_bicos.dart';
import '../tema/cores.dart';
import '../tema/estilos_texto.dart';
import '../tema/icones.dart';
import 'tela_detalhe_bico.dart';
import 'tela_publicar_bico.dart';

class TelaListaBicos extends StatefulWidget {
  const TelaListaBicos({super.key});

  @override
  State<TelaListaBicos> createState() => _EstadoTelaListaBicos();
}

class _EstadoTelaListaBicos extends State<TelaListaBicos> {
  final _servico = ServicoBicos();
  final _cidade = TextEditingController(text: 'Rio do Sul, SC');

  late final Stream<List<Bico>> _bicos = _servico.listar();

  Categoria? _categoria; // nulo = "Todos"

  @override
  void dispose() {
    _cidade.dispose();
    super.dispose();
  }

  void _mostrarMensagem(String texto) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(texto)));
  }

  void _abrirDetalhe(Bico bico) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (contexto) => TelaDetalheBico(bico: bico),
      ),
    );
  }

  Future<void> _abrirPublicar() async {
    final publicou = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (contexto) => const TelaPublicarBico()),
    );
    if (publicou == true && mounted) {
      _mostrarMensagem('Bico publicado com sucesso!');
    }
  }

  Future<void> _abrirPerfil() async {
    final autenticacao = ServicoAutenticacao();
    final sair = await showDialog<bool>(
      context: context,
      builder: (contexto) => AlertDialog(
        title: const Text('Minha conta'),
        content: Text(
          '${autenticacao.nomeUsuario}\n${autenticacao.emailUsuario}',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(contexto).pop(false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.of(contexto).pop(true),
            child: const Text('Sair da conta'),
          ),
        ],
      ),
    );
    // Ao sair, o main.dart volta sozinho para a tela de login.
    if (sair == true) await autenticacao.sair();
  }

  void _selecionarAba(int indice) {
    if (indice == 3) {
      _abrirPublicar(); // ícone do lápis
    } else if (indice == 2) {
      _abrirPerfil(); // ícone da pessoa
    } else if (indice != 0) {
      _mostrarMensagem('Esta tela será desenvolvida nas próximas etapas.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _construirCabecalho(),
                Expanded(
                  child: StreamBuilder<List<Bico>>(
                    stream: _bicos,
                    builder: (contexto, instantaneo) {
                      if (instantaneo.hasError) {
                        return const Center(
                          child: Text(
                            'Não foi possível carregar os bicos.',
                            style: EstilosTexto.subtitulo,
                          ),
                        );
                      }
                      if (!instantaneo.hasData) {
                        return const Center(
                          child: CircularProgressIndicator(),
                        );
                      }
                      final bicos = _servico.filtrar(
                        instantaneo.data!,
                        categoria: _categoria,
                        cidade: _cidade.text,
                      );
                      if (bicos.isEmpty) return _construirListaVazia();
                      return ListView.separated(
                        padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
                        itemCount: bicos.length,
                        separatorBuilder: (contexto, indice) =>
                            const SizedBox(height: 16),
                        itemBuilder: (contexto, indice) => CartaoBico(
                          bico: bicos[indice],
                          aoTocar: () => _abrirDetalhe(bicos[indice]),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: BarraNavegacao(
        indiceAtual: 0,
        aoSelecionar: _selecionarAba,
      ),
    );
  }

  Widget _construirCabecalho() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Logotipo(),
          const SizedBox(height: 16),
          const Text(
            'Bicos Disponíveis',
            textAlign: TextAlign.center,
            style: EstilosTexto.titulo,
          ),
          const SizedBox(height: 14),
          CampoTexto(
            controlador: _cidade,
            dica: 'Cidade',
            icone: Icones.localizacao,
            aoMudar: (_) => setState(() {}),
          ),
          const SizedBox(height: 12),
          FiltroCategorias(
            selecionada: _categoria,
            aoSelecionar: (categoria) => setState(() => _categoria = categoria),
          ),
        ],
      ),
    );
  }

  Widget _construirListaVazia() {
    return const Padding(
      padding: EdgeInsets.all(32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icones.semResultados, size: 48, color: Cores.textoSecundario),
          SizedBox(height: 12),
          Text(
            'Nenhum bico encontrado.\nTente outra categoria ou cidade.',
            textAlign: TextAlign.center,
            style: EstilosTexto.subtitulo,
          ),
        ],
      ),
    );
  }
}