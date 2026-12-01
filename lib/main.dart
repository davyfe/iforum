import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '/pages/splash_page.dart';
import '/provider/noticia_provider.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => NoticiaFavoritaProvider()),
      ],
      child: const MaterialApp(
        debugShowCheckedModeBanner: false,
        home: SplashPage(),
      ),
    ),
  );
}