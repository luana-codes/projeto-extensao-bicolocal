import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'firebase_options.dart';
import 'servicos/servico_autenticacao.dart';
import 'telas/tela_lista_bicos.dart';
import 'telas/tela_login.dart';
import 'tema/tema_app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const AplicativoBicoLocal());
}

class AplicativoBicoLocal extends StatelessWidget {
  const AplicativoBicoLocal({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'BicoLocal',
      debugShowCheckedModeBanner: false,
      theme: TemaApp.claro,
      home: const _PortaDeEntrada(),
    );
  }
}

/// Decide qual tela mostrar: a lista de bicos (usuário logado) ou o login.
/// O Firebase guarda a sessão, então quem já entrou continua logado ao
/// fechar e abrir o app. Ao sair da conta, volta sozinho para o login.
class _PortaDeEntrada extends StatefulWidget {
  const _PortaDeEntrada();

  @override
  State<_PortaDeEntrada> createState() => _EstadoPortaDeEntrada();
}

class _EstadoPortaDeEntrada extends State<_PortaDeEntrada> {
  late final Stream<bool> _logado = ServicoAutenticacao().logado;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<bool>(
      stream: _logado,
      builder: (contexto, instantaneo) {
        if (instantaneo.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        return instantaneo.data == true
            ? const TelaListaBicos()
            : const TelaLogin();
      },
    );
  }
}
