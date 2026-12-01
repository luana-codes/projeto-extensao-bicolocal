import 'package:flutter/material.dart';
 
import '../modelos/categoria.dart';
 
class Icones {
  Icones._();
 
  static const inicio = Icons.home;
  static const mensagens = Icons.chat_bubble;
  static const perfil = Icons.person;
  static const publicar = Icons.edit;
 
  static const localizacao = Icons.location_on_outlined;
  static const semResultados = Icons.search_off;
  static const autor = Icons.person_outline;
  static const data = Icons.calendar_today_outlined;
  static const bairro = Icons.map_outlined;

  // Formulário de publicação
  static const titulo = Icons.title;
  static const descricao = Icons.notes;
  static const valor = Icons.attach_money;
 
  static IconData daCategoria(Categoria categoria) {
    return switch (categoria) {
      Categoria.limpeza => Icons.cleaning_services,
      Categoria.reparos => Icons.handyman,
      Categoria.jardinagem => Icons.yard,
      Categoria.eventos => Icons.celebration,
      Categoria.atendimento => Icons.support_agent,
    };
  }
}