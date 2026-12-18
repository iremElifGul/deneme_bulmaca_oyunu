import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Envanterdeki eşyalar.
enum Item {
  anahtar('Pirinç anahtar', '🗝️'),
  yagdanlik('Gaz yağı', '🛢️'),
  yildizNotu('Yıldız notu', '📜'),
  kol('Fener kolu', '🔧'),
  mercek('Cam mercek', '🔮');

  const Item(this.label, this.icon);
  final String label;
  final String icon;
}

/// Oyundaki ilerleme bayrakları.
class F {
  static const intro = 'intro';
  static const coat = 'palto_arandi';
  static const chestOpen = 'sandik_acik';
  static const chestLooted = 'sandik_bosaldi';
  static const drawerOpen = 'cekmece_acik';
  static const crankTaken = 'kol_alindi';
  static const starsSolved = 'yildizlar_cozuldu';
  static const lensTaken = 'mercek_alindi';
  static const oil = 'yag_kondu';
  static const lens = 'mercek_takildi';
  static const crank = 'kol_takildi';
  static const lit = 'fener_yandi';
  static const end = 'son';
}

/// Bulmaca cevapları.
const drawerCode = [2, 4, 1]; // Geminin ışığı: 2 kez, 4 kez, 1 kez yanar.
const starPattern = {0, 2, 4, 6, 7, 8}; // "Kuzey Kayığı" takımyıldızı (3x3).

class GameState extends ChangeNotifier {
  GameState(this._prefs) {
    _load();
  }

  static const _key = 'kayit_v1';
  final SharedPreferences? _prefs;

  final Set<String> flags = {};
  final List<Item> inventory = [];
  Item? selected;

  /// Ekranda kısa süre görünen mesaj. [messageId] her yeni mesajda artar.
  String? message;
  int messageId = 0;

  bool has(String flag) => flags.contains(flag);
  bool get lampReady => has(F.oil) && has(F.lens) && has(F.crank);

  void say(String text) {
    message = text;
    messageId++;
    notifyListeners();
  }

  void select(Item item) {
    selected = selected == item ? null : item;
    notifyListeners();
  }

  /// [flag] daha önce verilmediyse eşyaları envantere ekler.
  void give(String flag, List<Item> items, String text) {
    if (has(flag)) return;
    flags.add(flag);
    inventory.addAll(items);
    _save();
    say(text);
  }

  /// Seçili eşya [needed] ise onu harcar ve [flag]'i açar.
  bool useSelected(Item needed, String flag, String text) {
    if (selected != needed) return false;
    inventory.remove(needed);
    selected = null;
    flags.add(flag);
    _save();
    say(text);
    return true;
  }

  void setFlag(String flag, [String? text]) {
    flags.add(flag);
    _save();
    if (text != null) {
      say(text);
    } else {
      notifyListeners();
    }
  }

  void reset() {
    flags.clear();
    inventory.clear();
    selected = null;
    message = null;
    _prefs?.remove(_key);
    notifyListeners();
  }

  void _save() {
    _prefs?.setString(
      _key,
      jsonEncode({
        'flags': flags.toList(),
        'inv': inventory.map((i) => i.name).toList(),
      }),
    );
  }

  void _load() {
    final raw = _prefs?.getString(_key);
    if (raw == null) return;
    final data = jsonDecode(raw) as Map<String, dynamic>;
    flags.addAll((data['flags'] as List).cast<String>());
    inventory.addAll(
      (data['inv'] as List).map((n) => Item.values.byName(n as String)),
    );
  }
}
