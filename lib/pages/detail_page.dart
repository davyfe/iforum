import 'package:flutter/material.dart';
import '/domain/post.dart';
import '/pages/map_page.dart';
import '/cores.dart';
import '/widget/build_interaction.dart';
import '/widget/build_text.dart';
import 'package:provider/provider.dart';
import '/provider/post_provider.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class DetailPage extends StatelessWidget {
  final Post post;

  const DetailPage({super.key, required this.post});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Cores.fundo,
      appBar: AppBar(
        iconTheme: IconThemeData(color: Cores.verde),
        backgroundColor: Cores.fundo,
        title: const Text('Post'),
        actions: [
          IconButton(
            icon: Icon(
              context.watch<PostProvider>().isFavorite(post)
                  ? Icons.favorite
                  : Icons.favorite_border,
              color: Colors.redAccent,
            ),
            onPressed: () =>
                context.read<PostProvider>().toggleFavorite(post),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Autor e tempo
            Row(
              children: [
                CircleAvatar(radius: 16, backgroundColor: Cores.avatar),
                const SizedBox(width: 10),
                BuildText(post.autor, bold: true),
                const SizedBox(width: 10),
                BuildText(post.tempo),
              ],
            ),
            const SizedBox(height: 12),

            // Local (abre o mapa)
            _buildLocal(context),
            const SizedBox(height: 12),

            // Título completo
            BuildText(post.titulo, size: 24, bold: true),

            // Conteúdo completo
            if (post.conteudo.isNotEmpty) ...[
              const SizedBox(height: 12),
              BuildText(post.conteudo),
            ],

            // Imagem
            if (post.urlImagem.isNotEmpty) ...[
              const SizedBox(height: 16),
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

            const SizedBox(height: 16),
            BuildInteractionBar(
              likes: post.likes,
              comentarios: post.comentarios,
            ),
            const Divider(thickness: 0.5),

            // Espaço para a seção de comentários
            const SizedBox(height: 8),
            BuildText('Comentários', size: 18, bold: true),
          ],
        ),
      ),
    );
  }

  Widget _buildLocal(BuildContext context) {
    // Post sem local escolhido: não mostra nada
    if (!post.temLocal) return const SizedBox.shrink();

    return InkWell(
      onTap: () {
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
      child: Row(
        children: [
          Icon(Icons.location_on, color: Cores.textoTerciario, size: 18),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              post.local,
              style: TextStyle(fontSize: 13, color: Cores.textoTerciario),
            ),
          ),
        ],
      ),
    );
  }
}