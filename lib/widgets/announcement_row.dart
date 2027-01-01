// P10 – Duyuru satırı, P13 – satırın altındaki butonlar
import 'package:borsalig_mobile/core/utils/formatters.dart';
import 'package:borsalig_mobile/models/announcement.dart';
import 'package:flutter/material.dart';

/// Başlık, metnin ilk iki satırı, yazan ve zaman (FR-ANN-01).
class AnnouncementRow extends StatelessWidget {
  const AnnouncementRow({
    super.key,
    required this.announcement,
    required this.onTap,
    this.actions = const [],
  });

  final Announcement announcement;
  final VoidCallback onTap;

  /// Metnin altındaki butonlar. Dokunma alanının dışındadır, ekran okuyucu
  /// onları ayrı okur.
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: scheme.outlineVariant)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Ekran okuyucu satırı tek cümle okur.
          MergeSemantics(
            child: InkWell(
              onTap: onTap,
              child: Container(
                width: double.infinity,
                padding: EdgeInsets.fromLTRB(
                  20,
                  14,
                  20,
                  actions.isEmpty ? 14 : 4,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 3,
                  children: [
                    Text(announcement.title, style: theme.textTheme.titleSmall),
                    Text(
                      announcement.body,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodyMedium,
                    ),
                    AnnouncementByline(announcement),
                  ],
                ),
              ),
            ),
          ),
          if (actions.isNotEmpty)
            Padding(
              // Butonun kendi boşluğuyla yazısı satırın metniyle hizalanır.
              padding: const EdgeInsets.fromLTRB(8, 0, 8, 4),
              child: Wrap(spacing: 4, children: actions),
            ),
        ],
      ),
    );
  }
}

/// "Barış Güneş, 24.12.2026 09:40", düzenlendiyse sonunda ", düzenlendi".
class AnnouncementByline extends StatelessWidget {
  const AnnouncementByline(this.announcement, {super.key});

  final Announcement announcement;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final time = Formatters.dateTime(announcement.publishedAt);
    return Text(
      '${announcement.authorName}, $time'
      '${announcement.isEdited ? ', düzenlendi' : ''}',
      style: theme.textTheme.bodySmall!.copyWith(
        color: theme.colorScheme.onSurfaceVariant,
      ),
    );
  }
}
