// P05 – Sonsuz kaydırmalı liste kalıbı, P09B – satır silme
import 'dart:async';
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

  /// Backend'in sildiği satırlar. Silmeden önce istenmiş bir cevap onları geri
  /// getiremez.
  final _removed = <Object>{};

  Future<PageResult<T>> fetchPage(int page, int size);

  Object idOf(T item);

  @override
  Future<PagedState<T>> build() => _firstPage();

  Future<PagedState<T>> _firstPage() async {
    final removed = _removed.length;
    final result = await fetchPage(0, pageSize);
    return PagedState(
      items: _append(result.content, const []),
      // Cevap beklenirken satır silindiyse bu sayfa eskidir, yeniden istenir.
      pages: _removed.length == removed ? 1 : 0,
      hasMore: result.hasMore,
    );
  }

  /// Aşağı çekince: ilk sayfadan yeniden okur. Hata yüklü satırları silmez.
  Future<void> reload() async {
    try {
      final fresh = await _firstPage();
      if (!ref.mounted) return;
      final now = state.value;
      _generation++;
      state = AsyncData(fresh);
      // Listenin sonundaki satır sıradaki sayfayı bir kez ister. Cevabı atılan
      // veya hata almış istek burada yenilenmezse satır "yükleniyor"da kalırdı.
      if (now != null && (now.isLoadingMore || now.moreError != null)) {
        unawaited(loadMore());
      }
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

  /// Backend'in sildiği satırı çıkarır, kaydırma yeri bozulmaz.
  Future<void> removeItem(T item) async {
    _removed.add(idOf(item));
    final now = state.value;
    if (now == null) return;
    final items = _append(now.items, const []);
    // Yüklü satır kalmadı ama sonrası var. Boş liste görünmesin diye satır,
    // yenileri gelene kadar durur.
    if (items.isEmpty && now.hasMore) return reload();
    // Kalan sayfalar bir satır öne kaydı. Son yüklenen sayfa yeniden istenir,
    // yoksa araya düşen satır hiç gelmezdi.
    _generation++;
    state = AsyncData(
      PagedState(
        items: items,
        pages: now.hasMore ? max(0, now.pages - 1) : now.pages,
        hasMore: now.hasMore,
        moreError: now.moreError,
      ),
    );
  }

  /// Yüklü satırları tek istekle yeniden okur (en fazla ilk 100 satır).
  /// Bu sırada eklenen sayfa ve listenin altındaki durum korunur.
  Future<PagedState<T>> refetchLoaded() async {
    final size = min(max(1, state.requireValue.pages) * pageSize, maxPageSize);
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
    return [
      ...items.where((item) => !_removed.contains(idOf(item))),
      ...more.where((item) => !known.contains(idOf(item))),
    ];
  }
}
