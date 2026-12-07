import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '/provider/favorite_provider.dart';
import '/domain/evento.dart';
import '/widget/build_evento_card.dart';
import '/widget/build_text.dart';
import '/cores.dart';

class FavoritosPage extends StatefulWidget {
  const FavoritosPage({super.key});

  @override
  State<FavoritosPage> createState() => _FavoritosPageState();
}

class _FavoritosPageState extends State<FavoritosPage> {
  @override
  Widget build(BuildContext context) {
    List<Evento> lista = context.watch<FavoriteProvider>().eventosFavoritos;

    return Scaffold(
      backgroundColor: Cores.fundo,
      appBar: AppBar(
        iconTheme: const IconThemeData(color: Colors.white),
        backgroundColor: Cores.verde,
        title: BuildText(
          'Eventos favoritos',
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
        itemBuilder: (context, i) => BuildEventoCard(evento: lista[i]),
      ),
    );
  }
}