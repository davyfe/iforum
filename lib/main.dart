import 'package:flutter/material.dart';
import '/pages/splash_page.dart';
import 'package:provider/provider.dart';
import '/provider/favorite_provider.dart';
import '/provider/post_provider.dart';


void main() {
  runApp(
    MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => FavoriteProvider()),
          ChangeNotifierProvider(create: (_) => PostProvider()),
          ChangeNotifierProvider(create: (_) => PostProvider()..carregarPosts()),
        ],
      child: MaterialApp(home: const SplashPage()),
    ),
  );
}