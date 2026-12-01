# BicoLocal
 
Aplicativo móvel desenvolvido em Flutter para publicar e encontrar bicos (pequenos serviços) na região do Alto Vale do Itajaí, aproximando quem precisa de um serviço de quem quer trabalhar.
 
Projeto de Extensão da disciplina **Desenvolvimento para Plataformas Móveis** (Unidavi) — Eixo II: Desenvolvimento Regional.
 
**Autora:** Luana Guilherme
 
## Problema
Pequenos serviços (limpeza, reparos, jardinagem, eventos, atendimento) costumam ser divulgados de forma informal, em grupos de mensagens, e se perdem. O BicoLocal reúne essas oportunidades em um só lugar, filtradas por cidade e categoria.
 
## Funcionalidades
- Cadastro, login, logout e recuperação de senha (Firebase Authentication)
- Publicar bico com título, categoria, descrição, valor (opcional), cidade e bairro
- Lista de bicos em tempo real, com filtro por cidade e categoria
- Detalhes do bico
- "Tenho interesse": candidatura salva no banco
- Perfil do usuário e sair da conta
## Regras de negócio
- RN01: todo bico tem um autor (usuário logado)
- RN02: o autor não pode se candidatar ao próprio bico
- RN03: uma candidatura por usuário em cada bico
- RN04: só o autor gerencia o seu bico (regras de segurança do Firestore)
## Tecnologias
Flutter (Material 3), Dart, Firebase Authentication e Cloud Firestore.
 
## Estrutura do projeto
```
lib/
  componentes/  widgets reutilizáveis
  modelos/      Bico, Categoria
  servicos/     autenticação e bicos (Firebase)
  telas/        login, lista, detalhe, publicar
  tema/         cores, estilos de texto, ícones e tema
  main.dart
```
 
## Como executar
1. Instale o [Flutter](https://docs.flutter.dev/get-started/install)
2. Clone o repositório e entre na pasta
3. `flutter pub get`
4. `flutter run -d chrome --web-hostname localhost --web-port 5050`
O projeto já está configurado com o Firebase (`firebase_options.dart`).
 