// P07 – Koduyla katıl ekranı testleri
import 'dart:async';

import 'package:borsalig_mobile/core/errors/api_exception.dart';
import 'package:borsalig_mobile/core/router/app_router.dart';
import 'package:borsalig_mobile/core/router/routes.dart';
import 'package:borsalig_mobile/providers/portfolio_providers.dart';
import 'package:borsalig_mobile/screens/leagues/join_league_screen.dart';
import 'package:borsalig_mobile/screens/leagues/league_detail_screen.dart';
import 'package:borsalig_mobile/screens/leagues/leagues_screen.dart';
import 'package:borsalig_mobile/widgets/app_text_field.dart';
import 'package:borsalig_mobile/widgets/info_box.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fake_auth_repository.dart';
import '../../support/fake_backend.dart';
import '../../support/pump_session.dart';
import '../../support/test_league_data.dart';

void main() {
  late FakeBackend backend;

  setUp(() {
    backend = FakeBackend();
    backend.leagues.leagues = [league(campusId, role: null)];
  });

  Future<ProviderContainer> open(WidgetTester tester) async {
    final container = await pumpSession(
      tester,
      FakeAuthRepository(),
      savedToken: 'token-1',
      overrides: backend.overrides,
    );
    final router = container.read(routerProvider)..go(Routes.leagues);
    await tester.pumpAndSettle();
    unawaited(router.push(Routes.joinLeague));
    await tester.pumpAndSettle();
    return container;
  }

  Future<void> join(WidgetTester tester, String code) async {
    await tester.enterText(find.byType(TextField), code);
    await tester.tap(find.text('Lige katıl'));
    await tester.pumpAndSettle();
  }

  String? fieldError(WidgetTester tester) =>
      tester.widget<AppTextField>(find.byType(AppTextField)).errorText;

  testWidgets('FR-LGE-03 kod boşlukları atılarak, harfleri değişmeden gider; '
      'ligin detayı açılır', (tester) async {
    final container = await open(tester);
    container.listen(portfoliosProvider, (_, _) {});
    await tester.pumpAndSettle();
    final before = backend.portfolios.listRequests;

    await join(tester, '  kmp7x4qa ');
    expect(backend.leagues.joined, ['kmp7x4qa']);
    expect(find.text('Lige katıldın'), findsOneWidget);
    final screen = tester.widget<LeagueDetailScreen>(
      find.byType(LeagueDetailScreen),
    );
    expect(screen.id, campusId);
    expect(backend.portfolios.listRequests, before + 1);

    // Geri tuşu forma değil Ligler'e döner.
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(LeaguesScreen), findsOneWidget);
    expect(find.byType(JoinLeagueScreen), findsNothing);
  });

  testWidgets('FR-LGE-03 boş kod istek göndermez, uzunluğa bakılmaz', (
    tester,
  ) async {
    await open(tester);
    await join(tester, '   ');
    expect(find.text('Davet kodu boş olamaz'), findsOneWidget);
    expect(backend.leagues.joined, isEmpty);
    await join(tester, 'KMP7X4QA9ZZ');
    expect(backend.leagues.joined, ['KMP7X4QA9ZZ']);
  });

  testWidgets('FR-LGE-03 iki kez basınca tek istek gider', (tester) async {
    await open(tester);
    final gate = backend.leagues.gate = Completer<void>();
    await tester.enterText(find.byType(TextField), 'KMP7X4QA');
    // İkinci dokunuş aynı karede: buton daha kapanmamıştır.
    await tester.tap(find.text('Lige katıl'));
    await tester.tap(find.text('Lige katıl'));
    await tester.pump();
    expect(find.text('Lige katılınıyor'), findsOneWidget);
    await tester.tap(find.text('Lige katılınıyor'), warnIfMissed: false);
    await tester.pump();
    gate.complete();
    await tester.pumpAndSettle();
    expect(backend.leagues.joined, hasLength(1));
  });

  /// Backend'in hatası kod alanının altında görünür, kod silinmez.
  Future<void> expectFieldError(
    WidgetTester tester,
    int status,
    String message,
  ) async {
    await open(tester);
    backend.leagues.writeError = ApiException(status: status, message: message);
    await join(tester, 'KMP7X4QA');
    expect(fieldError(tester), message);
    expect(find.text(message), findsOneWidget);
    expect(find.byType(InfoBox), findsNothing);
    expect(find.text('KMP7X4QA'), findsOneWidget);
  }

  testWidgets('FR-LGE-04 bulunamayan kod, sonraki deneme hatayı kaldırır', (
    tester,
  ) async {
    await expectFieldError(tester, 404, 'Bu davet koduyla bir lig bulunamadı');
    backend.leagues.writeError = null;
    await join(tester, 'KMP7X4QB');
    expect(find.byType(LeagueDetailScreen), findsOneWidget);
  });

  testWidgets('FR-LGE-05 başlamış lig', (tester) async {
    await expectFieldError(tester, 422, 'Lig başladı, artık katılınamaz');
  });

  testWidgets('FR-LGE-06 zaten üye olunan lig', (tester) async {
    await expectFieldError(tester, 409, 'Bu lige zaten üyesiniz');
  });

  testWidgets('FR-LGE-03 cevap gelmezse yinelenmez, belirsizlik yazılır', (
    tester,
  ) async {
    await open(tester);
    backend.leagues.writeError = const ApiException(
      message: 'Sunucuya ulaşılamadı',
    );
    await join(tester, 'KMP7X4QA');
    expect(
      find.text(
        "Sunucudan cevap gelmedi. İşlem yapılmış olabilir, Liglerim'e bak.",
      ),
      findsOneWidget,
    );
    await tester.pump(const Duration(minutes: 1));
    expect(backend.leagues.joined, hasLength(1));
    expect(find.text('KMP7X4QA'), findsOneWidget);
  });

  testWidgets('FR-LGE-03 oturum katmanının gösterdiği hata tekrar '
      'yazılmaz', (tester) async {
    await open(tester);
    backend.leagues.writeError = const ApiException(
      status: 403,
      message: 'Bu işlem için yetkiniz yok',
      handledBySession: true,
    );
    await join(tester, 'KMP7X4QA');
    expect(find.text('Bu işlem için yetkiniz yok'), findsNothing);
    expect(find.text('Lige katıl'), findsOneWidget);
  });
}
