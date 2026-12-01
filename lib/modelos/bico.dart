import 'package:cloud_firestore/cloud_firestore.dart';

import 'categoria.dart';

/// Um bico (serviço rápido) publicado por um usuário.
class Bico {
  Bico({
    required this.id,
    required this.idAutor,
    required this.titulo,
    required this.categoria,
    required this.descricao,
    required this.cidade,
    required this.bairro,
    required this.nomeAutor,
    required this.dataPublicacao,
    this.valor,
  });

  final String id;

  /// Código (uid) do usuário que publicou. Só ele gerencia o bico (RN04).
  final String idAutor;
  final String titulo;
  final Categoria categoria;
  final String descricao;
  final String cidade;
  final String bairro;
  final String nomeAutor;
  final DateTime dataPublicacao;

  /// Valor em reais. Quando for nulo, o bico é "a combinar".
  final double? valor;

  /// Converte o bico para gravar no Cloud Firestore (o id é o do documento).
  Map<String, dynamic> paraMapa() => {
        'idAutor': idAutor,
        'nomeAutor': nomeAutor,
        'titulo': titulo,
        'categoria': categoria.name,
        'descricao': descricao,
        'cidade': cidade,
        'bairro': bairro,
        'valor': valor,
        'status': 'aberto',
        'dataPublicacao': Timestamp.fromDate(dataPublicacao),
      };

  /// Cria um bico a partir de um documento do Cloud Firestore.
  factory Bico.deMapa(String id, Map<String, dynamic> mapa) {
    final data = mapa['dataPublicacao'];
    return Bico(
      id: id,
      idAutor: mapa['idAutor'] as String? ?? '',
      nomeAutor: mapa['nomeAutor'] as String? ?? 'Usuário',
      titulo: mapa['titulo'] as String? ?? '',
      categoria: Categoria.values.firstWhere(
        (c) => c.name == mapa['categoria'],
        orElse: () => Categoria.reparos,
      ),
      descricao: mapa['descricao'] as String? ?? '',
      cidade: mapa['cidade'] as String? ?? '',
      bairro: mapa['bairro'] as String? ?? '',
      valor: (mapa['valor'] as num?)?.toDouble(),
      dataPublicacao: data is Timestamp ? data.toDate() : DateTime.now(),
    );
  }

  /// Valor pronto para exibir, por exemplo "R$ 1.250,00" ou "A combinar".
  String get valorFormatado {
    final v = valor;
    if (v == null) return 'A combinar';

    final partes = v.toStringAsFixed(2).split('.');
    final inteiro = partes[0].replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (_) => '.',
    );
    return 'R\$ $inteiro,${partes[1]}';
  }
}
