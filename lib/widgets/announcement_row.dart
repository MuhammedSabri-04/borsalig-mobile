// P10 – Duyuru satırı
import 'package:borsalig_mobile/core/utils/formatters.dart';
import 'package:borsalig_mobile/models/announcement.dart';
import 'package:flutter/material.dart';

/// Başlık, metnin ilk iki satırı, yazan ve zaman (FR-ANN-01).
class AnnouncementRow extends StatelessWidget {
  const AnnouncementRow({
    super.key,
    required this.announcement,
    required this.onTap,
  });

  final Announcement announcement;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    // Ekran okuyucu satırı tek cümle okur.
    return MergeSemantics(
      child: InkWell(
        onTap: onTap,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          decoration: BoxDecoration(
            border: Border(bottom: BorderSide(color: scheme.outlineVariant)),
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
