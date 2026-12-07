import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '/provider/favorite_provider.dart';
import '/domain/noticia.dart';
import '/widget/build_noticia.dart';
import '/widget/build_text.dart';
import '/cores.dart';

class FavoritosNoticiasPage extends StatefulWidget {
  const FavoritosNoticiasPage({super.key});

  @override
  State<FavoritosNoticiasPage> createState() => _FavoritosNoticiasPageState();
}

class _FavoritosNoticiasPageState extends State<FavoritosNoticiasPage> {
  @override
  Widget build(BuildContext context) {
    List<Noticia> lista = context.watch<FavoriteProvider>().noticiasFavoritas;

    return Scaffold(
      backgroundColor: Cores.fundo,
      appBar: AppBar(
        iconTheme: const IconThemeData(color: Colors.white),
        backgroundColor: Cores.verde,
        title: BuildText(
          'Notícias favoritas',
          bold: true,
          color: Colors.white,
          size: 20,
        ),
        centerTitle: true,
      ),
      body: lista.isEmpty
          ? Center(
        child: BuildText(
          'Nenhuma notícia favorita ainda',
          color: Cores.textoTerciario,
        ),
      )
          : ListView.builder(
        itemCount: lista.length,
        itemBuilder: (context, i) {
          final noticia = lista[i];
          return Dismissible(
            key: ValueKey('${noticia.titulo}-${noticia.autor}'),
            direction: DismissDirection.endToStart,
            background: Container(
              color: Colors.redAccent,
              alignment: Alignment.centerRight,
              padding: const EdgeInsets.only(right: 20),
              child: const Icon(Icons.delete, color: Colors.white),
            ),
            onDismissed: (_) => context
                .read<FavoriteProvider>()
                .removeNoticiaFavorite(noticia),
            child: BuildNoticia(noticia: noticia),
          );
        },
      ),
    );
  }
}