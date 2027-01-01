---
tags: [borsalig, mobil, pdd, kod, standart]
---

# 07 – Kodlama standartları

## 1. Amaç ve öncelik

Kod prompt'larının ortak girdisi. Bu dosyayı okuyan kişi veya ajan, projenin tarzında Dart yazabilmelidir. Kurallar `AGENTS.md`'dedir; bu dosya ayrıntıyı ve örneği verir. İkisi çelişirse **`AGENTS.md` geçerlidir** ve bu dosya düzeltilir.

`AGENTS.md`'de olmayan kurallar **(öneri)** diye işaretlidir. Bölüm 5 ve 9'daki örnekler 30 Ara'da geçici bir projede `flutter analyze` ve `flutter test` ile denendi.

## 2. Dil ve sürümler

| Ne | Sürüm |
|---|---|
| Flutter | 3.47 (stable) |
| Dart SDK alt sınırı | `^3.13.4` |
| `flutter_riverpod` / `riverpod` | 3.5.0 |
| `go_router` | 18.2.1 |
| `dio` | 5.11.1 |
| `flutter_secure_storage` | 11.2.0 |
| `fl_chart` | 1.3.2 |
| `flutter_lints` | 6.0.0 |
| `shared_preferences` | 2.5.6 |
| `flutter_localizations` | Flutter ile gelir, ayrı sürümü yok (M39) |

Sürümler `pubspec.lock`'tandır, paket güncellenirse bu tablo da güncellenir. Kod üretimi yoktur (M2): `part`, `@riverpod`, `@freezed` yazılmaz. Bir paketin API'si tahmin edilmez, `$env:LOCALAPPDATA\Pub\Cache\hosted\pub.dev\` altındaki kaynağa bakılır.

## 3. Klasör ve adlandırma

Klasör ağacı `AGENTS.md` "Klasör yapısı ve adlandırma"dadır.

| Ne | Kural | Örnek |
|---|---|---|
| Dosya | `snake_case`, içindeki ana sınıfın adı | `order_repository_impl.dart` |
| Ekran | `XxxScreen`, `screens/<modül>/` | `OrdersScreen`, `screens/trading/orders_screen.dart` |
| Ortak widget | 05 bölüm 5'teki ad, `widgets/` | `StatusBadge`, `widgets/status_badge.dart` |
| Model | Sade ad, `Dto` ön eki yok | `Order` (`DtoOrder` değil) |
| İstek gövdesi | `XxxRequest`, `models/` (öneri) | `OrderRequest` |
| Repository arayüzü | `I` ön eki (M1) | `IOrderRepository`, `repositories/order_repository.dart` |
| Repository implementasyonu | `Impl` son eki, `repositories/impl/` | `OrderRepositoryImpl` |
| Servis | Somut sınıf, arayüz yok (M1) | `ApiClient`, `TokenStorage` |
| Provider | `xxxProvider`, dosya `xxx_providers.dart` | `ordersProvider`, `providers/order_providers.dart` |
| Notifier | `XxxNotifier` | `OrdersNotifier` |
| Route | `Routes` sınıfında sabit veya metot (öneri) | `Routes.orders`, `Routes.league(id)` |
| Yetki kodu | `Permissions` sınıfında sabit | `Permissions.orderCreate = 'ORDER_CREATE'` |
| Sabit değer | Dart `enum`, API metni ve Türkçe etiketiyle | `OrderStatus.pending` |
| Biçimlendirme | Tek dosya: `core/utils/formatters.dart` (öneri) | `Formatters.money`, `price`, `signedMoney`, `percent`, `percentChange`, `quantity`, `commissionRate`, `dateTime`, `shortDateTime`, `date` |
| Test dosyası | `lib/` ile aynı yol, sonu `_test.dart` | `test/screens/trading/orders_screen_test.dart` |
| Sahte repository | `FakeXxxRepository`, `test/support/` (öneri) | `FakeOrderRepository` |

- Kod İngilizce, arayüz metni Türkçedir.
- `import` satırları `package:borsalig_mobile/...` biçimindedir, `../` kullanılmaz (öneri). Sıra: `dart:`, paketler, proje.
- Bir dosyada bir ana sınıf bulunur. Sadece o dosyada kullanılan küçük widget `_` ile başlar ve aynı dosyada durur.

## 4. Katman kuralları

Sorumluluklar ve yasaklar [03](03-technical-architecture.md) bölüm 3'tedir. Kısaca kim neyi `import` edebilir:

| Dosya | Edebilir | Edemez |
|---|---|---|
| `screens/`, `widgets/` | `providers/`, `models/`, `widgets/`, `core/` | `repositories/`, `services/`, `dio` |
| `providers/` | `repositories/`, `services/`, `models/`, `core/` | `screens/`, `widgets/`, `flutter/material.dart` |
| `repositories/impl/` | `services/`, `models/`, kendi arayüzü | `providers/`, `flutter_riverpod` |
| `services/` | `core/`, `dio`, saklama paketleri | `repositories/`, `providers/` |
| `models/` | `core/` | Diğer hepsi |

Birden fazla ekranda gereken iş kuralı mobilde yazılmaz: bakiye, komisyon, ortalama maliyet ve sıralama backend'den gelir.

## 5. Kod kalıpları

Örnekler emir modülünden seçildi. Alan adları [09](09-api-specification.md)'dan alınır.

### 5.1 Model

**`lib/models/order.dart`**

```dart
// P06 – Emir modeli
enum OrderStatus {
  pending('PENDING', 'Bekliyor'),
  filled('FILLED', 'Gerçekleşti'),
  rejected('REJECTED', 'Reddedildi'),
  cancelled('CANCELLED', 'İptal edildi');

  const OrderStatus(this.code, this.label);

  final String code;
  final String label;

  static OrderStatus? fromCode(String code) {
    for (final value in values) {
      if (value.code == code) return value;
    }
    return null;
  }
}

class Order {
  const Order({
    required this.id,
    required this.symbol,
    required this.quantity,
    required this.statusCode,
    required this.createdAt,
    this.price,
    this.rejectReason,
  });

  factory Order.fromJson(Map<String, dynamic> json) => Order(
    id: json['id'] as int,
    symbol: json['symbol'] as String,
    quantity: json['quantity'] as int,
    statusCode: json['status'] as String,
    createdAt: DateTime.parse(json['createdAt'] as String),
    price: (json['price'] as num?)?.toDouble(),
    rejectReason: json['rejectReason'] as String?,
  );

  final int id;
  final String symbol;
  final int quantity;
  final String statusCode;
  final DateTime createdAt;
  final double? price;
  final String? rejectReason;

  OrderStatus? get status => OrderStatus.fromCode(statusCode);
  String get statusLabel => status?.label ?? statusCode;
}
```

- **Null alan:** 09'da "olabilir" yazan alan Dart'ta `?` alır, yazmayan almaz. Şüphede kalınca `!` yazılmaz, 09'a bakılır.
- **Para ve fiyat:** `(json['price'] as num).toDouble()`. `as double` tam sayı gelen değerde hata verir. Hesap yapılmaz.
- **Zaman:** `DateTime.parse`. `toLocal()`, `toUtc()` ve `DateTime.now()` ile karşılaştırma yoktur (M27). İstekte UTC olmayan `DateTime`'ın `toIso8601String()` çıktısı gönderilir, sonunda `Z` olmaz.
- **Bilinmeyen sabit değer:** Model ham kodu (`statusCode`) saklar. `status` null gelirse etiket yerine kod gösterilir, uygulama çökmez.
- Bilinmeyen JSON alanı okunmaz, hata sayılmaz. Modelde sadece ekranın kullandığı alanlar bulunur; örnekte bazı alanlar kısaltıldı.

### 5.2 Sayfa sonucu

**`lib/models/page_result.dart`**

```dart
// P05 – Sayfalı liste cevabı
class PageResult<T> {
  const PageResult({
    required this.content,
    required this.page,
    required this.totalPages,
  });

  factory PageResult.fromJson(
    Map<String, dynamic> json,
    T Function(Map<String, dynamic>) fromItem,
  ) => PageResult(
    content: [
      for (final item in json['content'] as List)
        fromItem(item as Map<String, dynamic>),
    ],
    page: json['page'] as int,
    totalPages: json['totalPages'] as int,
  );

  final List<T> content;
  final int page;
  final int totalPages;

  bool get hasMore => page + 1 < totalPages;
}
```

### 5.3 Hata

**`lib/core/errors/api_exception.dart`**

```dart
// P03 – API hatası
class ApiException implements Exception {
  const ApiException({
    required this.message,
    this.status,
    this.code,
    this.fieldErrors = const {},
    this.handledBySession = false,
  });

  /// HTTP durumu. Cevap hiç gelmediyse (ağ hatası, zaman aşımı) null.
  final int? status;

  /// Backend'in MessageType kodu, ör. "1004".
  final String? code;

  /// Ekranda gösterilecek metin. Alan hatalarında mesajların birleşimi.
  final String message;

  /// 400 cevabındaki alan hataları: alan adı → mesaj.
  final Map<String, String> fieldErrors;

  /// Token'lı istekte 401 veya 403: mesajı oturum katmanı gösterdi,
  /// ekran tekrarlamaz. ApiClient doldurur.
  final bool handledBySession;

  bool get isNetwork => status == null;

  @override
  String toString() => 'ApiException($status, $code, $message)';
}
```

`toString` istek başlığını veya gövdesini içermez (bölüm 8).

### 5.4 Repository

**`lib/repositories/order_repository.dart`**

```dart
// P06 – Emir repository arayüzü
import 'package:borsalig_mobile/models/order.dart';
import 'package:borsalig_mobile/models/page_result.dart';

abstract interface class IOrderRepository {
  Future<PageResult<Order>> getOrders({
    required int portfolioId,
    OrderStatus? status,
    int page = 0,
  });

  Future<Order> cancelOrder(int id);
}
```

**`lib/repositories/impl/order_repository_impl.dart`**

```dart
// P06 – Emir repository implementasyonu
import 'package:borsalig_mobile/models/order.dart';
import 'package:borsalig_mobile/models/page_result.dart';
import 'package:borsalig_mobile/repositories/order_repository.dart';
import 'package:borsalig_mobile/services/api_client.dart';

class OrderRepositoryImpl implements IOrderRepository {
  OrderRepositoryImpl(this._api);

  final ApiClient _api;

  @override
  Future<PageResult<Order>> getOrders({
    required int portfolioId,
    OrderStatus? status,
    int page = 0,
  }) async {
    final data = await _api.get(
      '/orders',
      query: {
        'portfolioId': portfolioId,
        'status': ?status?.code,
        'page': page,
      },
    );
    return PageResult.fromJson(data as Map<String, dynamic>, Order.fromJson);
  }

  @override
  Future<Order> cancelOrder(int id) async {
    final data = await _api.post('/orders/$id/cancel');
    return Order.fromJson(data as Map<String, dynamic>);
  }
}
```

`ApiClient` metotları `RootEntity`'nin `data`'sını döner, hatada `ApiException` fırlatır. Repository `try/catch` yazmaz ve `dio`'yu bilmez. `'status': ?değer` yazımı, değer null ise anahtarı hiç eklemez.

### 5.5 Provider ve Notifier

**`lib/providers/order_providers.dart`**

```dart
// P06 – Emir provider'ları
import 'package:borsalig_mobile/models/order.dart';
import 'package:borsalig_mobile/models/page_result.dart';
import 'package:borsalig_mobile/providers/core_providers.dart';
import 'package:borsalig_mobile/repositories/impl/order_repository_impl.dart';
import 'package:borsalig_mobile/repositories/order_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final orderRepositoryProvider = Provider<IOrderRepository>(
  (ref) => OrderRepositoryImpl(ref.watch(apiClientProvider)),
);

final ordersProvider = AsyncNotifierProvider.autoDispose
    .family<OrdersNotifier, PageResult<Order>, int>(OrdersNotifier.new);

class OrdersNotifier extends AsyncNotifier<PageResult<Order>> {
  OrdersNotifier(this.portfolioId);

  final int portfolioId;

  @override
  Future<PageResult<Order>> build() =>
      ref.watch(orderRepositoryProvider).getOrders(portfolioId: portfolioId);

  /// Hata ekrana fırlatılır, liste bozulmaz.
  Future<void> cancel(int orderId) async {
    await ref.read(orderRepositoryProvider).cancelOrder(orderId);
    if (ref.mounted) ref.invalidateSelf();
  }
}
```

- **Tür:** Değişmeyen bağımlılık `Provider`, sadece okunan veri `FutureProvider`, üzerinde işlem yapılan veri `AsyncNotifierProvider`.
- **`autoDispose`:** Ekrana ait her provider'da vardır. Oturum, ayarlar ve repository'lerde yoktur.
- **`family`:** Parametre (portföy id'si) Notifier'ın kurucusuna gelir (Riverpod 3).
- **`ref.watch`** `build` içinde, **`ref.read`** butonla çalışan metotlarda kullanılır.
- **Yazma işlemi** Notifier'da bir metottur. Başarıda ilgili provider'lar `ref.invalidate` ile yenilenir: emirden sonra portföy ve emir listesi, izleme listesi değişince liste.
- **`await`'ten sonra** `ref.mounted` kontrol edilir: kullanıcı ekrandan çıkmışsa provider silinmiştir.
- Bir provider başka bir provider'ın verisine ihtiyaç duyarsa `await ref.watch(xProvider.future)` yazar. Hata olursa asıl `ApiException` gelir, ayrıca yakalanmaz.

### 5.6 Veri ekranı

**`lib/screens/trading/orders_screen.dart`**

```dart
// P06 – Emirlerim ekranı
import 'package:borsalig_mobile/core/errors/api_exception.dart';
import 'package:borsalig_mobile/models/order.dart';
import 'package:borsalig_mobile/providers/app_providers.dart';
import 'package:borsalig_mobile/providers/order_providers.dart';
import 'package:borsalig_mobile/widgets/confirm_dialog.dart';
import 'package:borsalig_mobile/widgets/empty_state.dart';
import 'package:borsalig_mobile/widgets/error_view.dart';
import 'package:borsalig_mobile/widgets/loading_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class OrdersScreen extends ConsumerWidget {
  const OrdersScreen({super.key, required this.portfolioId});

  final int portfolioId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final orders = ref.watch(ordersProvider(portfolioId));
    return Scaffold(
      appBar: AppBar(title: const Text('Emirlerim')),
      body: orders.when(
        skipError: true,
        loading: () => const LoadingView(skeleton: 6),
        error: (error, _) => ErrorView(
          error: error,
          onRetry: () => ref.invalidate(ordersProvider(portfolioId)),
        ),
        data: (page) => page.content.isEmpty
            ? EmptyState(
                title: 'Bu portföyde henüz emir yok',
                message: 'Piyasalar\'dan bir varlık seçip emir verebilirsin.',
              )
            : ListView(
                children: [
                  for (final order in page.content)
                    _OrderRow(
                      order: order,
                      onCancel: () => _cancel(context, ref, order),
                    ),
                ],
              ),
      ),
    );
  }

  Future<void> _cancel(BuildContext context, WidgetRef ref, Order order) async {
    final confirmed = await showConfirmDialog(
      context,
      title: 'Emir iptal edilsin mi?',
      message: 'Emir iptal edilir, bloke tutar serbest kalır.',
      confirmLabel: 'Emri iptal et',
    );
    if (!confirmed || !context.mounted) return;
    final messages = ref.read(messageProvider.notifier);
    try {
      await ref.read(ordersProvider(portfolioId).notifier).cancel(order.id);
      messages.show('İptal edildi');
    } on ApiException catch (e) {
      if (e.handledBySession) return;
      messages.show(e.message);
    }
  }
}

class _OrderRow extends StatelessWidget {
  const _OrderRow({required this.order, required this.onCancel});

  final Order order;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) => ListTile(
    title: Text(order.symbol),
    subtitle: Text(order.statusLabel),
    trailing: order.status == OrderStatus.pending
        ? TextButton(onPressed: onCancel, child: const Text('İptal et'))
        : null,
  );
}
```

- Üç durum her zaman yazılır. `skipError: true`, yenileme hata alınca eski veriyi ekranda tutar; hiç veri yoksa `ErrorView` görünür.
- Örnek kısadır. Uzun ve sayfalı listelerde `ListView` yerine `PagedListView`, provider'da 5.9'daki `PagedNotifier` kullanılır.
- Mesaj `messageProvider` ile verilir, `showSnackBar` sadece `app.dart`'tadır (P04).
- `handledBySession`: 401 ve 403'ün SnackBar'ını `AuthNotifier` gösterir (P04). Ekran da gösterirse aynı mesaj iki kez çıkar. Login ve register'daki 401'de yanlıştır, form hatası olarak ekranda gösterilir.
- İptal örneğinde iki dokunuşu onay diyaloğu önler. Diyalogsuz butonlarda 5.7'deki `_busy` kullanılır.

### 5.7 Form

**`lib/screens/leagues/join_league_screen.dart`**

```dart
// P07 – Koduyla katıl ekranı
import 'package:borsalig_mobile/core/errors/api_exception.dart';
import 'package:borsalig_mobile/core/router/routes.dart';
import 'package:borsalig_mobile/providers/league_providers.dart';
import 'package:borsalig_mobile/widgets/app_text_field.dart';
import 'package:borsalig_mobile/widgets/submit_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class JoinLeagueScreen extends ConsumerStatefulWidget {
  const JoinLeagueScreen({super.key});

  @override
  ConsumerState<JoinLeagueScreen> createState() => _JoinLeagueScreenState();
}

class _JoinLeagueScreenState extends ConsumerState<JoinLeagueScreen> {
  final _formKey = GlobalKey<FormState>();
  final _code = TextEditingController();
  bool _busy = false;
  String? _codeError;

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_busy || !_formKey.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _codeError = null;
    });
    try {
      final leagueId = await ref
          .read(leagueActionsProvider)
          .join(_code.text.trim());
      if (mounted) context.go(Routes.league(leagueId));
    } on ApiException catch (e) {
      if (mounted && !e.handledBySession) {
        setState(() => _codeError = e.fieldErrors['inviteCode'] ?? e.message);
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Koduyla katıl')),
    body: Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          AppTextField(
            label: 'Davet kodu',
            controller: _code,
            enabled: !_busy,
            errorText: _codeError,
            validator: (value) =>
                (value ?? '').trim().isEmpty ? 'Davet kodu boş olamaz' : null,
          ),
          const SizedBox(height: 14),
          SubmitButton(
            label: 'Lige katıl',
            busyLabel: 'Lige katılınıyor',
            busy: _busy,
            onPressed: _submit,
          ),
        ],
      ),
    ),
  );
}
```

- Formun geçici durumu (`_busy`, alan hatası, `TextEditingController`) ekranın içindedir, provider'a taşınmaz.
- Validasyon sadece kolaylık içindir, kuralın sahibi backend'dir. Sınırlar 09'daki "Kural" sütunundan alınır.
- Alan hatası ilgili alanın altında gösterilir. Birden fazla alanlı formda hiçbir alanla eşleşmeyen mesaj butonun üstünde görünür.
- Cevap gelmeyen yazma isteği kendiliğinden tekrar gönderilmez (README 3.4, satır 5).

### 5.8 Periyodik yenileme

**`lib/providers/periodic_refresh.dart`**

```dart
// P05 – Periyodik yenileme kalıbı, P06 – provider'dan provider'a izleme, P07 – koşullu yenileme,
// P10 – eskiyen okuma
import 'dart:async';

import 'package:borsalig_mobile/core/errors/api_exception.dart';
import 'package:borsalig_mobile/providers/app_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Ekran görünürken veriyi belirli aralıkla yeniden okur (FR-MOB-10).
mixin PeriodicRefresh<T> on AsyncNotifier<T> {
  /// Bundan kısa kesinti ekranın gizlenmesi sayılmaz. Bu veriyi izleyen bir
  /// provider yeniden kurulurken dinleme bir kare kesilir; o sırada istek
  /// atılsaydı cevabı yeni kuruluma, o da yeni isteğe yol açardı.
  static const _hiddenAfter = Duration(seconds: 1);

  Timer? _timer;
  Future<void>? _running;

  /// Ekrandaki verinin yeni hâlini okur.
  Future<T> fetch();

  /// Sırası gelen okuma yapılsın mı? Sadece zamanlayıcı bakar: aşağı çekme,
  /// ekrana dönüş ve uygulamanın öne gelmesi her durumda okur.
  bool get shouldPoll => true;

  /// `build` içinden bir kez çağrılır.
  void refreshEvery(Duration interval) {
    void start() {
      _timer?.cancel();
      _timer = Timer.periodic(interval, (_) {
        if (shouldPoll) refresh();
      });
    }

    var isHidden = false;
    Timer? hiding;
    start();
    ref.onDispose(() {
      _timer?.cancel();
      hiding?.cancel();
    });
    // Ekran görünmüyor (başka sekme veya üstte başka sayfa): istek atılmaz.
    ref.onCancel(() {
      _timer?.cancel();
      hiding = Timer(_hiddenAfter, () => isHidden = true);
    });
    ref.onResume(() {
      hiding?.cancel();
      start();
      if (isHidden) {
        // Ekran dönerken başka bir kayda geçmişse (ör. portföy silindiyse)
        // bu veriyi artık izleyen yoktur, okunmaz.
        Future.microtask(() {
          if (ref.mounted && !ref.isPaused) refresh();
        });
      }
      isHidden = false;
    });
    // Uygulama öne gelince bir kez hemen yenilenir.
    ref.listen(appActiveProvider, (_, active) {
      if (active) refresh();
    });
  }

  /// Süren bir yenileme varsa ikinci istek atılmaz, onun bitmesi beklenir.
  Future<void> refresh() =>
      _running ??= _refresh().whenComplete(() => _running = null);

  Future<void> _refresh() async {
    // `ref` her `build`'de yenilenir. Okuma sürerken `invalidate` edilirse
    // eldeki eskir ve cevap atılır, yoksa yeni verinin üstüne eskisi yazılırdı.
    final ref = this.ref;
    // İlk yükleme bitmediyse veya hata aldıysa kendiliğinden denenmez.
    if (!ref.mounted || !state.hasValue || !ref.read(appActiveProvider)) return;
    try {
      final fresh = await fetch();
      if (ref.mounted) state = AsyncData(fresh);
    } on ApiException catch (e, stack) {
      if (!ref.mounted) return;
      // Yetki kalkmış veya kayıt silinmiş: her turda aynı hata gelirdi.
      if (e.status == 403 || e.status == 404) _timer?.cancel();
      // Riverpod eski değeri saklar: `hasValue` ve `hasError` birlikte doğru.
      state = AsyncError(e, stack);
    }
  }
}
```

**Kullanımı, `lib/providers/instrument_providers.dart`** (importlar kısaltıldı):

```dart
final instrumentProvider = AsyncNotifierProvider.autoDispose
    .family<InstrumentNotifier, Instrument, int>(InstrumentNotifier.new);

class InstrumentNotifier extends AsyncNotifier<Instrument>
    with PeriodicRefresh<Instrument> {
  InstrumentNotifier(this.id);

  final int id;

  @override
  Future<Instrument> build() {
    refreshEvery(Duration(seconds: ref.watch(refreshSecondsProvider)));
    return fetch();
  }

  @override
  Future<Instrument> fetch() =>
      ref.read(instrumentRepositoryProvider).getInstrument(id);
}
```

- **mixin:** `with` ile sınıfa eklenen hazır kod, Java'daki `default` metotlu arayüz gibi. Farkı, alan da tutabilmesidir (`_timer`).
- **`onDispose` tek başına yetmez.** Alt menüde başka sekmeye geçince ekran bellekte kalır (`StatefulShellRoute`), provider silinmez ve Timer görünmeyen ekran için istek atmaya devam eder. Riverpod 3 görünmeyen ekranın dinlemesini duraklatır ve `onCancel`'ı, ekran geri gelince `onResume`'u çağırır.
- `onResume`, `onCancel` ve `onDispose` içinde `ref` kullanılamaz, Riverpod hata verir. `refresh` bu yüzden `Future.microtask` ile hemen sonraya bırakılır. O sırada veriyi izleyen kalmadıysa istek atılmaz: silinen ligin portföyü seçiliyken Portföy sekmesine dönünce ekran kişisel portföye geçer, eskisi için 404 alınmaz (P07).
- **`_hiddenAfter`:** Bir provider, periyodik yenilenen başka bir provider'ı `ref.watch` ile izliyorsa (ör. `selectedPortfolioProvider`) her veri geldiğinde yeniden kurulur ve dinleme bir kare kesilir: `onCancel`, ardından `onResume`. 1 saniyeden kısa kesinti bu yüzden ekranın gizlenmesi sayılmaz ve istek atılmaz. Bu ayrım olmadan istek sonsuz döngüye giriyordu (31 Ara'da P06'nın testi yakaladı).
- **`shouldPoll`:** Her veri sürekli değişmez: başlamamış ligin sıralaması sabittir, biten lig bir kez daha okunup durur. `LeagueDetailNotifier` bu getter'ı ligin durumuna göre `false` yapar. Timer çalışmaya devam eder, sadece istek atmaz (P07).
- `_running`: Önceki cevap gelmeden yenisi istenmez. Uyuyan sunucuda istekler birikmez.
- **Yenileme hatası:** `state = AsyncError(…)` eski değeri silmez. Ekran `when(skipError: true, …)` ile eski veriyi çizer, `hasValue && hasError` ise "Fiyatlar güncellenemiyor" şeridini (`StaleBar`) gösterir.
- `appActiveProvider` uygulamanın önde olup olmadığını tutar (P04). `refreshSecondsProvider` ayardaki 3 veya 5 saniyedir (M4). Her verinin aralığı 03 bölüm 7'dedir.

### 5.9 Sayfalı liste

**`lib/providers/paged_notifier.dart`**

```dart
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
```

- Alt sınıf sadece `fetchPage` ve `idOf` yazar. Süzgeç `family` parametresidir: süzgeç değişince yeni provider başlar, eskisinin geç gelen cevabı ekrana ulaşmaz (FR-MOB-14).
- Fiyatı yenilenen liste ayrıca `PeriodicRefresh`'i ekler ve `fetch()` içinde `refetchLoaded()`'ı çağırır. Emirlerim gibi periyodik olmayan liste eklemez.
- Sıradaki sayfa `pages`'ten okunur, satır sayısından hesaplanmaz: araya kayıt girince tekrarlanan satırlar elenir, sayı 20'nin katı olmaz ve aynı sayfa sürekli istenirdi.
- `_generation` sadece liste gerçekten baştan yüklenince artar. Aşağı çekme hata alırsa bekleyen sayfa atılmaz, yoksa liste "yükleniyor"da takılırdı.
- Backend'in sildiği satır `removeItem` ile çıkarılır (P09B). Kalan sayfalar bir satır öne kaydığı için `pages` bir azalır: son yüklenen sayfa yeniden istenir, bilinen satırlar elenir, araya düşen satır böylece gelir.
- Sonraki sayfa beklenirken veya hata almışken `reload` çağrılırsa o sayfa yeniden istenir (P09B). İstenmezse listenin sonundaki satır "yükleniyor"da kalırdı.
- Ekranda `PagedListView` kullanılır: son satır çizilince `loadMore`, aşağı çekince `reload`.

## 6. Hata yönetimi

Hangi HTTP durumunda ne yapılacağı [06](06-authentication-authorization.md) bölüm 4'tedir.

| Nerede | Ne yapılır |
|---|---|
| `ApiClient` | `DioException` yakalanır, `ApiException`'a çevrilir. Token'lı istekteki 401 ve 403 `onUnauthorized` ve `onForbidden` ile `AuthNotifier`'a bildirilir; mesajı o gösterir, `handledBySession` doğru olur |
| Repository | Yakalanmaz |
| Provider, okuma | Yakalanmaz, `AsyncError` olur. Tek istisna periyodik yenilemedir (5.8) |
| Provider, yazma | Yakalanmaz, ekrana fırlatılır |
| Ekran, okuma | `ErrorView`. `Object` alır; `ApiException` değilse "Beklenmeyen bir hata oluştu" yazar (öneri) |
| Ekran, yazma | `on ApiException catch (e)`: `handledBySession` ise hiçbir şey yapılmaz; alan hatası formda, diğeri `SnackBar`'da |

- `catch (e)` ile bütün hatalar yutulmaz. Sadece `ApiException` beklenir; başka bir hata programlama hatasıdır ve görünmelidir.
- Boş `catch` bloğu sadece nedenini yazan bir yorumla kabul edilir (5.8'deki gibi).
- Riverpod'un otomatik yeniden denemesi `ProviderScope(retry: (_, _) => null)` ile kapalıdır (03 bölüm 3).

## 7. Arayüz kodu

- Renk `Theme.of(context).colorScheme` ve `AppColors`'tan, yazı `textTheme`'den gelir. `Color(0x…)`, `Colors.…` ve `fontSize` ekran kodunda yazılmaz (05 bölüm 2 ve 3).
- 05 bölüm 5'te adı geçen widget varsa yenisi yazılmaz.
- Değişmeyen widget `const` olur.
- `await`'ten sonra `BuildContext` kullanmadan önce `context.mounted` (veya `State` içinde `mounted`) kontrol edilir.
- `build` içinde istek atılmaz, provider değiştirilmez.
- Yetkiye bağlı öğe `PermissionGate` ile sarılır; `role` alanıyla karar verilmez (M6).
- Türkçe metin kullanıldığı ekranda, doğrudan yazılır; ayrı metin dosyası yoktur (öneri). Sabit değerlerin etiketi enum'dadır (5.1). Backend mesajı değiştirilmez (M34).
- Bir `build` metodu yaklaşık 60 satırı geçerse parçalara bölünür. Parça, `_buildX()` metodu değil özel bir widget sınıfı olur (öneri).

## 8. Güvenlik

- Token sadece `TokenStorage` içinden okunur ve yazılır. Şifre istekten sonra hiçbir yerde tutulmaz.
- `print`, `debugPrint`, `dart:developer` ve dio `LogInterceptor` kullanılmaz (NFR-MOB-04).
- API adresi `AppConfig`'ten gelir, koda yazılmaz (NFR-MOB-05).
- Bağlantı veya anahtar gerektiren hiçbir değer repoya girmez.
- Token, şifre veya e-posta test verisinde gerçek değil, `test@example.com` gibi örnek değerdir.

## 9. Test

**Ne test edilir** (03 bölüm 10): model çözümleme, provider davranışı, yönlendirme, form validasyonu, Loading / Error / Empty, yetkiye göre görünürlük, taşma.
**Ne edilmez** (M12): canlı API, Flutter ve paketlerin kendi davranışı, piksel karşılaştırması.

- Test adı gereksinim numarasıyla başlar: `FR-…`, `NFR-…`, `FR-MOB-…`, `INV-…`. `K` numarası kullanılmaz (NFR-MOB-09).
- Sahte repository arayüzü uygular, `overrideWithValue` ile verilir. Mock kütüphanesi yoktur.
- Testler birbirinden bağımsızdır, gerçek süre beklemez: `tester.pump(Duration(...))` kullanılır.

**`test/support/fake_order_repository.dart`**

```dart
// P06 – Testler için sahte emir repository'si
import 'package:borsalig_mobile/core/errors/api_exception.dart';
import 'package:borsalig_mobile/models/order.dart';
import 'package:borsalig_mobile/models/page_result.dart';
import 'package:borsalig_mobile/repositories/order_repository.dart';

class FakeOrderRepository implements IOrderRepository {
  FakeOrderRepository({this.orders = const [], this.error});

  List<Order> orders;
  ApiException? error;
  final cancelledIds = <int>[];

  @override
  Future<PageResult<Order>> getOrders({
    required int portfolioId,
    OrderStatus? status,
    int page = 0,
  }) async {
    if (error != null) throw error!;
    return PageResult(content: orders, page: 0, totalPages: 1);
  }

  @override
  Future<Order> cancelOrder(int id) async {
    cancelledIds.add(id);
    return orders.firstWhere((order) => order.id == id);
  }
}
```

**`test/screens/trading/orders_screen_test.dart`**

```dart
// P06 – Emirlerim ekranı testleri
import 'package:borsalig_mobile/core/errors/api_exception.dart';
import 'package:borsalig_mobile/models/order.dart';
import 'package:borsalig_mobile/providers/order_providers.dart';
import 'package:borsalig_mobile/screens/trading/orders_screen.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fake_order_repository.dart';
import '../../support/pump_app.dart';

void main() {
  Order order(String status) => Order.fromJson({
    'id': 1,
    'symbol': 'THYAO',
    'quantity': 10,
    'status': status,
    'createdAt': '2026-12-24T14:05:00',
  });

  Future<void> pumpScreen(
    WidgetTester tester,
    FakeOrderRepository repository,
  ) => pumpApp(
    tester,
    const OrdersScreen(portfolioId: 20),
    overrides: [orderRepositoryProvider.overrideWithValue(repository)],
  );

  testWidgets('FR-TRD-18 emir listesi boşsa açıklama görünür', (tester) async {
    await pumpScreen(tester, FakeOrderRepository());
    await tester.pumpAndSettle();
    expect(find.text('Bu portföyde henüz emir yok'), findsOneWidget);
  });

  testWidgets('NFR-MOB-02 hatadan sonra Tekrar dene listeyi getirir', (
    tester,
  ) async {
    final repository = FakeOrderRepository(
      orders: [order('FILLED')],
      error: const ApiException(message: 'Sunucuya ulaşılamadı'),
    );
    await pumpScreen(tester, repository);
    await tester.pumpAndSettle();
    expect(find.text('Sunucuya ulaşılamadı'), findsOneWidget);

    repository.error = null;
    await tester.tap(find.text('Tekrar dene'));
    await tester.pumpAndSettle();
    expect(find.text('THYAO'), findsOneWidget);
  });

  testWidgets('FR-TRD-22 bekleyen emir onaydan sonra iptal edilir', (
    tester,
  ) async {
    final repository = FakeOrderRepository(orders: [order('PENDING')]);
    await pumpScreen(tester, repository);
    await tester.pumpAndSettle();
    await tester.tap(find.text('İptal et'));
    await tester.pumpAndSettle();
    expect(repository.cancelledIds, isEmpty);

    await tester.tap(find.text('Emri iptal et'));
    await tester.pumpAndSettle();
    expect(repository.cancelledIds, [1]);
  });
}
```

## 10. Yorumlar

- Her Dart dosyasının **ilk satırı** onu üreten prompt'tur: `// P06 – Emirlerim ekranı` (NFR-MOB-10). Dosyayı sonradan başka bir prompt da değiştirirse aynı satıra eklenir: `// P03 – Yönlendirme, P04 – sayfa koruması ve sekmeler` (README bölüm 6).
- Yorum kodun ne yaptığını değil, **neden** öyle yapıldığını anlatır: sınır durumu, backend davranışı, beklenmeyen bir Flutter ayrıntısı. Gerekiyorsa gereksinim numarası yazılır.
- Yorumlar Türkçe ve kısadır. Yorum satırına alınmış kod ve sahipsiz `TODO` bırakılmaz.
- Prompt numarası `prompts/README.md` indeksinden alınır.

## 11. Denetim komutları

`flutter analyze`, `flutter test` ve `prompts/README.md` bölüm 3.5'teki ortak denetim. Komutlar orada durur, burada tekrar edilmez.

Örnekleri yeniden denemek için: kalın yazılmış dosya yollarının altındaki `dart` blokları geçici bir projeye (yolu Türkçe harf içermeyen, ör. git'e girmeyen `build/` altında) çıkarılır, eksik parçalar (`ApiClient`, ortak widget'lar, `core_providers.dart`) boş gövdeyle tamamlanır ve `flutter analyze` çalıştırılır.
