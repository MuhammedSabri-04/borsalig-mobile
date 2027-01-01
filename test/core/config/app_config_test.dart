// P03 – API adresi kontrolü testleri, P10 – sürüm ve sunucu adı
import 'dart:io';

import 'package:borsalig_mobile/core/config/app_config.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('NFR-MOB-05 adres verilmezse nedeni yazılır', () {
    expect(AppConfig.validate('', release: false), 'API adresi verilmedi');
  });

  test('NFR-MOB-05 adres biçimi bozuksa kabul edilmez', () {
    for (final url in ['borsalig', 'ftp://example.com', 'https://', '://']) {
      expect(
        AppConfig.validate(url, release: false),
        'API adresi geçersiz',
        reason: url,
      );
    }
  });

  test('NFR-MOB-05 yayın sürümü düz HTTP adresini kabul etmez', () {
    const local = 'http://10.0.2.2:8080/api/v1';
    expect(AppConfig.validate(local, release: false), isNull);
    expect(
      AppConfig.validate(local, release: true),
      'Yayın sürümünde API adresi HTTPS olmalı',
    );
  });

  test('NFR-MOB-05 HTTPS adresi iki derlemede de geçerlidir', () {
    const live = 'https://example.com/api/v1';
    expect(AppConfig.validate(live, release: false), isNull);
    expect(AppConfig.validate(live, release: true), isNull);
  });

  test('FR-MOB-12 sürüm pubspec.yaml ile aynıdır', () {
    final line = File('pubspec.yaml')
        .readAsLinesSync()
        .firstWhere((line) => line.startsWith('version:'));
    // "+1" mağazanın derleme numarasıdır, ekranda yazmaz.
    expect(line.split(':').last.trim().split('+').first, AppConfig.version);
  });

  test('FR-MOB-12 sunucu adı adresin sunucu kısmıdır', () {
    expect(AppConfig.serverLabel('https://example.com/api/v1'), 'example.com');
    expect(AppConfig.serverLabel('http://10.0.2.2:8080/api/v1'), '10.0.2.2');
    expect(AppConfig.serverLabel(''), '');
  });
}
