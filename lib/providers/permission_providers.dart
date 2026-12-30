// P03 – Yetki provider'ı, P04 – oturuma bağlandı
import 'package:borsalig_mobile/providers/auth_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Kullanıcının yetki kodları. Girişsizken boştur.
final permissionsProvider = Provider<Set<String>>(
  (ref) => ref.watch(currentUserProvider)?.permissions ?? const {},
);
