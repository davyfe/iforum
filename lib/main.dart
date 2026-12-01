import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '/pages/home_page.dart';
import '/provider/favorite_provider.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [ChangeNotifierProvider(create: (_) => FavoriteProvider())],
      child: MaterialApp(home: const Home()),
    ),
  );
}