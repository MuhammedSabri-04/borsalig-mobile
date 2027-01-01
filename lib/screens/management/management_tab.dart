// P13 – Piyasa yönetimi sekmeleri
import 'package:borsalig_mobile/core/constants/permissions.dart';

/// Sayfanın sekmeleri. Kodlardan biri sekmeyi görmeye yeter (M26).
enum ManagementTab {
  instruments('Varlıklar', _instrumentCodes),
  marketEvent('Piyasa olayı', _eventCodes),
  announcements('Duyurular', _announcementCodes);

  const ManagementTab(this.label, this.anyOf);

  static const _instrumentCodes = {
    Permissions.instrumentCreate,
    Permissions.instrumentUpdate,
    Permissions.instrumentDelete,
  };
  static const _eventCodes = {Permissions.marketEventTrigger};
  static const _announcementCodes = {
    Permissions.announcementCreate,
    Permissions.announcementUpdate,
    Permissions.announcementDelete,
  };

  /// Üç sekmenin bütün kodları.
  static const allCodes = {
    ..._instrumentCodes,
    ..._eventCodes,
    ..._announcementCodes,
  };

  /// Sayfayı açan sekiz kod. Menü öğesi ve route aynı kümeyi kullanır. Sadece
  /// `MARKET_MANAGE` olanın sekmesi yoktur, sayfada açıklama görür.
  static const pageCodes = {...allCodes, Permissions.marketManage};

  final String label;
  final Set<String> anyOf;

  /// Kullanıcının göreceği sekmeler. Geliştirici modunda hepsi.
  static List<ManagementTab> visible(
    Set<String> owned, {
    required bool developerMode,
  }) => [
    for (final tab in values)
      if (developerMode || Permissions.matches(tab.anyOf, owned)) tab,
  ];

  /// Kodu olmadan, sadece geliştirici modunda görünen sekme işaretlidir.
  String labelFor(Set<String> owned) =>
      Permissions.matches(anyOf, owned) ? label : '$label (geliştirici)';
}
