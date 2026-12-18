# Son Işık

Sürüm: **1.0.0+1**

Tek odalı, Flutter ile yazılmış bir bulmaca oyunu prototipi.

Fırtınalı bir gecede fenerci dedenin torunusun. Fenerin ışığı sönmüş, rüzgâr kapıyı
sıkıştırmış ve bir gemi kayalıklara doğru geliyor. Odadaki ipuçlarını birleştirip
feneri yeniden yakman gerekiyor.

## Oda

Oklarla dört duvar arasında dönülür: **Pencere, Masa, Kapı, Fener**.
Eşyalar alttaki çantada durur. Bir eşyayı seçip sahnede bir yere dokunarak kullanırsın.

## Kodun yapısı

| Dosya | İçerik |
|---|---|
| `lib/game/game_state.dart` | İlerleme bayrakları, envanter, kayıt (`shared_preferences`) |
| `lib/game/painters.dart` | Bütün sahne çizimleri (`CustomPainter`, hazır görsel yok) |
| `lib/game/puzzles.dart` | Günlük, şifreli kilit, yıldız paneli pencereleri |
| `lib/game/room_screen.dart` | Duvarlar, tıklanabilir alanlar, çanta, giriş ve bitiş ekranları |

## Çalıştırma

```bash
flutter run
```

```bash
flutter test
```

Test, oyunu baştan sona kendisi oynar ve kaydın çalıştığını kontrol eder.
