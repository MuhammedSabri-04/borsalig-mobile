// P05 – Testlerde kullanılan örnek piyasalar ve varlıklar
import 'package:borsalig_mobile/models/instrument.dart';
import 'package:borsalig_mobile/models/market.dart';
import 'package:borsalig_mobile/models/price_point.dart';
import 'package:borsalig_mobile/models/sector.dart';

Market market(
  String code, {
  String? name,
  String currency = 'TRY',
  String openTime = '10:00:00',
  String closeTime = '18:00:00',
  double commissionRate = 0.002,
  bool weekendOpen = false,
  bool active = true,
  bool isOpen = true,
}) => Market(
  id: code.hashCode,
  code: code,
  name: name ?? code,
  currency: currency,
  openTime: openTime,
  closeTime: closeTime,
  commissionRate: commissionRate,
  weekendOpen: weekendOpen,
  active: active,
  isOpen: isOpen,
);

final markets = [
  market('BIST', name: 'Borsa İstanbul'),
  market(
    'CRYPTO',
    name: 'Kripto para piyasası',
    openTime: '00:00:00',
    closeTime: '00:00:00',
    weekendOpen: true,
  ),
  market(
    'FX',
    name: 'Döviz piyasası',
    openTime: '00:00:00',
    closeTime: '00:00:00',
  ),
  market(
    'NASDAQ',
    name: 'NASDAQ',
    currency: 'USD',
    openTime: '17:30:00',
    closeTime: '23:59:00',
    isOpen: false,
  ),
];

const sectors = [
  Sector(id: 2, name: 'Bankacılık'),
  Sector(id: 4, name: 'Havacılık'),
  Sector(id: 7, name: 'Teknoloji'),
];

Instrument instrument(
  int id,
  String symbol, {
  String? name,
  String marketCode = 'BIST',
  int sectorId = 4,
  String sectorName = 'Havacılık',
  double price = 100,
  bool active = true,
}) => Instrument(
  id: id,
  symbol: symbol,
  name: name ?? '$symbol şirketi',
  marketCode: marketCode,
  sectorId: sectorId,
  sectorName: sectorName,
  currentPrice: price,
  active: active,
);

final thyao = instrument(1, 'THYAO', name: 'Türk Hava Yolları', price: 318.4);

/// Canlıdaki gibi dört piyasadan varlıklar.
final instruments = [
  instrument(
    8,
    'AAPL',
    name: 'Apple',
    marketCode: 'NASDAQ',
    sectorId: 7,
    sectorName: 'Teknoloji',
    price: 6842.15,
  ),
  instrument(
    2,
    'AKBNK',
    name: 'Akbank',
    sectorId: 2,
    sectorName: 'Bankacılık',
    price: 58.2,
  ),
  instrument(
    11,
    'BTC',
    name: 'Bitcoin',
    marketCode: 'CRYPTO',
    price: 3245670.5,
  ),
  instrument(3, 'PGSUS', name: 'Pegasus Hava Taşımacılığı', price: 240.5),
  thyao,
  instrument(
    14,
    'USDTRY',
    name: 'Amerikan doları',
    marketCode: 'FX',
    price: 43.1234,
  ),
];

/// Sayfalama testleri için [count] varlık.
List<Instrument> manyInstruments(int count) => [
  for (var i = 0; i < count; i++)
    instrument(i, 'V${i.toString().padLeft(3, '0')}', price: 100.0 + i),
];

Instrument withPrice(Instrument instrument, double price) => Instrument(
  id: instrument.id,
  symbol: instrument.symbol,
  name: instrument.name,
  marketCode: instrument.marketCode,
  sectorId: instrument.sectorId,
  sectorName: instrument.sectorName,
  currentPrice: price,
  active: instrument.active,
);

/// Dakikada bir kayıt. Fiyat 100'den başlar, küçük dalgayla artar.
List<PricePoint> pricePoints(int count) => [
  for (var i = 0; i < count; i++)
    PricePoint(
      price: 100 + i * 0.05 + (i % 7) * 0.4,
      recordedAt: DateTime(2026, 12, 24, 13, 30).add(Duration(minutes: i)),
    ),
];
