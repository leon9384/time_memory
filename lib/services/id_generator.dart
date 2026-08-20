// 生成纪念日 ID —— ann-<timestamp>-<random>

import 'dart:math';

String generateAnniversaryId() {
  final ts = DateTime.now().millisecondsSinceEpoch;
  final rand = Random().nextInt(0xffffff).toRadixString(16).padLeft(6, '0');
  return 'ann-$ts-$rand';
}
