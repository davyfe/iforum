import 'package:flutter/material.dart';
import 'package:iforum/api/post_api.dart';
import '/domain/post.dart';
import '/db/post_dao.dart';

class PostProvider extends ChangeNotifier {
  // Lista privada: só esta classe mexe nela
  final List<Post> _favoritos = [];
  final PostDao _dao = PostDao();
  final PostsApi _api = PostsApi();

  List<Post> posts = [];
  bool carregando = true;
  String? erro;

  Future<void> carregarPosts() async {
    try {

      posts = await _api.listarPosts();
      erro = null;
    } catch (e) {
      erro = e.toString();
    }
    carregando = false;
    notifyListeners();
  }

  Future<void> adicionarPost(Post post) async {
    await _dao.inserirPost(post);
    await carregarPosts();
  }

  // Getter público: as telas só conseguem ler, não alterar
  List<Post> get favoritos => List.unmodifiable(_favoritos);

  bool isFavorite(Post post) {
    if (post.id == null) return false;
    for (final fav in _favoritos) {
      if (fav.id == post.id) return true;
    }
    return false;
  }

  void addFavorite(Post post) {
    if (!isFavorite(post)) {
      _favoritos.add(post);
      notifyListeners();
    }
  }

  void removeFavorite(Post post) {
    _favoritos.removeWhere((fav) => fav.id == post.id);
    notifyListeners();
  }

  // Atalho para o botão: se é favorito remove, senão adiciona
  void toggleFavorite(Post post) {
    isFavorite(post) ? removeFavorite(post) : addFavorite(post);
  }
}