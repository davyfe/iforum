import 'package:flutter/material.dart';
import '/domain/noticia.dart';

class NoticiaFavoritaProvider extends ChangeNotifier {
  final List<Noticia> _salvas = [];

  List<Noticia> get salvas => List.unmodifiable(_salvas);

  bool isSalva(Noticia noticia) =>
      _salvas.any((n) => n.titulo == noticia.titulo);

  /// Adiciona se não existe, remove se já existe.
  void alternar(Noticia noticia) {
    if (isSalva(noticia)) {
      _salvas.removeWhere((n) => n.titulo == noticia.titulo);
    } else {
      _salvas.add(noticia);
    }
    notifyListeners();
  }
}