// P05 – Sonsuz kaydırmalı liste kalıbı
import 'dart:math';

import 'package:borsalig_mobile/core/errors/api_exception.dart';
import 'package:borsalig_mobile/models/page_result.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Şimdiye kadar yüklenen satırlar ve listenin altındaki durum.
class PagedState<T> {
  const PagedState({
    required this.items,
    required this.pages,
    required this.hasMore,
    this.isLoadingMore = false,
    this.moreError,
  });

  final List<T> items;

  /// Yüklenen sayfa sayısı, aynı zamanda sıradaki sayfanın numarası.
  final int pages;
  final bool hasMore;
  final bool isLoadingMore;

  /// Sonraki sayfa okunamadı. Liste durur, altında "Tekrar dene" görünür.
  final ApiException? moreError;
}

abstract class PagedNotifier<T> extends AsyncNotifier<PagedState<T>> {
  static const pageSize = 20;

  /// Backend'in izin verdiği en büyük sayfa.
  static const maxPageSize = 100;

  /// Liste baştan yüklendikçe artar. Öncesinde istenmiş sayfa böyle elenir.
  int _generation = 0;

  Future<PageResult<T>> fetchPage(int page, int size);

  Object idOf(T item);

  @override
  Future<PagedState<T>> build() => _firstPage();

  Future<PagedState<T>> _firstPage() async {
    final result = await fetchPage(0, pageSize);
    return PagedState(items: result.content, pages: 1, hasMore: result.hasMore);
  }

  /// Aşağı çekince: ilk sayfadan yeniden okur. Hata yüklü satırları silmez.
  Future<void> reload() async {
    try {
      final fresh = await _firstPage();
      if (!ref.mounted) return;
      _generation++;
      state = AsyncData(fresh);
    } on ApiException catch (e, stack) {
      if (ref.mounted) state = AsyncError(e, stack);
    }
  }

  /// Son satır görününce veya "Tekrar dene"de: sıradaki sayfayı ekler.
  Future<void> loadMore() async {
    final before = state.value;
    if (before == null || !before.hasMore || before.isLoadingMore) return;
    final generation = _generation;
    state = AsyncData(
      PagedState(
        items: before.items,
        pages: before.pages,
        hasMore: true,
        isLoadingMore: true,
      ),
    );
    try {
      final result = await fetchPage(before.pages, pageSize);
      if (!ref.mounted || generation != _generation) return;
      state = AsyncData(
        PagedState(
          items: _append(state.requireValue.items, result.content),
          pages: before.pages + 1,
          hasMore: result.hasMore,
        ),
      );
    } on ApiException catch (e) {
      if (!ref.mounted || generation != _generation) return;
      state = AsyncData(
        PagedState(
          items: state.requireValue.items,
          pages: before.pages,
          hasMore: true,
          moreError: e,
        ),
      );
    }
  }

  /// Yüklü satırları tek istekle yeniden okur (en fazla ilk 100 satır).
  /// Bu sırada eklenen sayfa ve listenin altındaki durum korunur.
  Future<PagedState<T>> refetchLoaded() async {
    final size = min(state.requireValue.pages * pageSize, maxPageSize);
    final result = await fetchPage(0, size);
    final now = state.requireValue;
    final tail = now.items.skip(size).toList();
    return PagedState(
      items: _append(result.content, tail),
      pages: max(now.pages, size ~/ pageSize),
      hasMore: tail.isEmpty ? result.hasMore : now.hasMore,
      isLoadingMore: now.isLoadingMore,
      moreError: now.moreError,
    );
  }

  /// Araya kayıt girince sayfalar kayar, aynı satır iki kez gelebilir.
  List<T> _append(List<T> items, List<T> more) {
    final known = items.map(idOf).toSet();
    return [...items, ...more.where((item) => !known.contains(idOf(item)))];
  }
}
