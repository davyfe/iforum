import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:iforum/db/noticia_dao.dart';
import '/widget/build_noticia.dart';
import '/widget/build_text.dart';
import '/cores.dart';
import '/locais.dart';
import '/domain/noticia.dart';
import '/pages/noticias_ifal_page.dart';
import '/pages/noticias_salvas_page.dart'; // Ajuste o caminho se o nome do arquivo for diferente
import '/pages/map_page.dart';

class Noticias extends StatefulWidget {
  const Noticias({super.key});

  @override
  State<Noticias> createState() => _NoticiasState();
}

class _NoticiasState extends State<Noticias> {
  late Future<List<Noticia>> futureListaNoticias;

  @override
  void initState() {
    super.initState();
    futureListaNoticias = NoticiaDao().listarNoticias();
  }

  void recarregar() {
    setState(() {
      futureListaNoticias = NoticiaDao().listarNoticias();
    });
  }

  Future<Position> _determinarPosicao() async {
    final servicoAtivo = await Geolocator.isLocationServiceEnabled();
    if (!servicoAtivo) {
      return Future.error('O serviço de localização está desativado.');
    }

    var permissao = await Geolocator.checkPermission();
    if (permissao == LocationPermission.denied) {
      permissao = await Geolocator.requestPermission();
      if (permissao == LocationPermission.denied) {
        return Future.error('Permissão de localização negada.');
      }
    }
    if (permissao == LocationPermission.deniedForever) {
      return Future.error(
          'Permissão negada permanentemente. Ative nas configurações do aparelho.');
    }

    return Geolocator.getCurrentPosition();
  }

  Future<void> _abrirMapaCampus() async {
    const destino = Locais.campusArapiraca;

    // Exibe loading enquanto obtém a posição do usuário
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(child: CircularProgressIndicator()),
    );

    try {
      final pos = await _determinarPosicao();
      if (!mounted) return;
      Navigator.pop(context); // Fecha o loading

      final minhaPos = LatLng(pos.latitude, pos.longitude);
      final distanciaKm = Geolocator.distanceBetween(
        pos.latitude,
        pos.longitude,
        destino.latitude,
        destino.longitude,
      ) /
          1000;

      final textoDistancia = '${distanciaKm.toStringAsFixed(2)} km de distância';

      final marcadores = <Marker>{
        Marker(
          markerId: const MarkerId('usuario'),
          position: minhaPos,
          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueAzure),
          infoWindow: InfoWindow(
            title: 'Você está aqui',
            snippet: textoDistancia,
          ),
        ),
        Marker(
          markerId: const MarkerId('destino'),
          position: destino,
          infoWindow: InfoWindow(
            title: 'IFAL - Campus Arapiraca',
            snippet: textoDistancia,
          ),
        ),
      };

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => MapPage(
            location: destino,
            titulo: 'Mapa (${distanciaKm.toStringAsFixed(2)} km)',
            descricao: 'IFAL - Campus Arapiraca',
            markers: marcadores,
          ),
        ),
      );
    } catch (erro) {
      if (!mounted) return;
      Navigator.pop(context); // Fecha o loading

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(erro.toString()),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Cores.fundo,
      appBar: AppBar(
        iconTheme: const IconThemeData(color: Colors.white),
        backgroundColor: Cores.verde,
        title: BuildText('Notícias', bold: true, color: Colors.white, size: 20),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.bookmarks_outlined),
            tooltip: 'Notícias salvas',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const NoticiasSalvasPage(),
                ),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.map_outlined),
            tooltip: 'Mapa do campus',
            onPressed: _abrirMapaCampus,
          ),
          IconButton(
            icon: const Icon(Icons.language_outlined),
            tooltip: 'Notícias Gerais',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const NoticiasIfal()),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.refresh_outlined),
            onPressed: recarregar,
          ),
          IconButton(icon: const Icon(Icons.search_outlined), onPressed: () {}),
        ],
      ),
      body: FutureBuilder(
        future: futureListaNoticias,
        builder: (context, snapshot) {
          if (snapshot.hasData) {
            List<Noticia> listaNoticias = snapshot.requireData;
            return buildListView(listaNoticias);
          }
          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.error_outline, color: Colors.grey, size: 48),
                  const SizedBox(height: 8),
                  BuildText('Erro ao carregar as notícias', color: Colors.red),
                  BuildText(snapshot.error.toString(), color: Colors.red),
                ],
              ),
            );
          }
          return const Center(child: CircularProgressIndicator());
        },
      ),
    );
  }

  ListView buildListView(listaNoticias) {
    return ListView.builder(
      padding: EdgeInsets.zero,
      itemCount: listaNoticias.length,
      itemBuilder: (context, i) => BuildNoticia(noticia: listaNoticias[i]),
    );
  }
}