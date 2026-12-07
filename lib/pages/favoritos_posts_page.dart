import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '/provider/post_provider.dart';
import '/widget/build_post.dart';
import '/widget/build_text.dart';
import '/cores.dart';

class FavoritosPostsPage extends StatelessWidget {
  const FavoritosPostsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final lista = context.watch<PostProvider>().favoritos;

    return Scaffold(
      backgroundColor: Cores.fundo,
      appBar: AppBar(
        iconTheme: const IconThemeData(color: Colors.white),
        backgroundColor: Cores.verde,
        title: BuildText(
          'Posts favoritos',
          bold: true,
          color: Colors.white,
          size: 20,
        ),
        centerTitle: true,
      ),
      body: lista.isEmpty
          ? Center(
        child: BuildText(
          'Nenhum favorito ainda',
          color: Cores.textoTerciario,
        ),
      )
          : ListView.builder(
        itemCount: lista.length,
        itemBuilder: (context, i) => BuildPost(post: lista[i]),
      ),
    );
  }
}