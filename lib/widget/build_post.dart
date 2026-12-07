import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '/provider/post_provider.dart';
import '../locais.dart';
import '/domain/post.dart';
import '/pages/map_page.dart';
import '/cores.dart';
import 'build_interaction.dart';
import 'build_text.dart';
import '/pages/detail_page.dart';
import 'package:geocoding/geocoding.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class BuildPost extends StatefulWidget {
  final Post post;

  const BuildPost({super.key, required this.post});

  @override
  State<BuildPost> createState() => _BuildPostState();
}

class _BuildPostState extends State<BuildPost> {
  Post get post => widget.post;

  @override
  Widget build(BuildContext context) {
    // watch: o card é reconstruído quando os favoritos mudam
    final favorito = context.watch<PostProvider>().isFavorite(post);

    return InkWell(
      onTap: () async {
        final Geocoding geocoding = Geocoding();
        List<Location> locations = await geocoding.locationFromAddress(
          'Gronausestraat 710, Enschede',
        );

        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => DetailPage(post: widget.post),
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
                    BuildText(widget.post.autor, bold: true),
                    const SizedBox(width: 10),
                    BuildText(widget.post.tempo),
                    const Spacer(),
                    // read: só dispara a ação, sem reconstruir por causa dele
                    IconButton(
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                      onPressed: () =>
                          context.read<PostProvider>().toggleFavorite(post),
                      icon: Icon(
                        favorito ? Icons.favorite : Icons.favorite_border,
                        color: favorito ? Colors.redAccent : Colors.black54,
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Icon(Icons.more_horiz),
                  ],
                ),
                const SizedBox(height: 5),
                _buildLocal(),
                const SizedBox(height: 5),
                BuildText(
                  widget.post.titulo,
                  size: 20,
                  bold: true,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
                if (widget.post.conteudo.isNotEmpty) ...[
                  const SizedBox(height: 5),
                  BuildText(
                    widget.post.conteudo,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
                if (widget.post.urlImagem.isNotEmpty) ...[
                  const SizedBox(height: 5),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.network(
                      widget.post.urlImagem,
                      width: double.infinity,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) =>
                      const SizedBox.shrink(),
                    ),
                  ),
                ],
                if (widget.post.anexo) ...[
                  const SizedBox(height: 5),
                  _buildAnexo('livro.pdf', '250 mb'),
                ],
                const SizedBox(height: 8),
                BuildInteractionBar(
                  likes: widget.post.likes,
                  comentarios: widget.post.comentarios,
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
    // Post sem local escolhido: não mostra nada
    if (!post.temLocal) return const SizedBox.shrink();

    return Row(
      children: [
        Icon(Icons.location_on, color: Cores.textoTerciario, size: 16),
        TextButton(
          style: TextButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 4),
            minimumSize: Size.zero,
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => MapPage(
                  location: LatLng(post.latitude!, post.longitude!),
                  titulo: post.local,
                  descricao: 'Local do post',
                ),
              ),
            );
          },
          child: Text(
            post.local,
            style: TextStyle(fontSize: 12, color: Cores.textoTerciario),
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