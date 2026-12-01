import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../modelos/bico.dart';
import '../modelos/categoria.dart';

/// Erro com mensagem pronta para o usuário (regras de negócio).
class ErroBico implements Exception {
  const ErroBico(this.mensagem);

  final String mensagem;

  @override
  String toString() => mensagem;
}

/// Acesso aos bicos e às candidaturas no Cloud Firestore.
class ServicoBicos {
  final FirebaseFirestore _banco = FirebaseFirestore.instance;
  final FirebaseAuth _autenticacao = FirebaseAuth.instance;

  CollectionReference<Map<String, dynamic>> get _bicos =>
      _banco.collection('bicos');
  CollectionReference<Map<String, dynamic>> get _candidaturas =>
      _banco.collection('candidaturas');

  String? get idUsuario => _autenticacao.currentUser?.uid;

  /// Lista os bicos em tempo real, do mais recente para o mais antigo.
  Stream<List<Bico>> listar() {
    return _bicos
        .orderBy('dataPublicacao', descending: true)
        .snapshots()
        .map(
          (consulta) => consulta.docs
              .map((doc) => Bico.deMapa(doc.id, doc.data()))
              .toList(),
        );
  }

  /// Filtro por categoria e cidade (feito na tela, sobre a lista recebida).
  List<Bico> filtrar(
    List<Bico> bicos, {
    Categoria? categoria,
    String cidade = '',
  }) {
    final busca = cidade.trim().toLowerCase();
    return bicos.where((bico) {
      final bateCategoria = categoria == null || bico.categoria == categoria;
      final bateCidade =
          busca.isEmpty || bico.cidade.toLowerCase().contains(busca);
      return bateCategoria && bateCidade;
    }).toList();
  }

  /// RF04 / RN01: publica o bico com o usuário logado como autor.
  Future<void> publicar({
    required String titulo,
    required Categoria categoria,
    required String descricao,
    required String cidade,
    required String bairro,
    double? valor,
  }) async {
    final usuario = _autenticacao.currentUser;
    if (usuario == null) {
      throw const ErroBico('Entre na sua conta para publicar um bico.');
    }
    final bico = Bico(
      id: '',
      idAutor: usuario.uid,
      nomeAutor: usuario.displayName ?? 'Usuário',
      titulo: titulo,
      categoria: categoria,
      descricao: descricao,
      cidade: cidade,
      bairro: bairro,
      valor: valor,
      dataPublicacao: DateTime.now(),
    );
    try {
      await _bicos.add(bico.paraMapa());
    } on FirebaseException {
      throw const ErroBico('Não foi possível publicar. Tente novamente.');
    }
  }

  // O código da candidatura é "idBico_idUsuario": assim só pode existir uma
  // por pessoa em cada bico (RN03).
  String _idCandidatura(String idBico, String idUsuario) =>
      '${idBico}_$idUsuario';

  /// Informa se o usuário logado já demonstrou interesse neste bico.
  Future<bool> jaCandidatou(String idBico) async {
    final uid = idUsuario;
    if (uid == null) return false;
    final doc = await _candidaturas.doc(_idCandidatura(idBico, uid)).get();
    return doc.exists;
  }

  /// RF06: registra o interesse, respeitando RN02 e RN03.
  Future<void> candidatar(Bico bico) async {
    final uid = idUsuario;
    if (uid == null) {
      throw const ErroBico('Entre na sua conta para demonstrar interesse.');
    }
    // RN02: o autor não pode se candidatar ao próprio bico.
    if (bico.idAutor == uid) {
      throw const ErroBico('Você não pode se candidatar ao seu próprio bico.');
    }
    // RN03: apenas uma candidatura por bico.
    if (await jaCandidatou(bico.id)) {
      throw const ErroBico('Você já demonstrou interesse neste bico.');
    }
    try {
      await _candidaturas.doc(_idCandidatura(bico.id, uid)).set({
        'idBico': bico.id,
        'idUsuario': uid,
        'nomeUsuario': _autenticacao.currentUser?.displayName ?? 'Usuário',
        'data': Timestamp.now(),
      });
    } on FirebaseException {
      throw const ErroBico('Não foi possível registrar. Tente novamente.');
    }
  }
}
