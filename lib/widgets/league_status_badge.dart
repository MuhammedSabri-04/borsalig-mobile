// P07 – Lig durumu rozeti
import 'package:borsalig_mobile/models/league_status.dart';
import 'package:borsalig_mobile/widgets/status_badge.dart';
import 'package:flutter/material.dart';

/// "Başlamadı" sarı, "Devam ediyor" yeşil, "Bitti" ve bilinmeyen durum gri.
class LeagueStatusBadge extends StatelessWidget {
  const LeagueStatusBadge({
    super.key,
    required this.status,
    required this.label,
  });

  final LeagueStatus? status;
  final String label;

  @override
  Widget build(BuildContext context) => StatusBadge(
    label: label,
    tone: switch (status) {
      .pending => .yellow,
      .active => .green,
      .finished || null => .gray,
    },
  );
}
