import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import 'game_state.dart';
import 'painters.dart';
import 'puzzles.dart';

/// Sahne üzerindeki tıklanabilir alan (0..1 oranlarıyla).
class _Spot {
  const _Spot(this.id, this.x, this.y, this.w, this.h);
  final String id;
  final double x, y, w, h;
}

const _wallNames = ['Pencere', 'Masa', 'Kapı', 'Fener'];

const _spots = <List<_Spot>>[
  [_Spot('pencere', 0.16, 0.08, 0.68, 0.5), _Spot('sandik', 0.3, 0.62, 0.4, 0.21)],
  [
    _Spot('harita', 0.2, 0.1, 0.6, 0.3),
    _Spot('gunluk', 0.14, 0.44, 0.28, 0.1),
    _Spot('cekmece', 0.3, 0.57, 0.4, 0.16),
    _Spot('mum', 0.66, 0.36, 0.18, 0.17),
  ],
  [
    _Spot('palto', 0.03, 0.24, 0.22, 0.37),
    _Spot('kapi', 0.34, 0.18, 0.32, 0.64),
    _Spot('resim', 0.72, 0.24, 0.22, 0.24),
  ],
  [
    _Spot('panel', 0.69, 0.17, 0.25, 0.22),
    _Spot('bolme', 0.7, 0.4, 0.23, 0.21),
    _Spot('fener', 0.2, 0.12, 0.44, 0.72),
  ],
];

class RoomScreen extends StatefulWidget {
  const RoomScreen({super.key, required this.game});
  final GameState game;

  @override
  State<RoomScreen> createState() => _RoomScreenState();
}

class _RoomScreenState extends State<RoomScreen> with SingleTickerProviderStateMixin {
  final time = ValueNotifier<double>(0);
  late final Ticker _ticker;
  int wall = 0;

  GameState get g => widget.game;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker((d) => time.value = d.inMicroseconds / 1e6)..start();
  }

  @override
  void dispose() {
    _ticker.dispose();
    time.dispose();
    super.dispose();
  }

  Future<bool> _open(Widget dialog) async =>
      await showDialog<bool>(context: context, builder: (_) => dialog) ?? false;

  void _turn(int d) => setState(() => wall = (wall + d) % 4);

  Future<void> _tap(String id) async {
    switch (id) {
      case 'pencere':
        g.say(g.has(F.lit)
            ? 'Gemi ışığı gördü ve açığa dönüyor. Başardın!'
            : 'Bir geminin ışığı yanıp sönüyor… Kayalıklara doğru geliyor!');
      case 'sandik':
        if (g.has(F.chestLooted)) {
          g.say('Sandık artık boş.');
        } else if (g.has(F.chestOpen)) {
          g.give(F.chestLooted, [Item.yagdanlik, Item.yildizNotu],
              'Bir kutu gaz yağı ve yıldızlar çizilmiş bir not buldun.');
        } else if (!g.useSelected(Item.anahtar, F.chestOpen, 'Anahtar döndü, sandık açıldı!')) {
          g.say('Sandık kilitli. Küçük, pirinç bir kilidi var.');
        }
      case 'harita':
        g.say('Dedemin deniz haritası. Kayalıklar kırmızıyla işaretlenmiş.');
      case 'gunluk':
        await _open(const JournalDialog());
      case 'cekmece':
        if (g.has(F.crankTaken)) {
          g.say('Çekmece boş.');
        } else if (g.has(F.drawerOpen)) {
          g.give(F.crankTaken, [Item.kol], 'Fenerin döndürme kolunu aldın.');
        } else if (await _open(const CodeLockDialog())) {
          g.setFlag(F.drawerOpen, 'Tık! Çekmece açıldı.');
        }
      case 'mum':
        g.say('Mumun ışığı bu odayı ısıtmaya yetiyor, ama denizi değil.');
      case 'palto':
        if (g.has(F.coat)) {
          g.say('Dedemin paltosu. Hâlâ tuz kokuyor.');
        } else {
          g.give(F.coat, [Item.anahtar], 'Paltonun cebinde küçük bir pirinç anahtar var.');
        }
      case 'kapi':
        if (g.has(F.lit)) {
          g.setFlag(F.end);
        } else {
          g.say('Rüzgâr kapıyı sıkıştırmış. Önce feneri yakmalıyım!');
        }
      case 'resim':
        g.say('Fenerin eski bir çizimi. Altında: “Işık yanarsa kimse kaybolmaz.”');
      case 'panel':
        if (g.has(F.starsSolved)) {
          g.say('Kuzey Kayığı parlıyor.');
        } else if (await _open(const StarPanelDialog())) {
          g.setFlag(F.starsSolved, 'Yıldızlar yandı, rafın altındaki bölme açıldı!');
        }
      case 'bolme':
        if (!g.has(F.starsSolved)) {
          g.say('Kilitli küçük bir bölme. Anahtar deliği yok.');
        } else if (g.has(F.lensTaken)) {
          g.say('Bölme boş.');
        } else {
          g.give(F.lensTaken, [Item.mercek], 'Yedek cam merceği aldın!');
        }
      case 'fener':
        _lamp();
    }
  }

  void _lamp() {
    if (g.has(F.lit)) {
      g.say('Fener bütün gücüyle dönüyor.');
      return;
    }
    if (g.useSelected(Item.yagdanlik, F.oil, 'Hazneyi gaz yağıyla doldurdun.') ||
        g.useSelected(Item.mercek, F.lens, 'Mercek yerine oturdu.') ||
        g.useSelected(Item.kol, F.crank, 'Kolu yuvasına taktın.')) {
      return;
    }
    if (g.lampReady) {
      g.setFlag(F.lit, 'Kolu çevirdin… FENER YANDI! Işık denize uzanıyor.');
      return;
    }
    final missing = [
      if (!g.has(F.oil)) 'yağ',
      if (!g.has(F.lens)) 'mercek',
      if (!g.has(F.crank)) 'kol',
    ];
    g.say('Fenerin kalbi soğuk. Eksik: ${missing.join(', ')}.');
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: g,
      builder: (context, _) => Scaffold(
        backgroundColor: Pal.night,
        body: Stack(
          children: [
            SafeArea(
              child: Column(
                children: [
                  _header(),
                  Expanded(child: _scene()),
                  _inventory(),
                ],
              ),
            ),
            if (!g.has(F.intro)) _intro(),
            if (g.has(F.end)) _ending(),
          ],
        ),
      ),
    );
  }

  Widget _header() => Padding(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
        child: Row(
          children: [
            const Text('Son Işık',
                style: TextStyle(color: Pal.amber, fontSize: 22, fontWeight: FontWeight.bold)),
            const Spacer(),
            Text(_wallNames[wall], style: const TextStyle(color: Pal.cream, fontSize: 16)),
          ],
        ),
      );

  Widget _scene() => Center(
        child: AspectRatio(
          aspectRatio: 3 / 4,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: LayoutBuilder(builder: (context, box) {
              final w = box.maxWidth, h = box.maxHeight;
              return Stack(
                children: [
                  Positioned.fill(
                    child: CustomPaint(painter: RoomPainter(wall: wall, game: g, time: time)),
                  ),
                  for (final s in _spots[wall])
                    Positioned(
                      left: s.x * w,
                      top: s.y * h,
                      width: s.w * w,
                      height: s.h * h,
                      child: GestureDetector(
                        key: Key('spot_${s.id}'),
                        behavior: HitTestBehavior.opaque,
                        onTap: () => _tap(s.id),
                      ),
                    ),
                  _arrow(Alignment.centerLeft, Icons.chevron_left, -1),
                  _arrow(Alignment.centerRight, Icons.chevron_right, 1),
                  _toast(),
                ],
              );
            }),
          ),
        ),
      );

  Widget _arrow(Alignment a, IconData icon, int d) => Align(
        alignment: a,
        child: IconButton(
          key: Key(d < 0 ? 'sol' : 'sag'),
          onPressed: () => _turn(d),
          icon: Icon(icon, size: 40, color: Pal.cream.withValues(alpha: 0.7)),
        ),
      );

  Widget _toast() {
    final msg = g.message;
    if (msg == null) return const SizedBox.shrink();
    return Positioned(
      left: 12,
      right: 12,
      bottom: 12,
      child: TweenAnimationBuilder<double>(
        key: ValueKey(g.messageId),
        tween: Tween(begin: 0, end: 1),
        duration: const Duration(milliseconds: 300),
        builder: (context, v, child) => Opacity(
          opacity: v,
          child: Transform.translate(offset: Offset(0, 10 * (1 - v)), child: child),
        ),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: Pal.night.withValues(alpha: 0.85),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Pal.amber.withValues(alpha: 0.5)),
          ),
          child: Text(msg, style: const TextStyle(color: Pal.cream, fontSize: 15)),
        ),
      ),
    );
  }

  Widget _inventory() => Container(
        height: 84,
        margin: const EdgeInsets.fromLTRB(12, 8, 12, 12),
        padding: const EdgeInsets.symmetric(horizontal: 8),
        decoration: BoxDecoration(
          color: Pal.woodDark,
          borderRadius: BorderRadius.circular(14),
        ),
        child: g.inventory.isEmpty
            ? Center(
                child: Text('Çantan boş',
                    style: TextStyle(color: Pal.cream.withValues(alpha: 0.5))))
            : ListView(
                scrollDirection: Axis.horizontal,
                children: [
                  for (final item in g.inventory)
                    GestureDetector(
                      key: Key('item_${item.name}'),
                      onTap: () => item == Item.yildizNotu
                          ? _open(const StarNoteDialog())
                          : g.select(item),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 150),
                        width: 70,
                        margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
                        decoration: BoxDecoration(
                          color: g.selected == item
                              ? Pal.amber.withValues(alpha: 0.35)
                              : Colors.black.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: g.selected == item ? Pal.amber : Colors.transparent,
                            width: 2,
                          ),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(item.icon, style: const TextStyle(fontSize: 26)),
                            Text(item.label,
                                textAlign: TextAlign.center,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(color: Pal.cream, fontSize: 10)),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
      );

  Widget _overlay({required String title, required String body, required String button, required VoidCallback onTap}) =>
      Positioned.fill(
        child: Container(
          color: Pal.night.withValues(alpha: 0.92),
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(title,
                  style: const TextStyle(color: Pal.amber, fontSize: 30, fontWeight: FontWeight.bold)),
              const SizedBox(height: 20),
              Text(body,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Pal.cream, fontSize: 17, height: 1.5)),
              const SizedBox(height: 32),
              FilledButton(
                key: Key(button),
                style: FilledButton.styleFrom(backgroundColor: Pal.amber, foregroundColor: Pal.night),
                onPressed: onTap,
                child: Text(button),
              ),
            ],
          ),
        ),
      );

  Widget _intro() => _overlay(
        title: 'Son Işık',
        body: 'Dedem kasabaya ineli saatler oldu. Fırtına çıktı, fenerin ışığı söndü '
            've rüzgâr kapıyı sıkıştırdı.\n\nPencereden bir geminin ışığını görüyorum. '
            'Kayalıklara doğru geliyor.\n\nFeneri yeniden yakmalıyım.',
        button: 'Başla',
        onTap: () => g.setFlag(F.intro),
      );

  Widget _ending() => _overlay(
        title: 'Sabah',
        body: 'Gemi ışığı gördü ve kayalıklardan uzaklaştı. Fırtına dindi.\n\n'
            'Kapıyı açtığında dedemi merdivenlerde, gülümserken buldum.\n'
            '“Biliyordum,” dedi. “Işık yanarsa kimse kaybolmaz.”',
        button: 'Baştan oyna',
        onTap: () {
          g.reset();
          setState(() => wall = 0);
        },
      );
}
