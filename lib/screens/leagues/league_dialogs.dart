// P07 – Lig işlemlerinin onay diyalogları
import 'package:borsalig_mobile/core/errors/api_exception.dart';
import 'package:borsalig_mobile/models/league.dart';
import 'package:borsalig_mobile/providers/app_providers.dart';
import 'package:borsalig_mobile/providers/league_providers.dart';
import 'package:borsalig_mobile/widgets/confirm_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Kurma veya katılma isteğine cevap gelmedi. İstek yinelenmez (M27).
const noAnswerMessage =
    "Sunucudan cevap gelmedi. İşlem yapılmış olabilir, Liglerim'e bak.";

/// Üyeyi onay alarak çıkarır (FR-LGE-09). Hata [onError] ile gösterilir,
/// verilmezse SnackBar'dadır.
Future<bool> confirmRemoveMember(
  BuildContext context,
  WidgetRef ref, {
  required League league,
  required LeagueMember member,
  required ValueChanged<bool> onBusy,
  ValueChanged<String>? onError,
}) {
  final actions = ref.read(leagueActionsProvider);
  return _confirmAndSend(
    context,
    ref,
    title: '${member.displayName} çıkarılsın mı?',
    message:
        '${member.displayName} ligden çıkarılır, portföyü silinir. '
        'Davet kodu yenilenir.',
    confirmLabel: 'Üyeyi çıkar',
    send: () => actions.removeMember(league.id, member.userId),
    done: 'Üye çıkarıldı',
    onBusy: onBusy,
    onError: onError,
  );
}

/// Ligi onay alarak siler (FR-LGE-21).
Future<bool> confirmDeleteLeague(
  BuildContext context,
  WidgetRef ref, {
  required League league,
  required ValueChanged<bool> onBusy,
}) {
  final actions = ref.read(leagueActionsProvider);
  return _confirmAndSend(
    context,
    ref,
    title: 'Lig silinsin mi?',
    message:
        'Lig, bütün üyelikler ve lig portföyleri silinir. '
        'Bu işlem geri alınamaz.',
    confirmLabel: 'Ligi sil',
    send: () => actions.delete(league.id),
    done: 'Lig silindi',
    onBusy: onBusy,
  );
}

/// Ligden onay alarak ayrılır. Süren ligde sonucu farklıdır (FR-LGE-22, 23).
Future<bool> confirmLeaveLeague(
  BuildContext context,
  WidgetRef ref, {
  required League league,
  required ValueChanged<bool> onBusy,
}) {
  final actions = ref.read(leagueActionsProvider);
  return _confirmAndSend(
    context,
    ref,
    title: 'Ligden ayrılmak istiyor musun?',
    message: league.isPending
        ? 'Üyeliğin ve bu ligdeki portföyün silinir.'
        : 'Sıralamadan çıkarsın, bekleyen emirlerin iptal edilir ve tekrar '
              'katılamazsın. Portföyün silinmez, okuyabilirsin.',
    confirmLabel: 'Ligden ayrıl',
    send: () => actions.leave(league),
    done: 'Ligden ayrıldın',
    onBusy: onBusy,
  );
}

/// Onaylanırsa [send]'i bir kez çalıştırır. İşlem yapıldıysa true döner.
Future<bool> _confirmAndSend(
  BuildContext context,
  WidgetRef ref, {
  required String title,
  required String message,
  required String confirmLabel,
  required Future<void> Function() send,
  required String done,
  required ValueChanged<bool> onBusy,
  ValueChanged<String>? onError,
}) async {
  // Beklerken ekran kapanabilir, mesaj yine de gösterilir.
  final messages = ref.read(messageProvider.notifier);
  final confirmed = await showConfirmDialog(
    context,
    title: title,
    message: message,
    confirmLabel: confirmLabel,
    danger: true,
  );
  if (!confirmed || !context.mounted) return false;
  onBusy(true);
  try {
    await send();
    messages.show(done);
    return true;
  } on ApiException catch (e) {
    if (!e.handledBySession) (onError ?? messages.show)(e.message);
    return false;
  } finally {
    onBusy(false);
  }
}
