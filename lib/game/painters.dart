import 'dart:math';

import 'package:flutter/material.dart';

import 'game_state.dart';

/// Renk paleti: gece mavisi + sıcak kehribar ışık.
class Pal {
  static const night = Color(0xFF0B1626);
  static const wall = Color(0xFF1B3A4B);
  static const wallDark = Color(0xFF12293A);
  static const wood = Color(0xFF7A4B2A);
  static const woodDark = Color(0xFF4E2E19);
  static const brass = Color(0xFFD9A441);
  static const amber = Color(0xFFFFC46B);
  static const cream = Color(0xFFF4E9D8);
  static const rust = Color(0xFFC8553D);
  static const sea = Color(0xFF1F4E5F);
}

/// Geminin ışığı 2, 4 ve 1 kez yanıp söner, sonra uzun bir ara verir.
bool shipLightOn(double t) {
  const on = 0.35, off = 0.35, gap = 1.3, tail = 2.6;
  final seq = <List<double>>[];
  var c = 0.0;
  for (final n in drawerCode) {
    for (var i = 0; i < n; i++) {
      seq.add([c, c + on]);
      c += on + off;
    }
    c += gap;
  }
  final period = c + tail;
  final x = t % period;
  return seq.any((s) => x >= s[0] && x < s[1]);
}

/// Dört duvardan birini çizer. [t] saniye cinsinden geçen süredir.
class RoomPainter extends CustomPainter {
  RoomPainter({required this.wall, required this.game, required this.time})
      : super(repaint: time);

  final int wall;
  final GameState game;
  final ValueNotifier<double> time;

  late Size _s;
  Rect r(double x, double y, double w, double h) =>
      Rect.fromLTWH(x * _s.width, y * _s.height, w * _s.width, h * _s.height);
  Offset o(double x, double y) => Offset(x * _s.width, y * _s.height);

  @override
  void paint(Canvas canvas, Size size) {
    _s = size;
    final t = time.value;
    _background(canvas);
    switch (wall) {
      case 0:
        _windowWall(canvas, t);
      case 1:
        _deskWall(canvas, t);
      case 2:
        _doorWall(canvas, t);
      case 3:
        _lampWall(canvas, t);
    }
    // Fener yanınca odaya sıcak bir ışık dolar.
    if (game.has(F.lit)) {
      canvas.drawRect(
        Offset.zero & size,
        Paint()..color = Pal.amber.withValues(alpha: 0.06),
      );
    }
  }

  void _background(Canvas c) {
    final all = Offset.zero & _s;
    c.drawRect(
      all,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Pal.wallDark, Pal.wall],
        ).createShader(all),
    );
    // Yuvarlak fener kulesi duvarı: dikey taş çizgileri.
    final line = Paint()
      ..color = Colors.black.withValues(alpha: 0.12)
      ..strokeWidth = 1;
    for (var y = 0.08; y < 0.8; y += 0.08) {
      c.drawLine(o(0, y), o(1, y), line);
    }
    // Ahşap zemin.
    final floor = r(0, 0.82, 1, 0.18);
    c.drawRect(floor, Paint()..color = Pal.woodDark);
    for (var x = 0.0; x < 1; x += 0.125) {
      c.drawLine(o(x, 0.82), o(x - 0.05, 1), line);
    }
    c.drawRect(r(0, 0.815, 1, 0.012), Paint()..color = Pal.wood);
  }

  // ───────────────────────── Duvar 1: Pencere
  void _windowWall(Canvas c, double t) {
    final win = r(0.16, 0.08, 0.68, 0.5);
    final arch = RRect.fromRectAndCorners(
      win,
      topLeft: Radius.circular(win.width / 2),
      topRight: Radius.circular(win.width / 2),
    );
    final lit = game.has(F.lit);
    c.save();
    c.clipRRect(arch);
    // Gökyüzü.
    c.drawRect(
      win,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: lit
              ? const [Color(0xFF2B3F6B), Color(0xFF7A6A8E)]
              : const [Color(0xFF070D18), Color(0xFF1E2C44)],
        ).createShader(win),
    );
    // Yıldızlar (fırtına dinince).
    if (lit) {
      final rnd = Random(4);
      for (var i = 0; i < 30; i++) {
        final p = Offset(
          win.left + rnd.nextDouble() * win.width,
          win.top + rnd.nextDouble() * win.height * 0.55,
        );
        final a = 0.4 + 0.6 * (0.5 + 0.5 * sin(t * 2 + i));
        c.drawCircle(p, 1.3, Paint()..color = Colors.white.withValues(alpha: a));
      }
    }
    // Deniz ve dalgalar.
    final seaTop = win.top + win.height * 0.68;
    c.drawRect(
      Rect.fromLTRB(win.left, seaTop, win.right, win.bottom),
      Paint()..color = lit ? const Color(0xFF2F5F73) : Pal.sea,
    );
    final wave = Paint()
      ..color = Colors.white.withValues(alpha: 0.25)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    for (var k = 0; k < 3; k++) {
      final path = Path();
      final y = seaTop + 8 + k * 14.0;
      for (var x = win.left; x <= win.right; x += 4) {
        final yy = y + sin(x / 18 + t * (lit ? 1 : 2.5) + k) * (lit ? 2 : 4);
        x == win.left ? path.moveTo(x, yy) : path.lineTo(x, yy);
      }
      c.drawPath(path, wave);
    }
    // Kayalıklar.
    final rock = Path()
      ..moveTo(win.left, win.bottom)
      ..lineTo(win.left + win.width * 0.08, seaTop - 6)
      ..lineTo(win.left + win.width * 0.2, seaTop + 4)
      ..lineTo(win.left + win.width * 0.3, seaTop - 12)
      ..lineTo(win.left + win.width * 0.42, win.bottom)
      ..close();
    c.drawPath(rock, Paint()..color = const Color(0xFF0A1118));
    // Gemi: fener yanınca açığa döner.
    final shipX = lit
        ? win.left + win.width * (0.72 + 0.05 * sin(t * 0.3))
        : win.left + win.width * (0.62 + 0.02 * sin(t * 0.7));
    final shipY = seaTop + 2 + sin(t * 1.6) * 2;
    final hull = Path()
      ..moveTo(shipX - 22, shipY)
      ..lineTo(shipX + 22, shipY)
      ..lineTo(shipX + 15, shipY + 9)
      ..lineTo(shipX - 15, shipY + 9)
      ..close();
    final dark = Paint()..color = const Color(0xFF05080D);
    c.drawPath(hull, dark);
    c.drawRect(Rect.fromLTWH(shipX - 1, shipY - 26, 2, 26), dark);
    c.drawPath(
      Path()
        ..moveTo(shipX + 1, shipY - 24)
        ..lineTo(shipX + 16, shipY - 4)
        ..lineTo(shipX + 1, shipY - 4)
        ..close(),
      dark,
    );
    if (lit || shipLightOn(t)) {
      final lp = Offset(shipX - 1, shipY - 28);
      c.drawCircle(
        lp,
        10,
        Paint()
          ..color = Pal.amber.withValues(alpha: 0.35)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
      );
      c.drawCircle(lp, 3, Paint()..color = Pal.amber);
    }
    // Fenerin dönen ışık huzmesi.
    if (lit) {
      final ang = (t * 0.8) % (2 * pi);
      final origin = Offset(win.left - 20, win.top + win.height * 0.45);
      final dx = cos(ang), dy = sin(ang) * 0.25;
      final beam = Path()
        ..moveTo(origin.dx, origin.dy)
        ..lineTo(origin.dx + dx * 900, origin.dy + (dy - 0.06) * 900)
        ..lineTo(origin.dx + dx * 900, origin.dy + (dy + 0.06) * 900)
        ..close();
      c.drawPath(beam, Paint()..color = Pal.amber.withValues(alpha: 0.12 * max(0, dx)));
    } else {
      // Yağmur.
      final rain = Paint()
        ..color = Colors.white.withValues(alpha: 0.18)
        ..strokeWidth = 1;
      final rnd = Random(1);
      for (var i = 0; i < 60; i++) {
        final x0 = win.left + rnd.nextDouble() * win.width;
        final speed = 300 + rnd.nextDouble() * 200;
        final y0 = win.top + ((rnd.nextDouble() * win.height + t * speed) % win.height);
        c.drawLine(Offset(x0, y0), Offset(x0 - 4, y0 + 12), rain);
      }
      // Ara sıra şimşek.
      if ((t % 9) < 0.12) {
        c.drawRect(win, Paint()..color = Colors.white.withValues(alpha: 0.35));
      }
    }
    c.restore();
    // Pencere çerçevesi.
    final frame = Paint()
      ..color = Pal.woodDark
      ..style = PaintingStyle.stroke
      ..strokeWidth = 7;
    c.drawRRect(arch, frame);
    final bar = Paint()
      ..color = Pal.woodDark
      ..strokeWidth = 4;
    c.drawLine(Offset(win.center.dx, win.top), Offset(win.center.dx, win.bottom), bar);
    c.drawLine(Offset(win.left, win.top + win.height * 0.55),
        Offset(win.right, win.top + win.height * 0.55), bar);
    c.drawRect(r(0.12, 0.58, 0.76, 0.025), Paint()..color = Pal.wood);

    // Sandık.
    final chest = r(0.3, 0.66, 0.4, 0.17);
    final open = game.has(F.chestOpen);
    final body = Rect.fromLTRB(chest.left, chest.top + chest.height * 0.35, chest.right, chest.bottom);
    c.drawRRect(RRect.fromRectAndRadius(body, const Radius.circular(4)), Paint()..color = Pal.wood);
    if (open) {
      c.drawRect(body.deflate(5).topLeft & Size(body.width - 10, 10), Paint()..color = const Color(0xFF1A0F08));
      final lid = Rect.fromLTWH(chest.left, chest.top - chest.height * 0.2, chest.width, chest.height * 0.35);
      c.drawRRect(RRect.fromRectAndRadius(lid, const Radius.circular(6)), Paint()..color = Pal.woodDark);
      if (!game.has(F.chestLooted)) {
        c.drawCircle(body.center.translate(0, -body.height * 0.25), 6,
            Paint()..color = Pal.amber.withValues(alpha: 0.7 + 0.3 * sin(t * 4)));
      }
    } else {
      final lid = Rect.fromLTWH(chest.left, chest.top, chest.width, chest.height * 0.4);
      c.drawRRect(
        RRect.fromRectAndCorners(lid, topLeft: const Radius.circular(14), topRight: const Radius.circular(14)),
        Paint()..color = Pal.woodDark,
      );
      c.drawRect(Rect.fromCenter(center: Offset(chest.center.dx, lid.bottom), width: 14, height: 18),
          Paint()..color = Pal.brass);
    }
    final band = Paint()..color = Pal.brass.withValues(alpha: 0.8);
    c.drawRect(Rect.fromLTWH(body.left + body.width * 0.15, body.top, 4, body.height), band);
    c.drawRect(Rect.fromLTWH(body.right - body.width * 0.15 - 4, body.top, 4, body.height), band);
  }

  // ───────────────────────── Duvar 2: Masa
  void _deskWall(Canvas c, double t) {
    // Deniz haritası.
    final map = r(0.2, 0.1, 0.6, 0.3);
    c.drawRect(map, Paint()..color = Pal.cream.withValues(alpha: 0.85));
    final ink = Paint()
      ..color = const Color(0xFF6B4E3D)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    final coast = Path()..moveTo(map.left + 10, map.bottom - 20);
    for (var i = 1; i <= 8; i++) {
      coast.lineTo(map.left + 10 + i * map.width / 9, map.bottom - 20 - sin(i * 1.7) * 18 - i * 4);
    }
    c.drawPath(coast, ink);
    c.drawCircle(Offset(map.left + map.width * 0.7, map.top + map.height * 0.35), 14, ink);
    c.drawLine(Offset(map.left + map.width * 0.7, map.top + map.height * 0.35 - 20),
        Offset(map.left + map.width * 0.7, map.top + map.height * 0.35 + 20), ink);
    c.drawRect(map, ink..color = Pal.woodDark..strokeWidth = 4);

    // Masa.
    final top = r(0.06, 0.52, 0.88, 0.05);
    c.drawRect(top, Paint()..color = Pal.wood);
    final leg = Paint()..color = Pal.woodDark;
    c.drawRect(r(0.09, 0.57, 0.05, 0.25), leg);
    c.drawRect(r(0.86, 0.57, 0.05, 0.25), leg);
    c.drawRect(r(0.06, 0.57, 0.88, 0.12), Paint()..color = Pal.woodDark);

    // Çekmece: üç kadranlı kilit.
    final open = game.has(F.drawerOpen);
    final drawer = open ? r(0.31, 0.6, 0.38, 0.12) : r(0.34, 0.58, 0.32, 0.1);
    c.drawRRect(RRect.fromRectAndRadius(drawer, const Radius.circular(3)), Paint()..color = Pal.wood);
    if (open) {
      c.drawRect(Rect.fromLTWH(drawer.left + 6, drawer.top + 4, drawer.width - 12, 8),
          Paint()..color = const Color(0xFF1A0F08));
      if (!game.has(F.crankTaken)) {
        c.drawCircle(drawer.center, 6, Paint()..color = Pal.amber.withValues(alpha: 0.7 + 0.3 * sin(t * 4)));
      }
    } else {
      for (var i = 0; i < 3; i++) {
        c.drawCircle(Offset(drawer.left + drawer.width * (0.3 + i * 0.2), drawer.center.dy), 7,
            Paint()..color = Pal.brass);
      }
    }

    // Günlük.
    final book = r(0.16, 0.465, 0.24, 0.06);
    c.drawRRect(RRect.fromRectAndRadius(book, const Radius.circular(3)), Paint()..color = Pal.rust);
    c.drawRect(Rect.fromLTWH(book.left, book.bottom - 5, book.width, 4), Paint()..color = Pal.cream);

    // Mum ve titreyen alev.
    final candleBase = o(0.75, 0.52);
    c.drawRect(Rect.fromLTWH(candleBase.dx - 7, candleBase.dy - 40, 14, 40), Paint()..color = Pal.cream);
    final flick = 1 + 0.15 * sin(t * 13) + 0.1 * sin(t * 7.3);
    final flame = Offset(candleBase.dx, candleBase.dy - 50);
    c.drawCircle(
      flame,
      60 * flick,
      Paint()
        ..shader = RadialGradient(colors: [
          Pal.amber.withValues(alpha: 0.35),
          Pal.amber.withValues(alpha: 0),
        ]).createShader(Rect.fromCircle(center: flame, radius: 60 * flick)),
    );
    c.drawOval(Rect.fromCenter(center: flame, width: 9, height: 18 * flick), Paint()..color = Pal.amber);
  }

  // ───────────────────────── Duvar 3: Kapı
  void _doorWall(Canvas c, double t) {
    final door = r(0.34, 0.18, 0.32, 0.64);
    final lit = game.has(F.lit);
    if (lit) {
      // Aralık kapıdan sabah ışığı.
      c.drawRect(door, Paint()..color = const Color(0xFFFFE2A8));
      final ajar = Rect.fromLTWH(door.left, door.top, door.width * 0.55, door.height);
      c.drawRect(ajar, Paint()..color = Pal.wood);
    } else {
      c.drawRRect(
        RRect.fromRectAndCorners(door, topLeft: const Radius.circular(8), topRight: const Radius.circular(8)),
        Paint()..color = Pal.wood,
      );
      final plank = Paint()
        ..color = Pal.woodDark
        ..strokeWidth = 2;
      for (var i = 1; i < 4; i++) {
        final x = door.left + door.width * i / 4;
        c.drawLine(Offset(x, door.top), Offset(x, door.bottom), plank);
      }
      c.drawCircle(Offset(door.center.dx, door.top + door.height * 0.22), door.width * 0.17,
          Paint()..color = const Color(0xFF0D1A2A));
      c.drawCircle(Offset(door.center.dx, door.top + door.height * 0.22), door.width * 0.17,
          Paint()
            ..color = Pal.brass
            ..style = PaintingStyle.stroke
            ..strokeWidth = 4);
      c.drawCircle(Offset(door.right - 14, door.center.dy), 6, Paint()..color = Pal.brass);
    }

    // Askılık ve palto.
    c.drawRect(r(0.13, 0.2, 0.015, 0.62), Paint()..color = Pal.woodDark);
    c.drawCircle(o(0.137, 0.22), 6, Paint()..color = Pal.brass);
    final coat = Path()
      ..moveTo(_s.width * 0.137, _s.height * 0.24)
      ..lineTo(_s.width * 0.22, _s.height * 0.3)
      ..lineTo(_s.width * 0.24, _s.height * 0.6)
      ..lineTo(_s.width * 0.04, _s.height * 0.6)
      ..lineTo(_s.width * 0.06, _s.height * 0.3)
      ..close();
    c.drawPath(coat, Paint()..color = const Color(0xFF7D2E2A));
    c.drawRect(r(0.16, 0.45, 0.06, 0.04), Paint()..color = const Color(0xFF5A1F1C));
    if (!game.has(F.coat)) {
      c.drawCircle(o(0.19, 0.47), 3, Paint()..color = Pal.brass.withValues(alpha: 0.6 + 0.4 * sin(t * 3)));
    }

    // Çerçeveli resim: fenerin çizimi.
    final frame = r(0.74, 0.26, 0.18, 0.2);
    c.drawRect(frame, Paint()..color = Pal.cream);
    c.drawRect(frame, Paint()
      ..color = Pal.brass
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5);
    final tower = Path()
      ..moveTo(frame.center.dx - 8, frame.bottom - 6)
      ..lineTo(frame.center.dx - 4, frame.top + 18)
      ..lineTo(frame.center.dx + 4, frame.top + 18)
      ..lineTo(frame.center.dx + 8, frame.bottom - 6)
      ..close();
    c.drawPath(tower, Paint()..color = Pal.rust);
    c.drawCircle(Offset(frame.center.dx, frame.top + 14), 5, Paint()..color = Pal.amber);
  }

  // ───────────────────────── Duvar 4: Fener mekanizması
  void _lampWall(Canvas c, double t) {
    final lit = game.has(F.lit);
    final center = o(0.42, 0.36);
    final radius = _s.width * 0.2;
    if (lit) {
      // Dönen ışınlar.
      for (var i = 0; i < 8; i++) {
        final a = t * 0.6 + i * pi / 4;
        final ray = Path()
          ..moveTo(center.dx, center.dy)
          ..lineTo(center.dx + cos(a - 0.08) * 600, center.dy + sin(a - 0.08) * 600)
          ..lineTo(center.dx + cos(a + 0.08) * 600, center.dy + sin(a + 0.08) * 600)
          ..close();
        c.drawPath(ray, Paint()..color = Pal.amber.withValues(alpha: 0.07));
      }
      c.drawCircle(
        center,
        radius * 2.2,
        Paint()
          ..shader = RadialGradient(colors: [
            Pal.amber.withValues(alpha: 0.6),
            Pal.amber.withValues(alpha: 0),
          ]).createShader(Rect.fromCircle(center: center, radius: radius * 2.2)),
      );
    }
    // Pirinç gövde.
    final base = r(0.27, 0.56, 0.3, 0.26);
    c.drawRRect(RRect.fromRectAndRadius(base, const Radius.circular(6)), Paint()..color = Pal.brass);
    c.drawRect(r(0.24, 0.53, 0.36, 0.035), Paint()..color = const Color(0xFFB0832E));
    // Yağ haznesi (gövdedeki pencere).
    final tank = r(0.33, 0.62, 0.18, 0.1);
    c.drawRRect(RRect.fromRectAndRadius(tank, const Radius.circular(4)), Paint()..color = const Color(0xFF2A1C0C));
    if (game.has(F.oil)) {
      final level = Rect.fromLTRB(tank.left, tank.top + tank.height * 0.35, tank.right, tank.bottom);
      c.drawRRect(RRect.fromRectAndRadius(level, const Radius.circular(4)),
          Paint()..color = const Color(0xFFE0A23A).withValues(alpha: 0.8));
    }
    // Cam kubbe ve mercek.
    c.drawCircle(center, radius, Paint()..color = lit ? Pal.amber : const Color(0xFF223B4D));
    if (game.has(F.lens)) {
      final ring = Paint()
        ..color = Colors.white.withValues(alpha: lit ? 0.7 : 0.35)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2;
      for (var k = 1; k <= 4; k++) {
        c.drawCircle(center, radius * k / 4.5, ring);
      }
    } else {
      c.drawCircle(center, radius * 0.55, Paint()
        ..color = Colors.white.withValues(alpha: 0.15)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2);
    }
    c.drawCircle(center, radius, Paint()
      ..color = Pal.brass
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6);
    // Kol yuvası (sağ yan).
    final socket = o(0.58, 0.66);
    c.drawCircle(socket, 9, Paint()..color = const Color(0xFF6B4E20));
    if (game.has(F.crank)) {
      final a = lit ? t * 3 : 0.6;
      final end = socket + Offset(cos(a), sin(a)) * 34;
      c.drawLine(socket, end, Paint()
        ..color = const Color(0xFF8A8F96)
        ..strokeWidth = 6
        ..strokeCap = StrokeCap.round);
      c.drawCircle(end, 7, Paint()..color = Pal.woodDark);
    }

    // Raf ve yıldız paneli.
    final shelf = r(0.68, 0.16, 0.27, 0.48);
    c.drawRect(shelf, Paint()..color = Pal.woodDark);
    final panel = r(0.7, 0.19, 0.23, 0.18);
    c.drawRect(panel, Paint()..color = const Color(0xFF0D1A2A));
    final solved = game.has(F.starsSolved);
    for (var i = 0; i < 9; i++) {
      final p = Offset(
        panel.left + panel.width * (0.2 + (i % 3) * 0.3),
        panel.top + panel.height * (0.2 + (i ~/ 3) * 0.3),
      );
      final on = solved && starPattern.contains(i);
      c.drawCircle(p, 4, Paint()..color = on ? Pal.amber : Colors.white.withValues(alpha: 0.2));
    }
    // Gizli bölme.
    final comp = r(0.72, 0.42, 0.19, 0.17);
    if (solved) {
      c.drawRect(comp, Paint()..color = const Color(0xFF1A0F08));
      if (!game.has(F.lensTaken)) {
        c.drawCircle(comp.center, 12, Paint()..color = const Color(0xFF9FD4E8).withValues(alpha: 0.8));
        c.drawCircle(comp.center, 12 + 3 * sin(t * 4), Paint()
          ..color = Colors.white.withValues(alpha: 0.4)
          ..style = PaintingStyle.stroke);
      }
    } else {
      c.drawRect(comp, Paint()..color = Pal.wood);
      c.drawCircle(comp.center, 3, Paint()..color = Pal.brass);
    }
  }

  @override
  bool shouldRepaint(RoomPainter old) => true;
}

/// Yıldız notunda çizili "Kuzey Kayığı" takımyıldızı.
class StarNotePainter extends CustomPainter {
  @override
  void paint(Canvas c, Size s) {
    Offset p(int i) => Offset(s.width * (0.2 + (i % 3) * 0.3), s.height * (0.2 + (i ~/ 3) * 0.3));
    final ink = Paint()
      ..color = const Color(0xFF4A3426)
      ..strokeWidth = 1.5;
    const lines = [[0, 4], [2, 4], [4, 7], [6, 7], [7, 8]];
    for (final l in lines) {
      c.drawLine(p(l[0]), p(l[1]), ink);
    }
    for (final i in starPattern) {
      c.drawCircle(p(i), 6, Paint()..color = const Color(0xFF4A3426));
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}
