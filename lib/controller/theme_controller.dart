import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeController extends ChangeNotifier{
  static const String _key = 'isDarkMode';
  ThemeMode _themeMode = ThemeMode.system; //Padrão do sistema caso não tenha salvo

  ThemeMode get themeMode => _themeMode;
  bool get isDarkMode => _themeMode == ThemeMode.dark;

  ThemeController() {
    _carregarTema();
  }

// Carrega a preferência salva ao iniciar o app
  Future<void> _carregarTema() async {
    final prefs = await SharedPreferences.getInstance();
    final isDark = prefs.getBool(_key);
    
    if (isDark != null) {
      _themeMode = isDark ? ThemeMode.dark : ThemeMode.light;
      notifyListeners();
    }
  }

  //Alterna o tema e salva a preferência
  Future<void> alternarTema() async{
    final prefs = await SharedPreferences.getInstance();
    if (_themeMode == ThemeMode.dark){
      _themeMode = ThemeMode.light;
      await prefs.setBool(_key, false);
    } else {
      _themeMode = ThemeMode.dark;
      await prefs.setBool(_key, true);
    }
    notifyListeners();
  }
}