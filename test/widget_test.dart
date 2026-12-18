import 'package:deneme_bulmaca_oyunu/game/game_state.dart';
import 'package:deneme_bulmaca_oyunu/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  Future<void> tap(WidgetTester t, String key) async {
    await t.tap(find.byKey(Key(key)));
    await t.pump(const Duration(milliseconds: 400));
  }

  Future<void> turn(WidgetTester t, int n) async {
    for (var i = 0; i < n; i++) {
      await tap(t, 'sag');
    }
  }

  testWidgets('Oyun baştan sona oynanabiliyor ve kaydediliyor', (t) async {
    t.view.physicalSize = const Size(1170, 2532);
    t.view.devicePixelRatio = 3;
    addTearDown(t.view.reset);
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final game = GameState(prefs);
    await t.pumpWidget(SonIsikApp(game: game));

    await tap(t, 'Başla');

    // Kapı duvarı: paltodan anahtar.
    await turn(t, 2);
    await tap(t, 'spot_palto');
    expect(game.inventory, [Item.anahtar]);

    // Pencere: anahtarla sandığı aç, içini al.
    await turn(t, 2);
    await tap(t, 'item_anahtar');
    await tap(t, 'spot_sandik');
    await tap(t, 'spot_sandik');
    expect(game.inventory, [Item.yagdanlik, Item.yildizNotu]);

    // Masa: çekmece şifresi 241.
    await turn(t, 1);
    await tap(t, 'spot_cekmece');
    for (var i = 0; i < 2; i++) {
      await tap(t, 'up0');
    }
    for (var i = 0; i < 4; i++) {
      await tap(t, 'up1');
    }
    await tap(t, 'up2');
    await t.pump(const Duration(seconds: 1));
    expect(game.has(F.drawerOpen), isTrue);
    await tap(t, 'spot_cekmece');
    expect(game.inventory, contains(Item.kol));

    // Fener duvarı: yıldız paneli ve mercek.
    await turn(t, 2);
    await tap(t, 'spot_panel');
    for (final i in starPattern) {
      await tap(t, 'star$i');
    }
    await t.pump(const Duration(seconds: 1));
    expect(game.has(F.starsSolved), isTrue);
    await tap(t, 'spot_bolme');

    // Feneri kur ve yak.
    for (final item in [Item.yagdanlik, Item.mercek, Item.kol]) {
      await tap(t, 'item_${item.name}');
      await tap(t, 'spot_fener');
    }
    await tap(t, 'spot_fener');
    expect(game.has(F.lit), isTrue);

    // Kayıt: yeni bir GameState aynı durumu okur.
    expect(GameState(prefs).has(F.lit), isTrue);

    // Kapıdan çık.
    await turn(t, 3);
    await tap(t, 'spot_kapi');
    expect(find.text('Sabah'), findsOneWidget);

    await tap(t, 'Baştan oyna');
    expect(game.flags, isEmpty);
    expect(GameState(prefs).flags, isEmpty);
  });
}
