// P11 – Arama kutusu (P05'teki Piyasalar aramasından)
import 'dart:async';

import 'package:borsalig_mobile/core/theme/app_colors.dart';
import 'package:flutter/material.dart';

/// Üst bandın içindeki arama kutusu. Her harfte aramaz: yazma 400 ms durunca
/// veya klavyede "ara"ya basılınca [onSearch] çağrılır. Metin [controller]'dan
/// okunur.
class SearchField extends StatefulWidget implements PreferredSizeWidget {
  const SearchField({
    super.key,
    required this.controller,
    required this.hint,
    required this.onSearch,
  });

  static const _delay = Duration(milliseconds: 400);
  static const _height = 48.0;
  static const _bottomPadding = 16.0;

  final TextEditingController controller;
  final String hint;
  final VoidCallback onSearch;

  @override
  Size get preferredSize => const Size.fromHeight(_height + _bottomPadding);

  @override
  State<SearchField> createState() => _SearchFieldState();
}

class _SearchFieldState extends State<SearchField> {
  Timer? _timer;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _searchLater() {
    _timer?.cancel();
    // O anki `onSearch` çağrılır: beklerken ekranın süzgeci değişebilir.
    _timer = Timer(SearchField._delay, () => widget.onSearch());
  }

  void _searchNow() {
    _timer?.cancel();
    widget.onSearch();
  }

  void _clear() {
    widget.controller.clear();
    _searchNow();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, SearchField._bottomPadding),
      child: SizedBox(
        height: SearchField._height,
        // Metin değişince sadece bu parça yeniden çizilir.
        child: ValueListenableBuilder(
          valueListenable: widget.controller,
          builder: (context, value, _) => TextField(
            controller: widget.controller,
            onChanged: (_) => _searchLater(),
            onSubmitted: (_) => _searchNow(),
            textInputAction: TextInputAction.search,
            autocorrect: false,
            style: theme.textTheme.bodyLarge!.copyWith(color: scheme.onSurface),
            decoration: InputDecoration(
              hintText: widget.hint,
              filled: true,
              fillColor: scheme.surface,
              contentPadding: const EdgeInsets.symmetric(horizontal: 14),
              // Temadaki odak rengi bandla aynıdır, burada görünmezdi.
              focusedBorder: OutlineInputBorder(
                borderRadius: const BorderRadius.all(Radius.circular(4)),
                borderSide: BorderSide(
                  color: AppColors.of(context).accent,
                  width: 2,
                ),
              ),
              prefixIcon: Icon(Icons.search, color: scheme.onSurfaceVariant),
              suffixIcon: value.text.isEmpty
                  ? null
                  : IconButton(
                      tooltip: 'Aramayı temizle',
                      onPressed: _clear,
                      icon: Icon(Icons.close, color: scheme.onSurfaceVariant),
                    ),
            ),
          ),
        ),
      ),
    );
  }
}
