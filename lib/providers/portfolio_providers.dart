// P06 – Portföy provider'ları
import 'package:borsalig_mobile/core/errors/api_exception.dart';
import 'package:borsalig_mobile/models/page_result.dart';
import 'package:borsalig_mobile/models/portfolio.dart';
import 'package:borsalig_mobile/models/portfolio_summary.dart';
import 'package:borsalig_mobile/models/trade.dart';
import 'package:borsalig_mobile/providers/app_providers.dart';
import 'package:borsalig_mobile/providers/auth_providers.dart';
import 'package:borsalig_mobile/providers/core_providers.dart';
import 'package:borsalig_mobile/providers/paged_notifier.dart';
import 'package:borsalig_mobile/providers/periodic_refresh.dart';
import 'package:borsalig_mobile/providers/settings_providers.dart';
import 'package:borsalig_mobile/repositories/impl/portfolio_repository_impl.dart';
import 'package:borsalig_mobile/repositories/portfolio_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final portfolioRepositoryProvider = Provider<IPortfolioRepository>(
  (ref) => PortfolioRepositoryImpl(ref.watch(apiClientProvider)),
);

/// Kullanıcının bütün portföyleri: kişisel olan ve lig portföyleri.
final portfoliosProvider =
    AsyncNotifierProvider.autoDispose<
      PortfoliosNotifier,
      List<PortfolioSummary>
    >(PortfoliosNotifier.new);

class PortfoliosNotifier extends AsyncNotifier<List<PortfolioSummary>>
    with PeriodicRefresh<List<PortfolioSummary>> {
  /// Lig durumu seyrek değişir.
  static const interval = Duration(seconds: 60);

  @override
  Future<List<PortfolioSummary>> build() {
    refreshEvery(interval);
    return fetch();
  }

  @override
  Future<List<PortfolioSummary>> fetch() =>
      ref.read(portfolioRepositoryProvider).getPortfolios();
}

/// Kullanıcının seçtiği portföy, henüz seçmediyse null. `autoDispose` değildir:
/// seçim ekranlar arasında yaşar, cihaza yazılmaz.
final selectedPortfolioIdProvider =
    NotifierProvider<SelectedPortfolioIdNotifier, int?>(
      SelectedPortfolioIdNotifier.new,
    );

class SelectedPortfolioIdNotifier extends Notifier<int?> {
  @override
  int? build() {
    // `select` sadece kullanıcı değişince yeniden kurar. Yetkiler yenilenince
    // seçim kalır (FR-MOB-07).
    ref.watch(currentUserProvider.select((user) => user?.id));
    return null;
  }

  void select(int id) => state = id;
}

/// Seçilen portföyün listedeki hâli. Seçilmediyse veya artık listede yoksa
/// kişisel portföy. Liste okunana kadar null.
///
/// Ekranlar seçili id'yi değil bunu okur: kaybolan portföy için istek atılmaz.
final selectedPortfolioProvider = Provider.autoDispose<PortfolioSummary?>((
  ref,
) {
  final portfolios = ref.watch(portfoliosProvider).value ?? const [];
  final selectedId = ref.watch(selectedPortfolioIdProvider);
  return portfolios.where((item) => item.id == selectedId).firstOrNull ??
      portfolios.where((item) => item.isPersonal).firstOrNull;
});

final portfolioProvider = AsyncNotifierProvider.autoDispose
    .family<PortfolioNotifier, Portfolio, int>(PortfolioNotifier.new);

class PortfolioNotifier extends AsyncNotifier<Portfolio>
    with PeriodicRefresh<Portfolio> {
  PortfolioNotifier(this.id);

  final int id;

  @override
  Future<Portfolio> build() {
    refreshEvery(Duration(seconds: ref.watch(refreshSecondsProvider)));
    return fetch();
  }

  @override
  Future<Portfolio> fetch() async {
    try {
      return await ref.read(portfolioRepositoryProvider).getPortfolio(id);
    } on ApiException catch (e) {
      // Lig silindi veya kullanıcı çıkarıldı. Yenilenen listede bu portföy
      // yoktur, ekranlar kişisel portföye döner (FR-LGE-09, 21).
      if (e.status == 404 && ref.mounted) {
        ref.read(messageProvider.notifier).show(e.message);
        ref.invalidate(portfoliosProvider);
      }
      rethrow;
    }
  }
}

final tradesProvider = AsyncNotifierProvider.autoDispose
    .family<TradesNotifier, PagedState<Trade>, int>(TradesNotifier.new);

class TradesNotifier extends PagedNotifier<Trade> {
  TradesNotifier(this.portfolioId);

  final int portfolioId;

  @override
  Future<PageResult<Trade>> fetchPage(int page, int size) => ref
      .read(portfolioRepositoryProvider)
      .getTrades(portfolioId, page: page, size: size);

  @override
  Object idOf(Trade item) => item.id;
}
