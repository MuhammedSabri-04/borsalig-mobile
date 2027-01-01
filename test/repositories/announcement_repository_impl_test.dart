// P10 – Duyuru repository testleri, P13 – yazma istekleri
import 'package:borsalig_mobile/models/announcement_request.dart';
import 'package:borsalig_mobile/repositories/impl/announcement_repository_impl.dart';
import 'package:borsalig_mobile/services/api_client.dart';
import 'package:borsalig_mobile/services/token_storage.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fake_http_adapter.dart';

const _announcement = {
  'id': 6,
  'title': 'Euro/TL eklendi',
  'body': 'EURTRY artık FX piyasasında işlem görüyor.',
  'authorName': 'Barış Güneş',
  'publishedAt': '2026-12-22T16:05:00',
  'updatedAt': null,
};

void main() {
  late FakeHttpAdapter http;
  late AnnouncementRepositoryImpl repository;

  void answerWith(Object? data) {
    http = FakeHttpAdapter((_) => okAnswer(data));
    repository = AnnouncementRepositoryImpl(
      ApiClient(
        baseUrl: 'https://example.com/api/v1',
        tokenStorage: TokenStorage(),
        httpAdapter: http,
      ),
    );
  }

  void expectSent(String method, String path, [Object? body]) {
    final request = http.requests.single;
    expect((request.method, request.path), (method, path));
    expect(request.data, body);
  }

  test('FR-ANN-01 duyurular sayfasıyla istenir', () async {
    answerWith({
      'content': [_announcement],
      'page': 0,
      'size': 3,
      'totalElements': 4,
      'totalPages': 2,
    });
    final result = await repository.getAnnouncements(page: 0, size: 3);
    expect(result.content.single.id, 6);
    expect(result.hasMore, isTrue);
    expectSent('GET', '/announcements');
    expect(http.requests.single.queryParameters, {'page': 0, 'size': 3});
  });

  test('FR-ANN-02 yayınlanan duyurunun başlığı ve metni gider', () async {
    answerWith(_announcement);
    final created = await repository.createAnnouncement(
      const AnnouncementRequest(title: 'Bakım', body: 'Bir\nİki'),
    );
    expect(created.id, 6);
    expectSent('POST', '/announcements', {
      'title': 'Bakım',
      'body': 'Bir\nİki',
    });
  });

  test('FR-ANN-03 düzenleme numarasıyla gider, son hâli döner', () async {
    answerWith({..._announcement, 'updatedAt': '2026-12-23T10:00:00'});
    final updated = await repository.updateAnnouncement(
      6,
      const AnnouncementRequest(title: 'Bakım', body: 'Yarın'),
    );
    expect(updated.isEdited, isTrue);
    expectSent('PUT', '/announcements/6', {'title': 'Bakım', 'body': 'Yarın'});
  });

  test('FR-ANN-04 silme gövdesizdir, cevabı boştur', () async {
    answerWith(null);
    await repository.deleteAnnouncement(6);
    expectSent('DELETE', '/announcements/6');
  });
}
