// P06 – Alt eylem çubuğu, P08 – liste ekranlarında sabit durma ölçüsü
import 'package:flutter/material.dart';

/// Ekranın altındaki butonların çubuğu: üstte ince çizgi, tek [child].
class ActionBar extends StatelessWidget {
  const ActionBar({super.key, required this.child});

  final Widget child;

  /// Alçak pencerede (yatay telefon) liste ekranının butonları altta sabit
  /// durmaz, listeyle birlikte kayar. Yoksa satırlara yer kalmazdı.
  static bool isPinned(BuildContext context) =>
      MediaQuery.sizeOf(context).height >= 480;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
    decoration: BoxDecoration(
      color: Theme.of(context).colorScheme.surface,
      border: Border(
        top: BorderSide(color: Theme.of(context).colorScheme.outlineVariant),
      ),
    ),
    child: child,
  );
}

/// Yan yana eşit iki buton. Metinlerden biri sığmazsa alt alta geçerler.
class ButtonPair extends StatelessWidget {
  const ButtonPair({super.key, required this.first, required this.second});

  static const _gap = 12.0;

  final Widget first;
  final Widget second;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      Widget sized(Widget button) => ConstrainedBox(
        constraints: BoxConstraints(
          minWidth: (constraints.maxWidth - _gap) / 2,
        ),
        child: button,
      );
      return OverflowBar(
        spacing: _gap,
        overflowSpacing: _gap,
        overflowAlignment: OverflowBarAlignment.center,
        children: [sized(first), sized(second)],
      );
    },
  );
}

/// Kayan içerik ve altında sabit [actions]. Yer azsa (yatay telefon, küçük
/// ekranda açık klavye) çubuk içerikle birlikte kayar, yoksa içeriğe yer
/// kalmazdı.
class ActionBarBody extends StatelessWidget {
  const ActionBarBody({
    super.key,
    required this.children,
    required this.actions,
  });

  static const _pinnedMinHeight = 400.0;

  final List<Widget> children;

  /// Çubuk yoksa null.
  final Widget? actions;

  @override
  Widget build(BuildContext context) => SafeArea(
    top: false,
    left: false,
    right: false,
    child: LayoutBuilder(
      builder: (context, constraints) {
        final isPinned = constraints.maxHeight >= _pinnedMinHeight;
        final actions = this.actions;
        return Column(
          children: [
            // `ListView` değil: ekran dışında kalan form alanı bellekten
            // silinmez, yazılanı ve odağı kaybolmaz.
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ...children,
                    if (actions != null && !isPinned) actions,
                  ],
                ),
              ),
            ),
            if (actions != null && isPinned) actions,
          ],
        );
      },
    ),
  );
}
