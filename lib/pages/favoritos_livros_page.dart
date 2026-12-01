import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '/provider/favorite_provider.dart';
import '/domain/livro.dart';
import '/widget/build_livro_card.dart';
import '/widget/build_text.dart';
import '/cores.dart';

class FavoritosLivrosPage extends StatefulWidget {
  const FavoritosLivrosPage({super.key});

  @override
  State<FavoritosLivrosPage> createState() => _FavoritosLivrosPageState();
}

class _FavoritosLivrosPageState extends State<FavoritosLivrosPage> {
  @override
  Widget build(BuildContext context) {
    List<Livro> lista = context.watch<FavoriteProvider>().livrosFavoritos;

    return Scaffold(
      backgroundColor: Cores.fundo,
      appBar: AppBar(
        iconTheme: const IconThemeData(color: Colors.white),
        backgroundColor: Cores.verde,
        title: BuildText(
          'Livros favoritos',
          bold: true,
          color: Colors.white,
          size: 20,
        ),
        centerTitle: true,
      ),
      body: lista.isEmpty
          ? Center(
        child: BuildText(
          'Nenhum livro favorito ainda',
          color: Cores.textoTerciario,
        ),
      )
          : GridView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: lista.length,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          childAspectRatio: 0.55,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
        ),
        itemBuilder: (context, i) => BuildLivroCard(livro: lista[i]),
      ),
    );
  }
}