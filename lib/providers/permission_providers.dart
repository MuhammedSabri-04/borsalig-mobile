// P03 – Yetki provider'ı
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Kullanıcının yetki kodları. Giriş P04'te gelene kadar boştur.
final permissionsProvider = Provider<Set<String>>((ref) => const {});
