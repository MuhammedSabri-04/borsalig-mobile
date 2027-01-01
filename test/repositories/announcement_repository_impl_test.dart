// P10 – Duyuru repository testleri
import 'package:borsalig_mobile/repositories/impl/announcement_repository_impl.dart';
import 'package:borsalig_mobile/services/api_client.dart';
import 'package:borsalig_mobile/services/token_storage.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fake_http_adapter.dart';

void main() {
  test('FR-ANN-01 duyurular sayfasıyla istenir', () async {
    final http = FakeHttpAdapter(
      (_) => okAnswer({
        'content': [
          {
            'id': 6,
            'title': 'Euro/TL eklendi',
            'body': 'EURTRY artık FX piyasasında işlem görüyor.',
            'authorName': 'Barış Güneş',
            'publishedAt': '2026-12-22T16:05:00',
            'updatedAt': null,
          },
        ],
        'page': 0,
        'size': 3,
        'totalElements': 4,
        'totalPages': 2,
      }),
    );
    final repository = AnnouncementRepositoryImpl(
      ApiClient(
        baseUrl: 'https://example.com/api/v1',
        tokenStorage: TokenStorage(),
        httpAdapter: http,
      ),
    );
    final result = await repository.getAnnouncements(page: 0, size: 3);
    expect(result.content.single.id, 6);
    expect(result.hasMore, isTrue);
    final request = http.requests.single;
    expect((request.method, request.path), ('GET', '/announcements'));
    expect(request.queryParameters, {'page': 0, 'size': 3});
  });
}
