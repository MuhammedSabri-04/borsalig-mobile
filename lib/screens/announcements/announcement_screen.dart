// P10 – Duyuru detayı
import 'package:borsalig_mobile/models/announcement.dart';
import 'package:borsalig_mobile/widgets/announcement_row.dart';
import 'package:borsalig_mobile/widgets/app_top_bar.dart';
import 'package:flutter/material.dart';

/// Duyurunun tamamı. Kayıt listeden gelir, ayrı istek atılmaz.
class AnnouncementScreen extends StatelessWidget {
  const AnnouncementScreen({super.key, required this.announcement});

  final Announcement announcement;

  @override
  Widget build(BuildContext context) {
    final styles = Theme.of(context).textTheme;
    return Scaffold(
      appBar: const AppTopBar(title: 'Duyuru', showBack: true),
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 22),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Semantics(
                header: true,
                child: Text(announcement.title, style: styles.headlineMedium),
              ),
              const SizedBox(height: 6),
              AnnouncementByline(announcement),
              const SizedBox(height: 18),
              Text(
                announcement.body,
                style: styles.bodyLarge!.copyWith(height: 1.5),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
