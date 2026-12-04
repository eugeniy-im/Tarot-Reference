import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('В ресурсах есть все 79 карт, включая Бланку', () async {
    final raw = await rootBundle.loadString('assets/data/cards.json');
    final cards = jsonDecode(raw) as List;
    expect(cards.length, 79);
    expect(cards.map((e) => e['id']).toList(), List<int>.generate(79, (i) => i));
    final blank = cards.firstWhere((e) => e['id'] == 22);
    expect(blank['title'].toString(), contains('Бланка'));
    expect(blank['image'].toString(), contains('79_blank-small.png'));
    for (final card in cards) {
      expect((card['upright'] as List).length, 10);
      expect((card['reversed'] as List).length, 10);
    }
  });
}
