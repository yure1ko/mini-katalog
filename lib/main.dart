import 'package:flutter/material.dart';

import 'models/product.dart';
import 'screens/cart_screen.dart';
import 'screens/detail_screen.dart';
import 'screens/home_screen.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(const MiniKatalogApp());
}

class MiniKatalogApp extends StatelessWidget {
  const MiniKatalogApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Tema modu degisince MaterialApp yeniden cizilir.
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: themeModeNotifier,
      builder: (context, mode, _) {
        return MaterialApp(
          title: 'Maison Éclat',
          debugShowCheckedModeBanner: false,
          theme: buildTheme(Brightness.light),
          darkTheme: buildTheme(Brightness.dark),
          themeMode: mode,
          // Named routes
          initialRoute: HomeScreen.routeName,
          routes: {
            HomeScreen.routeName: (_) => const HomeScreen(),
            CartScreen.routeName: (_) => const CartScreen(),
          },
          // Route Arguments ile urun tasinan sayfa
          onGenerateRoute: (settings) {
            if (settings.name == DetailScreen.routeName) {
              final product = settings.arguments as Product;
              return MaterialPageRoute(
                builder: (_) => DetailScreen(product: product),
                settings: settings,
              );
            }
            return null;
          },
        );
      },
    );
  }
}
