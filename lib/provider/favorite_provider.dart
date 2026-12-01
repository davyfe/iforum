import 'package:flutter/material.dart';
import '/domain/evento.dart';
import '/domain/livro.dart';

class FavoriteProvider extends ChangeNotifier {
  List<Evento> favoritos = [];
  List<Livro> livrosFavoritos = [];

  isEventFavorite(Evento evento) {
    for (var fav in favoritos) {
      if (fav.id == evento.id) {
        return true;
      }
    }
    return false;
  }

  toggleFavorite(Evento evento) {
    if (isEventFavorite(evento)) {
      favoritos.removeWhere((fav) => fav.id == evento.id);
    } else {
      favoritos.add(evento);
    }
    notifyListeners();
  }

  isLivroFavorito(Livro livro) {
    for (var fav in livrosFavoritos) {
      if (fav.titulo == livro.titulo && fav.autor == livro.autor) {
        return true;
      }
    }
    return false;
  }

  toggleLivro(Livro livro) {
    if (isLivroFavorito(livro)) {
      livrosFavoritos.removeWhere(
            (fav) => fav.titulo == livro.titulo && fav.autor == livro.autor,
      );
    } else {
      livrosFavoritos.add(livro);
    }
    notifyListeners();
  }
}