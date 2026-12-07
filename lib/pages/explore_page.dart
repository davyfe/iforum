import 'package:flutter/material.dart';
import 'favoritos_posts_page.dart';
import '/cores.dart';
import '/db/notificacao_dao.dart';
import '/domain/post.dart';
import '/widget/build_post.dart';
import '/widget/build_text.dart';
import 'criar_page.dart';
import 'notificacoes_page.dart';
import 'package:provider/provider.dart';
import '/provider/post_provider.dart';
import 'package:provider/provider.dart';
import '/provider/post_provider.dart';


class Explore extends StatefulWidget {
  const Explore({super.key});

  @override
  State<StatefulWidget> createState() => _ExploreState();
}

class _ExploreState extends State<Explore> {
  late Future<bool> futureNotificacoes; // para notificacoes
  final _pesquisaController = TextEditingController();
  String termoPesquisa = '';
  bool filtrar = false;

  @override
  void initState() {
    super.initState();
    futureNotificacoes = _verificarNotificacoes();
  }

  @override
  void dispose() {
    _pesquisaController.dispose();
    super.dispose();
  }

  void recarregar() {
    setState(() {
    });
  }

  Future<bool> _verificarNotificacoes() async {
    final lista = await NotificacaoDao().listarNotificacoes();
    for (var n in lista) {
      if (!n.lida) return true;
    }
    return false;
  }

  List<Post> _filtrar(List<Post> posts) {
    List<Post> lista = [];
    for (var e in posts) {
      if (termoPesquisa.isNotEmpty &&
          !e.titulo.toLowerCase().contains(termoPesquisa.toLowerCase()) &&
          !e.autor.toLowerCase().contains(termoPesquisa.toLowerCase())) {
        continue;
      }
      lista.add(e);
    }
    return lista;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Cores.fundo,
      appBar: AppBar(
        iconTheme: IconThemeData(color: Cores.verde),
        backgroundColor: Cores.fundo,
        title: Padding(
          padding: const EdgeInsets.only(top: 16),
          child: _buildBarraPesquisa(),
        ),
        actions: [
          IconButton(
            tooltip: 'Posts favoritos',
            icon: const Icon(Icons.favorite_border),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (context) => const FavoritosPostsPage()),
            ),
          ),
      _buildAction(),
      ],
      ),
      floatingActionButton: _buildFloatingActionButton(),
      body: Consumer<PostProvider>(
        builder: (context, provider, _) {
          if (provider.carregando) {
            return const Center(child: CircularProgressIndicator());
          }
          if (provider.erro != null) {
            return Center(
              child: BuildText('Erro ao carregar posts', color: Colors.red),
            );
          }
          final lista = _filtrar(provider.posts);
          if (lista.isEmpty) {
            return Center(
              child: BuildText(
                'Nenhum post encontrado',
                color: Cores.textoTerciario,
              ),
            );
          }
      return buildListView(lista);
    },
    ),
    );
  }

  Widget _buildBarraPesquisa() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 4, 16, 8),
      child: TextField(
        controller: _pesquisaController,
        onChanged: (valor) => setState(() => termoPesquisa = valor),
        decoration: InputDecoration(
          hintText: 'Pesquisar posts...',
          prefixIcon: const Icon(Icons.search),
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(vertical: 0),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(30),
            borderSide: BorderSide.none,
          ),
        ),
      ),
    );
  }

  FutureBuilder<bool> _buildAction() {
    return FutureBuilder<bool>(
      future: futureNotificacoes,
      builder: (context, snapshot) {
        final naoLido = snapshot.data ?? false;
        return IconButton(
          icon: Icon(
            naoLido ? Icons.notifications : Icons.notifications_none,
            size: 30,
          ),
          onPressed: () async {
            await Navigator.of(context).push(
              MaterialPageRoute(builder: (context) => const NotificacoesPage()),
            );
            setState(() => futureNotificacoes = _verificarNotificacoes());
          },
        );
      },
    );
  }

  FloatingActionButton _buildFloatingActionButton() {
    return FloatingActionButton(
      onPressed: () {
      Navigator.of(context, rootNavigator: true).push(
        MaterialPageRoute(
          builder: (context) => const CriarPost(),
          fullscreenDialog: true,
        ),
      );
    },
      backgroundColor: Cores.verde,
      shape: const CircleBorder(),
      elevation: 15,
      child: Icon(Icons.edit, color: Colors.white),
    );
  }

  ListView buildListView(listaPosts) {
    return ListView.builder(
      padding: EdgeInsets.zero,
      itemCount: listaPosts.length,
      itemBuilder: (context, i) => BuildPost(post: listaPosts[i]),
    );
  }
}
