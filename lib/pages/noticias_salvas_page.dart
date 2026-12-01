import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '/cores.dart';
import '/widget/build_noticia.dart';
import '/widget/build_text.dart';
import '/provider/noticia_provider.dart';

class NoticiasSalvasPage extends StatelessWidget {
  const NoticiasSalvasPage({super.key});

  @override
  Widget build(BuildContext context) {
    final salvas = context.watch<NoticiaFavoritaProvider>().salvas;

    return Scaffold(
      backgroundColor: Cores.fundo,
      appBar: AppBar(
        iconTheme: const IconThemeData(color: Colors.white),
        backgroundColor: Cores.verde,
        title: BuildText('Notícias salvas',
            bold: true, color: Colors.white, size: 20),
        centerTitle: true,
      ),
      body: salvas.isEmpty
          ? Center(
        child: BuildText('Nenhuma notícia salva ainda',
            color: Cores.textoTerciario),
      )
          : ListView.builder(
        itemCount: salvas.length,
        itemBuilder: (context, i) {
          final noticia = salvas[i];
          return Dismissible(
            key: ValueKey(noticia.titulo),
            direction: DismissDirection.endToStart,
            background: Container(
              color: Colors.redAccent,
              alignment: Alignment.centerRight,
              padding: const EdgeInsets.only(right: 20),
              child: const Icon(Icons.delete, color: Colors.white),
            ),
            onDismissed: (_) => context
                .read<NoticiaFavoritaProvider>()
                .alternar(noticia),
            child: BuildNoticia(noticia: noticia),
          );
        },
      ),
    );
  }
}