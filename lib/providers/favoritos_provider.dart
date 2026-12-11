import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FavoritosProvider extends ChangeNotifier {
  static const _chave = 'especies_favoritas';
  Set<String> _favoritos = {};

  bool isFavorito(String nomeCientifico) => _favoritos.contains(nomeCientifico);

  Future<void> carregar() async {
    final prefs = await SharedPreferences.getInstance();
    _favoritos = (prefs.getStringList(_chave) ?? []).toSet();
    notifyListeners();
  }

  Future<void> alternar(String nomeCientifico) async {
    if (!_favoritos.remove(nomeCientifico)) {
      _favoritos.add(nomeCientifico);
    }
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_chave, _favoritos.toList());
  }
}
