import 'package:flutter/material.dart';
import '/domain/evento.dart';
import '/domain/livro.dart';

class FavoriteProvider extends ChangeNotifier {
  List<Evento> eventosFavoritos = [];
  List<Livro> livrosFavoritos = [];

  addEventoFavorite(Evento evento) {
    eventosFavoritos.add(evento);
    notifyListeners();
  }

  removeEventoFavorite(Evento evento) {
    eventosFavoritos.removeWhere((fav) => fav.id == evento.id);
    notifyListeners();
  }

  isEventoFavorite(Evento evento) {
    for (var fav in eventosFavoritos) {
      if (fav.id == evento.id) {
        return true;
      }
    }
    return false;
  }

  addLivroFavorite(Livro livro) {
    livrosFavoritos.add(livro);
    notifyListeners();
  }

  removeLivroFavorite(Livro livro) {
    livrosFavoritos.removeWhere(
          (fav) => fav.titulo == livro.titulo && fav.autor == livro.autor,
    );
    notifyListeners();
  }

  isLivroFavorite(Livro livro) {
    for (var fav in livrosFavoritos) {
      if (fav.titulo == livro.titulo && fav.autor == livro.autor) {
        return true;
      }
    }
    return false;
  }
}