// P06 – Emir provider'ları
import 'dart:async';

import 'package:borsalig_mobile/core/errors/api_exception.dart';
import 'package:borsalig_mobile/models/order.dart';
import 'package:borsalig_mobile/models/order_request.dart';
import 'package:borsalig_mobile/models/page_result.dart';
import 'package:borsalig_mobile/providers/core_providers.dart';
import 'package:borsalig_mobile/providers/paged_notifier.dart';
import 'package:borsalig_mobile/providers/portfolio_providers.dart';
import 'package:borsalig_mobile/repositories/impl/order_repository_impl.dart';
import 'package:borsalig_mobile/repositories/order_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final orderRepositoryProvider = Provider<IOrderRepository>(
  (ref) => OrderRepositoryImpl(ref.watch(apiClientProvider)),
);

/// Hangi portföyün, hangi durumdaki emirleri. Durum null ise hepsi.
///
/// Kayıt (record) tipi: adlandırılmış alanları olan küçük, sınıfsız değer.
/// Alanları eşit olan iki kayıt eşittir, bu yüzden `family` parametresi olur.
typedef OrderFilter = ({int portfolioId, OrderStatus? status});

final ordersProvider = AsyncNotifierProvider.autoDispose
    .family<OrdersNotifier, PagedState<Order>, OrderFilter>(OrdersNotifier.new);

class OrdersNotifier extends PagedNotifier<Order> {
  OrdersNotifier(this.filter);

  final OrderFilter filter;

  @override
  Future<PageResult<Order>> fetchPage(int page, int size) => ref
      .read(orderRepositoryProvider)
      .getOrders(
        portfolioId: filter.portfolioId,
        status: filter.status,
        page: page,
        size: size,
      );

  @override
  Object idOf(Order item) => item.id;

  /// Bekleyen emri iptal eder (FR-TRD-22). Hata ekrana fırlatılır.
  Future<void> cancel(int orderId) async {
    try {
      final cancelled = await ref
          .read(orderRepositoryProvider)
          .cancelOrder(orderId);
      if (!ref.mounted) return;
      _replace(cancelled);
      _refreshPortfolio();
      // İptal edilen emir artık "Bekleyen" süzgecine ait değildir.
      if (filter.status == OrderStatus.pending) unawaited(reload());
    } on ApiException {
      // Emir bu arada gerçekleşmiş olabilir: liste ve portföy yenilenir.
      if (ref.mounted) {
        _refreshPortfolio();
        unawaited(reload());
      }
      rethrow;
    }
  }

  void _refreshPortfolio() => ref
    ..invalidate(portfoliosProvider)
    ..invalidate(portfolioProvider);

  /// Satır yerinde değişir, kaydırma yeri bozulmaz.
  void _replace(Order order) {
    final now = state.value;
    if (now == null) return;
    state = AsyncData(
      PagedState(
        items: [
          for (final item in now.items) item.id == order.id ? order : item,
        ],
        pages: now.pages,
        hasMore: now.hasMore,
        isLoadingMore: now.isLoadingMore,
        moreError: now.moreError,
      ),
    );
  }
}

/// Emir gönderme. Form kapansa da istek ve sonrasındaki yenileme tamamlansın
/// diye ekranın değil uygulamanın ömründedir.
final orderActionsProvider = Provider<OrderActions>(OrderActions.new);

class OrderActions {
  OrderActions(this._ref);

  final Ref _ref;

  /// Emri bir kez gönderir, cevap gelmezse yinelemez (M27). Sonuç ne olursa
  /// olsun portföy ve emirler yeniden okunur: reddedilen emir de kaydedilir,
  /// cevabı gelmeyen emir de gerçekleşmiş olabilir.
  Future<Order> create(OrderRequest request) async {
    try {
      return await _ref.read(orderRepositoryProvider).createOrder(request);
    } finally {
      _ref
        ..invalidate(portfoliosProvider)
        ..invalidate(portfolioProvider)
        ..invalidate(ordersProvider)
        ..invalidate(tradesProvider);
    }
  }
}
