// P10 – Duyuru modeli testleri
import 'package:borsalig_mobile/models/announcement.dart';
import 'package:flutter_test/flutter_test.dart';

/// 09 bölüm 5.12'deki örnek.
const _json = <String, dynamic>{
  'id': 6,
  'title': 'Euro/TL eklendi',
  'body': 'EURTRY artık FX piyasasında işlem görüyor.',
  'authorName': 'Barış Güneş',
  'publishedAt': '2026-12-22T16:05:00',
  'updatedAt': null,
};

void main() {
  test('FR-ANN-01 duyuru çözülür, zaman dönüştürülmez', () {
    final item = Announcement.fromJson(_json);
    expect((item.id, item.title), (6, 'Euro/TL eklendi'));
    expect(item.body, _json['body']);
    expect(item.authorName, 'Barış Güneş');
    expect(item.publishedAt, DateTime(2026, 12, 22, 16, 5));
  });

  test('FR-ANN-01 düzenlenmemiş duyurunun düzenleme zamanı yoktur', () {
    final item = Announcement.fromJson(_json);
    expect((item.updatedAt, item.isEdited), (null, false));

    final edited = Announcement.fromJson({
      ..._json,
      'updatedAt': '2026-12-23T09:00:00',
    });
    expect(edited.updatedAt, DateTime(2026, 12, 23, 9));
    expect(edited.isEdited, isTrue);
  });

  test('NFR-API-03 bilinmeyen alan sorun olmaz', () {
    expect(Announcement.fromJson({..._json, 'yeni': 1}).id, 6);
  });
}
