import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'controller/colecao_controller.dart';
import 'controller/item_controller.dart';
import 'controller/theme_controller.dart';
import 'view/login_screen.dart'; // Importe a LoginScreen aqui

void main() {
  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ColecaoController()),
        ChangeNotifierProvider(create: (_) => ItemController()),
        ChangeNotifierProvider(create: (_) => ThemeController()),
      ],
      child: Consumer<ThemeController>(
        builder: (context, themeCtrl, _) {
          return MaterialApp(
            title: 'Minhas Coleções',
            debugShowCheckedModeBanner: false, 
            themeMode: themeCtrl.themeMode, 
            theme: ThemeData(
              brightness: Brightness.light,
              useMaterial3: true,
              colorSchemeSeed: Colors.blue,
            ),
            darkTheme: ThemeData(
              brightness: Brightness.dark,
              useMaterial3: true,
              colorSchemeSeed: Colors.blue,
            ),
            
            // ALTERADO AQUI: O app agora começa na tela de login
            home: const LoginScreen(), 
          );
        },
      ),
    );
  }
}