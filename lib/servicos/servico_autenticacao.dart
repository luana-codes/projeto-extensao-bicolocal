import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

/// Erro com mensagem pronta para ser mostrada ao usuário.
class ErroAutenticacao implements Exception {
  const ErroAutenticacao(this.mensagem);

  final String mensagem;

  @override
  String toString() => mensagem;
}

/// Cuida do acesso do usuário: cadastro, login, logout e recuperação de senha.
/// Usa o Firebase Authentication (senha protegida pelo Firebase, RNF04) e
/// guarda os dados do perfil na coleção "usuarios" do Cloud Firestore.
class ServicoAutenticacao {
  final FirebaseAuth _autenticacao = FirebaseAuth.instance;
  final FirebaseFirestore _banco = FirebaseFirestore.instance;

  /// Emite true quando há um usuário logado e false quando não há.
  Stream<bool> get logado =>
      _autenticacao.authStateChanges().map((usuario) => usuario != null);

  String? get idUsuario => _autenticacao.currentUser?.uid;
  String get nomeUsuario => _autenticacao.currentUser?.displayName ?? 'Usuário';
  String get emailUsuario => _autenticacao.currentUser?.email ?? '';

  /// RF01: cria a conta e salva o perfil (nome, telefone e cidade).
  Future<void> cadastrar({
    required String nome,
    required String email,
    required String senha,
    required String cidade,
    required String telefone,
  }) async {
    try {
      final credencial = await _autenticacao.createUserWithEmailAndPassword(
        email: email.trim(),
        password: senha,
      );
      final usuario = credencial.user!;

      await _banco.collection('usuarios').doc(usuario.uid).set({
        'nome': nome.trim(),
        'email': email.trim(),
        'telefone': telefone,
        'cidade': cidade.trim(),
        'dataCadastro': FieldValue.serverTimestamp(),
      });
      await usuario.updateDisplayName(nome.trim());
    } on FirebaseAuthException catch (erro) {
      throw ErroAutenticacao(_traduzir(erro.code));
    } on FirebaseException {
      throw const ErroAutenticacao(
        'Conta criada, mas não foi possível salvar o perfil.',
      );
    }
  }

  /// RF02: login com e-mail e senha.
  Future<void> entrar({required String email, required String senha}) async {
    try {
      await _autenticacao.signInWithEmailAndPassword(
        email: email.trim(),
        password: senha,
      );
    } on FirebaseAuthException catch (erro) {
      throw ErroAutenticacao(_traduzir(erro.code));
    }
  }

  /// RF02: logout.
  Future<void> sair() => _autenticacao.signOut();

  /// RF03: envia um e-mail para o usuário criar uma nova senha.
  Future<void> recuperarSenha(String email) async {
    try {
      await _autenticacao.sendPasswordResetEmail(email: email.trim());
    } on FirebaseAuthException catch (erro) {
      throw ErroAutenticacao(_traduzir(erro.code));
    }
  }

  String _traduzir(String codigo) {
    switch (codigo) {
      case 'email-already-in-use':
        return 'Este e-mail já está cadastrado.';
      case 'invalid-email':
        return 'E-mail inválido.';
      case 'weak-password':
        return 'A senha deve ter pelo menos 6 caracteres.';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'E-mail ou senha incorretos.';
      case 'too-many-requests':
        return 'Muitas tentativas. Aguarde um pouco e tente de novo.';
      case 'network-request-failed':
        return 'Sem conexão com a internet.';
      default:
        return 'Não foi possível concluir. Tente novamente.';
    }
  }
}
