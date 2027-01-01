// P11 – Rol diyaloğu
import 'package:borsalig_mobile/models/role_name.dart';
import 'package:borsalig_mobile/screens/users/role_options.dart';
import 'package:flutter/material.dart';

/// Seçilen yeni rolü döner. Vazgeçme, dışarı dokunma ve geri tuşu null'dır.
/// İsteği diyalog değil, onu açan ekran gönderir.
Future<RoleName?> showRoleDialog(
  BuildContext context, {
  required RoleName? current,
}) => showDialog<RoleName>(
  context: context,
  builder: (context) => _RoleDialog(current: current),
);

class _RoleDialog extends StatefulWidget {
  const _RoleDialog({required this.current});

  final RoleName? current;

  @override
  State<_RoleDialog> createState() => _RoleDialogState();
}

class _RoleDialogState extends State<_RoleDialog> {
  late RoleName? _selected = widget.current;

  @override
  Widget build(BuildContext context) => AlertDialog(
    scrollable: true,
    title: const Text('Rolü değiştir'),
    contentPadding: const EdgeInsets.fromLTRB(4, 12, 4, 8),
    content: RoleOptions(
      selected: _selected,
      onChanged: (role) => setState(() => _selected = role),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Vazgeç'),
      ),
      FilledButton(
        onPressed: _selected == widget.current
            ? null
            : () => Navigator.pop(context, _selected),
        child: const Text('Rolü değiştir'),
      ),
    ],
  );
}
