import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '/provider/favorite_provider.dart';
import '/domain/livro.dart';
import '/cores.dart';
import 'build_text.dart';
import 'build_livro_detalhe.dart';

class BuildLivroCard extends StatefulWidget {
  final Livro livro;
  final VoidCallback? onTap; // se nulo, abre o detalhe do livro
  final String? subtitulo; // se nulo, mostra "autor · ano"
  final bool favoritavel; // mostra o marcador de favorito

  const BuildLivroCard({
    super.key,
    required this.livro,
    this.onTap,
    this.subtitulo,
    this.favoritavel = true,
  });

  @override
  State<BuildLivroCard> createState() => _BuildLivroCardState();
}

class _BuildLivroCardState extends State<BuildLivroCard> {
  Livro get livro => widget.livro;

  void onPressedFavorite() {
    final provider = context.read<FavoriteProvider>();

    if (provider.isLivroFavorite(livro)) {
      provider.removeLivroFavorite(livro);
    } else {
      provider.addLivroFavorite(livro);
    }
  }

  String get _autorAno =>
      [livro.autor, livro.ano].where((s) => s.isNotEmpty).join(' · ');

  void _abrirDetalhe() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => BuildLivroDetalhe(livro: livro),
    );
  }

  @override
  Widget build(BuildContext context) {
    bool isFavorite = context.watch<FavoriteProvider>().isLivroFavorite(livro);

    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: widget.onTap ?? _abrirDetalhe,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Stack(
              children: [
                Positioned.fill(
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.12),
                          blurRadius: 6,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Container(
                        width: double.infinity,
                        color: Cores.avatar.withValues(alpha: 0.15),
                        child: livro.capaUrl.isNotEmpty
                            ? Image.network(
                          livro.capaUrl,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) =>
                          const Icon(
                            Icons.menu_book,
                            size: 32,
                            color: Colors.grey,
                          ),
                        )
                            : const Icon(
                          Icons.menu_book,
                          size: 32,
                          color: Colors.grey,
                        ),
                      ),
                    ),
                  ),
                ),
                if (widget.favoritavel)
                  Positioned(
                    top: -2,
                    left: 2,
                    child: GestureDetector(
                      onTap: onPressedFavorite,
                      behavior: HitTestBehavior.opaque,
                      child: Padding(
                        padding: const EdgeInsets.all(2),
                        child: Icon(
                          isFavorite ? Icons.bookmark : Icons.bookmark_border,
                          size: 28,
                          color: isFavorite ? Cores.verde : Colors.white,
                          shadows: const [
                            Shadow(color: Colors.black54, blurRadius: 4),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 6),
          BuildText(
            livro.titulo,
            bold: true,
            size: 12,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 2),
          BuildText(
            widget.subtitulo ?? _autorAno,
            size: 11,
            color: Cores.textoTerciario,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}