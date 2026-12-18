import 'package:flutter/material.dart';

import 'game_state.dart';
import 'painters.dart';

/// Kağıt görünümlü ortak pencere.
class PaperDialog extends StatelessWidget {
  const PaperDialog({super.key, required this.title, required this.child});
  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Pal.cream,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(title,
                style: const TextStyle(
                    fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF4A3426))),
            const SizedBox(height: 12),
            child,
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Kapat', style: TextStyle(color: Pal.rust)),
            ),
          ],
        ),
      ),
    );
  }
}

/// Fenercinin günlüğü: hikâye ve ipuçları.
class JournalDialog extends StatefulWidget {
  const JournalDialog({super.key});

  @override
  State<JournalDialog> createState() => _JournalDialogState();
}

class _JournalDialogState extends State<JournalDialog> {
  static const pages = [
    '12 Kasım\n\nKırk yıldır bu ışığı yakıyorum. Torunum Deniz yanımda. '
        'Ona her şeyi öğrettim; bir gün feneri o yakacak.',
    '30 Kasım\n\nFırtınada gemiler bizimle konuşur: ışıklarını kaç kez yakarlarsa '
        'o sayıyı söylerler. Masamın çekmecesini de onların şarkısıyla kilitledim.',
    '2 Aralık\n\nYedek merceği rafa sakladım. Yolunu yıldızlar bilir: '
        'sandıktaki notu sakla Deniz, Kuzey Kayığı seni ona götürür.',
    '3 Aralık\n\nKasabaya ilaç almaya iniyorum. Fırtına çıkarsa korkma. '
        'Yağ, mercek ve kol… Işık yanarsa kimse kaybolmaz.',
  ];
  int page = 0;

  @override
  Widget build(BuildContext context) {
    return PaperDialog(
      title: 'Fenercinin Günlüğü',
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            height: 170,
            child: Text(pages[page],
                style: const TextStyle(fontSize: 16, height: 1.4, color: Color(0xFF3B2A1E))),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                onPressed: page > 0 ? () => setState(() => page--) : null,
                icon: const Icon(Icons.chevron_left),
              ),
              Text('${page + 1} / ${pages.length}'),
              IconButton(
                onPressed: page < pages.length - 1 ? () => setState(() => page++) : null,
                icon: const Icon(Icons.chevron_right),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Yıldız notunu gösterir.
class StarNoteDialog extends StatelessWidget {
  const StarNoteDialog({super.key});

  @override
  Widget build(BuildContext context) {
    return PaperDialog(
      title: 'Kuzey Kayığı',
      child: Column(
        children: [
          SizedBox(width: 180, height: 180, child: CustomPaint(painter: StarNotePainter())),
          const Text('“Rafın yıldızları bunu bilir.”',
              style: TextStyle(fontStyle: FontStyle.italic, color: Color(0xFF4A3426))),
        ],
      ),
    );
  }
}

/// Çekmecedeki üç kadranlı kilit. Doğru şifrede `true` ile kapanır.
class CodeLockDialog extends StatefulWidget {
  const CodeLockDialog({super.key});

  @override
  State<CodeLockDialog> createState() => _CodeLockDialogState();
}

class _CodeLockDialogState extends State<CodeLockDialog> {
  final digits = [0, 0, 0];
  bool solved = false;

  void _turn(int i, int d) {
    if (solved) return;
    setState(() => digits[i] = (digits[i] + d) % 10);
    if (List.generate(3, (k) => digits[k] == drawerCode[k]).every((ok) => ok)) {
      setState(() => solved = true);
      Future.delayed(const Duration(milliseconds: 600), () {
        if (mounted) Navigator.pop(context, true);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return PaperDialog(
      title: 'Çekmece Kilidi',
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: List.generate(3, (i) {
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: Column(
              children: [
                IconButton(
                  key: Key('up$i'),
                  onPressed: () => _turn(i, 1),
                  icon: const Icon(Icons.keyboard_arrow_up),
                ),
                AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: 54,
                  height: 64,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: solved ? Pal.amber : Pal.brass,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: Pal.woodDark, width: 3),
                  ),
                  child: Text('${digits[i]}',
                      style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold)),
                ),
                IconButton(
                  onPressed: () => _turn(i, -1),
                  icon: const Icon(Icons.keyboard_arrow_down),
                ),
              ],
            ),
          );
        }),
      ),
    );
  }
}

/// Raftaki 3x3 yıldız paneli. Doğru desende `true` ile kapanır.
class StarPanelDialog extends StatefulWidget {
  const StarPanelDialog({super.key});

  @override
  State<StarPanelDialog> createState() => _StarPanelDialogState();
}

class _StarPanelDialogState extends State<StarPanelDialog> {
  final on = <int>{};
  bool solved = false;

  void _toggle(int i) {
    if (solved) return;
    setState(() => on.contains(i) ? on.remove(i) : on.add(i));
    if (on.length == starPattern.length && on.containsAll(starPattern)) {
      setState(() => solved = true);
      Future.delayed(const Duration(milliseconds: 700), () {
        if (mounted) Navigator.pop(context, true);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return PaperDialog(
      title: 'Yıldız Paneli',
      child: Container(
        width: 210,
        height: 210,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: const Color(0xFF0D1A2A),
          borderRadius: BorderRadius.circular(12),
        ),
        child: GridView.count(
          crossAxisCount: 3,
          physics: const NeverScrollableScrollPhysics(),
          children: List.generate(9, (i) {
            final lit = on.contains(i);
            return GestureDetector(
              key: Key('star$i'),
              onTap: () => _toggle(i),
              child: Icon(
                Icons.star_rounded,
                size: 44,
                color: lit
                    ? (solved ? Colors.white : Pal.amber)
                    : Colors.white.withValues(alpha: 0.15),
              ),
            );
          }),
        ),
      ),
    );
  }
}
