import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '/cores.dart';
import '/domain/evento.dart';
import '/provider/favorite_provider.dart';
import '/widget/build_evento_card.dart';
import '/widget/build_text.dart';
import '../db/evento_dao.dart'; // porque caiu a api
import 'favoritos_eventos_page.dart';

class Eventos extends StatefulWidget {
  const Eventos({super.key});

  @override
  State<StatefulWidget> createState() => _EventosState();
}

class _EventosState extends State<Eventos> {
  late Future<List<Evento>> futureEventos = EventoDao().listarEventos();
  final _pesquisaController = TextEditingController();

  String aba = 'programacao';
  String termoPesquisa = '';
  bool filtrarFavoritos = false;

  void recarregar() {
    setState(() {
      futureEventos = EventoDao().listarEventos();
    });
  }

  List<Evento> _filtrar(List<Evento> eventos) {
    List<Evento> lista = [];
    for (var e in eventos) {
      if (aba == 'agenda' && !e.inscrito) continue;
      if (aba != 'agenda' && e.inscrito) continue;
      if (termoPesquisa.isNotEmpty &&
          !e.titulo.toLowerCase().contains(termoPesquisa.toLowerCase())) {
        continue;
      }
      if (filtrarFavoritos &&
          !context.read<FavoriteProvider>().isEventoFavorite(e)) {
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
            icon: const Icon(Icons.favorite_border),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (context) => const FavoritosPage()),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          _buildAbas(),
          Expanded(
            child: FutureBuilder<List<Evento>>(
              future: futureEventos,
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return Center(
                    child: BuildText(
                      'Erro ao carregar eventos',
                      color: Colors.red,
                    ),
                  );
                }
                final lista = _filtrar(snapshot.data!);
                if (lista.isEmpty) {
                  return Center(
                    child: BuildText(
                      'Nenhum evento encontrado',
                      color: Cores.textoTerciario,
                    ),
                  );
                }
                return ListView.builder(
                  padding: const EdgeInsets.only(top: 8, bottom: 16),
                  itemCount: lista.length,
                  itemBuilder: (context, i) => BuildEventoCard(
                    evento: lista[i],
                    onAlterado: () => setState(() {}),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAbas() {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(30),
      ),
      child: Row(
        children: [
          for (var item in {
            'programacao': 'Programação',
            'agenda': 'Minha Agenda',
          }.entries)
            Expanded(
              child: InkWell(
                borderRadius: BorderRadius.circular(30),
                onTap: () => setState(() => aba = item.key),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  decoration: BoxDecoration(
                    color: aba == item.key ? Cores.verde : Colors.transparent,
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: Center(
                    child: BuildText(
                      item.value,
                      bold: true,
                      color: aba == item.key
                          ? Colors.white
                          : Cores.textoTerciario,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildBarraPesquisa() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(0, 4, 16, 8),
      child: TextField(
        controller: _pesquisaController,
        onChanged: (valor) => setState(() => termoPesquisa = valor),
        decoration: InputDecoration(
          hintText: 'Pesquisar eventos...',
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
}
