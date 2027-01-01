// P13 – Silinemeyen varlık diyaloğu
import 'package:flutter/material.dart';

/// Silme 422 alınca backend'in [message]'ını gösterir. Kullanıcı
/// "Pasifleştir"i seçerse true döner (FR-MKT-12).
///
/// [canDeactivate] yanlışsa (varlık zaten pasif veya yetki yok) öneri çizilmez.
Future<bool> showInstrumentInUseDialog(
  BuildContext context, {
  required String message,
  required bool canDeactivate,
}) async {
  final deactivate = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      scrollable: true,
      title: const Text('Varlık silinemedi'),
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: Text(canDeactivate ? 'Vazgeç' : 'Kapat'),
        ),
        if (canDeactivate)
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Pasifleştir'),
          ),
      ],
    ),
  );
  return deactivate ?? false;
}
