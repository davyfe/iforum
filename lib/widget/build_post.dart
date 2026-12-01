import 'package:flutter/material.dart';
import 'package:geocoding/geocoding.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '/domain/post.dart';
import '/pages/map_page.dart';
import '/pages/detail_page.dart';
import '/cores.dart';
import 'build_interaction.dart';
import 'build_text.dart';

class BuildPost extends StatefulWidget {
  final Post post;

  const BuildPost({super.key, required this.post});

  @override
  State<BuildPost> createState() => _BuildPostState();
}

class _BuildPostState extends State<BuildPost> {
  Post get post => widget.post;

  // Abre o mapa no local do post
  Future<void> _abrirMapa() async {
    LatLng? ponto;

    if (post.temLocal) {
      // Já tem coordenadas salvas
      ponto = LatLng(post.latitude!, post.longitude!);
    } else {
      // Converte o texto do local em coordenadas (geocoding)
      try {
        final Geocoding geocoding = Geocoding();
        List<Location> locations =
        await geocoding.locationFromAddress(post.local);
        ponto = LatLng(locations[0].latitude, locations[0].longitude);
      } catch (e) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Não foi possível encontrar o local.')),
        );
        return;
      }
    }

    if (!mounted) return;
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => MapPage(
          location: ponto!,
          titulo: post.local,
          descricao: post.local,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => DetailPage(post: post),
          ),
        );
      },
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.only(
              top: 15,
              bottom: 10,
              left: 20,
              right: 20,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    CircleAvatar(radius: 12, backgroundColor: Cores.avatar),
                    const SizedBox(width: 9),
                    BuildText(post.autor, bold: true),
                    const SizedBox(width: 10),
                    BuildText(post.tempo),
                    const Spacer(),
                    const Icon(Icons.more_horiz),
                  ],
                ),
                const SizedBox(height: 5),
                if (post.local.isNotEmpty) ...[
                  _buildLocal(),
                  const SizedBox(height: 5),
                ],
                BuildText(
                  post.titulo,
                  size: 20,
                  bold: true,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
                if (post.conteudo.isNotEmpty) ...[
                  const SizedBox(height: 5),
                  BuildText(
                    post.conteudo,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
                if (post.urlImagem.isNotEmpty) ...[
                  const SizedBox(height: 5),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.network(
                      post.urlImagem,
                      width: double.infinity,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) =>
                      const SizedBox.shrink(),
                    ),
                  ),
                ],
                if (post.anexo) ...[
                  const SizedBox(height: 5),
                  _buildAnexo('livro.pdf', '250 mb'),
                ],
                const SizedBox(height: 8),
                BuildInteractionBar(
                  likes: post.likes,
                  comentarios: post.comentarios,
                ),
              ],
            ),
          ),
          const Divider(color: Colors.black54, thickness: 0.5, height: 1),
        ],
      ),
    );
  }

  Widget _buildLocal() {
    return Row(
      children: [
        Icon(Icons.location_on, color: Cores.textoTerciario, size: 16),
        Flexible(
          child: TextButton(
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 4),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            onPressed: _abrirMapa,
            child: Text(
              post.local,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 12, color: Cores.textoTerciario),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildAnexo(String nome, String tamanho) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      width: 150,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.black54, width: 0.3),
      ),
      child: Row(
        children: [
          const Icon(Icons.picture_as_pdf, color: Colors.red, size: 30),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [BuildText(nome, bold: true), BuildText(tamanho)],
          ),
          const SizedBox(width: 8),
          const Icon(Icons.file_download_outlined, size: 18),
        ],
      ),
    );
  }
}