// P13 – Piyasa yönetimi ekranı
import 'package:borsalig_mobile/providers/permission_providers.dart';
import 'package:borsalig_mobile/providers/settings_providers.dart';
import 'package:borsalig_mobile/screens/management/announcements_tab.dart';
import 'package:borsalig_mobile/screens/management/instruments_tab.dart';
import 'package:borsalig_mobile/screens/management/management_tab.dart';
import 'package:borsalig_mobile/screens/management/market_event_tab.dart';
import 'package:borsalig_mobile/widgets/app_tabs.dart';
import 'package:borsalig_mobile/widgets/app_top_bar.dart';
import 'package:borsalig_mobile/widgets/info_box.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Varlıklar, piyasa olayı ve duyurular. Her sekme kendi koduyla görünür,
/// açılmayan sekme kurulmaz ve isteği gitmez (FR-MKT-13, FR-SIM-11,
/// FR-ANN-05).
class MarketManagementScreen extends ConsumerStatefulWidget {
  const MarketManagementScreen({super.key});

  @override
  ConsumerState<MarketManagementScreen> createState() =>
      _MarketManagementScreenState();
}

class _MarketManagementScreenState
    extends ConsumerState<MarketManagementScreen> {
  ManagementTab? _selected;

  @override
  Widget build(BuildContext context) {
    final owned = ref.watch(permissionsProvider);
    final tabs = ManagementTab.visible(
      owned,
      developerMode: ref.watch(developerModeProvider),
    );
    // Seçili sekmenin kodu ekran açıkken kalkarsa kalan ilk sekme açılır.
    final tab = tabs.contains(_selected) ? _selected : tabs.firstOrNull;
    return Scaffold(
      appBar: AppTopBar(
        title: 'Piyasa yönetimi',
        showBack: true,
        bottom: tab == null || tabs.length == 1
            ? null
            : PreferredSize(
                preferredSize: const Size.fromHeight(52),
                child: AppTabs(
                  labels: [for (final tab in tabs) tab.labelFor(owned)],
                  selected: tabs.indexOf(tab),
                  onBand: true,
                  onChanged: (index) => setState(() => _selected = tabs[index]),
                ),
              ),
      ),
      body: switch (tab) {
        .instruments => const InstrumentsTab(),
        .marketEvent => const MarketEventTab(),
        .announcements => const AnnouncementsTab(),
        null => const Padding(
          padding: EdgeInsets.all(20),
          child: InfoBox(
            message: 'Piyasa ve sektör düzenleme web arayüzündedir',
            tone: InfoTone.gray,
          ),
        ),
      },
    );
  }
}
