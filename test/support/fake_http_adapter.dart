// P03 – Testler için sahte HTTP katmanı
import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';

/// Ağa çıkmaz: gelen isteği kaydeder, testin verdiği cevabı döner.
class FakeHttpAdapter implements HttpClientAdapter {
  FakeHttpAdapter(this._answer);

  final FutureOr<ResponseBody> Function(RequestOptions request) _answer;
  final requests = <RequestOptions>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    return _answer(options);
  }

  @override
  void close({bool force = false}) {}
}

ResponseBody jsonAnswer(int status, Object body) =>
    textAnswer(status, jsonEncode(body), type: 'application/json');

ResponseBody textAnswer(int status, String body, {String type = 'text/html'}) =>
    ResponseBody.fromString(
      body,
      status,
      headers: {
        Headers.contentTypeHeader: [type],
      },
    );

/// Başarılı cevap: `RootEntity`.
ResponseBody okAnswer(Object? data) =>
    jsonAnswer(200, {'result': true, 'data': data, 'yeniAlan': 1});

/// Hatalı cevap: `ApiError`.
ResponseBody errorAnswer(int status, String code, Object? message) =>
    jsonAnswer(status, {
      'status': status,
      'exception': {'code': code, 'message': message, 'path': '/x'},
    });
