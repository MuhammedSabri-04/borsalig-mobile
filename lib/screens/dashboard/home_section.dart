// P10 – Ana sayfa bölümünün çerçevesi
import 'package:borsalig_mobile/widgets/skeleton_row.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Ana sayfanın bir bölümü: başlık, sağda bağlantı ve verinin durumu. Her bölüm
/// kendi verisini bekler, biri okunamayınca diğerleri görünür.
class HomeSection<T> extends StatelessWidget {
  const HomeSection({
    super.key,
    this.title,
    this.link,
    required this.value,
    required this.onRetry,
    required this.builder,
  });

  /// Petrol bandın devamı olan bölümde null, altında boşluk da bırakılmaz.
  final String? title;
  final HomeLink? link;
  final AsyncValue<T> value;
  final VoidCallback onRetry;
  final Widget Function(T data) builder;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      if (title case final title?) HomeSectionHeader(title: title, link: link),
      value.when(
        skipLoadingOnReload: true,
        skipLoadingOnRefresh: value.hasValue,
        skipError: true,
        loading: () => Semantics(
          liveRegion: true,
          label: 'Yükleniyor',
          child: const Column(children: [SkeletonRow(), SkeletonRow()]),
        ),
        error: (_, _) => _Unreadable(onRetry: onRetry),
        data: builder,
      ),
      if (title != null) const SizedBox(height: 12),
    ],
  );
}

/// Bölümün sağ üstündeki bağlantı.
class HomeLink {
  const HomeLink(this.label, this.onTap);

  final String label;
  final VoidCallback onTap;
}

class HomeSectionHeader extends StatelessWidget {
  const HomeSectionHeader({super.key, required this.title, this.link});

  final String title;
  final HomeLink? link;

  @override
  Widget build(BuildContext context) {
    final link = this.link;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 8, 0),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48),
        child: Row(
          children: [
            Expanded(
              child: Semantics(
                header: true,
                child: Text(
                  title,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
            ),
            if (link != null)
              TextButton(onPressed: link.onTap, child: Text(link.label)),
          ],
        ),
      ),
    );
  }
}

/// Bölümde gösterilecek kayıt yokken tek cümle.
class HomeNote extends StatelessWidget {
  const HomeNote(this.text, {super.key, this.action});

  final String text;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            text,
            style: theme.textTheme.bodyLarge!.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          if (action case final action?) ...[
            const SizedBox(height: 12),
            action,
          ],
        ],
      ),
    );
  }
}

class _Unreadable extends StatelessWidget {
  const _Unreadable({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(20, 4, 8, 4),
    child: Row(
      children: [
        Expanded(
          child: Semantics(
            liveRegion: true,
            child: Text(
              'Bu bölüm okunamadı',
              style: Theme.of(context).textTheme.bodyLarge,
            ),
          ),
        ),
        TextButton(onPressed: onRetry, child: const Text('Tekrar dene')),
      ],
    ),
  );
}
