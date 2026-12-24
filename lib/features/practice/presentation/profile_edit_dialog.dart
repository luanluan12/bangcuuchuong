import 'package:flutter/material.dart';
import '../../../l10n/generated/app_localizations.dart';

Future<String?> showProfileEditDialog(BuildContext context, String name) =>
    showDialog<String>(
      context: context,
      builder: (_) => ProfileEditDialog(name: name),
    );

class ProfileEditDialog extends StatefulWidget {
  final String name;
  const ProfileEditDialog({super.key, required this.name});

  @override
  State<ProfileEditDialog> createState() => _ProfileEditDialogState();
}

class _ProfileEditDialogState extends State<ProfileEditDialog> {
  late final TextEditingController _controller =
      TextEditingController(text: widget.name);
  static const _accent = Color(0xff087b88);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _save() {
    final name = _controller.text.trim();
    if (name.isNotEmpty) Navigator.of(context).pop(name);
  }

  @override
  Widget build(BuildContext context) => Dialog(
        backgroundColor: const Color(0xfffcfefe),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
        insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 400),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(22),
            child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: const Color(0xffdff3ee),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: const Icon(Icons.manage_accounts_rounded,
                          color: _accent, size: 28),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                        child: Text(L10n.of(context)!.editProfile,
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.normal,
                              color: Color(0xff203e42),
                            ))),
                  ]),
                  const SizedBox(height: 10),
                  Text(L10n.of(context)!.profileEditDescription,
                      style: TextStyle(color: Color(0xff597176), fontSize: 14)),
                  const SizedBox(height: 20),
                  TextField(
                    controller: _controller,
                    maxLength: 24,
                    textInputAction: TextInputAction.done,
                    onChanged: (_) => setState(() {}),
                    onSubmitted: (_) => _save(),
                    decoration: InputDecoration(
                      labelText: L10n.of(context)!.displayName,
                      prefixIcon: const Icon(Icons.person_outline_rounded,
                          color: _accent),
                      filled: true,
                      fillColor: const Color(0xffeef7f5),
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide:
                              const BorderSide(color: Color(0xffc5dcd7))),
                      enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide:
                              const BorderSide(color: Color(0xffc5dcd7))),
                      focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide:
                              const BorderSide(color: _accent, width: 2)),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(children: [
                    Expanded(
                        child: OutlinedButton(
                      onPressed: () => Navigator.of(context).pop(),
                      style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 14)),
                      child: Text(L10n.of(context)!.cancel),
                    )),
                    const SizedBox(width: 10),
                    Expanded(
                        child: FilledButton.icon(
                      onPressed: _controller.text.trim().isEmpty ? null : _save,
                      style: FilledButton.styleFrom(
                          backgroundColor: _accent,
                          padding: const EdgeInsets.symmetric(vertical: 14)),
                      icon: const Icon(Icons.check_rounded, size: 20),
                      label: Text(L10n.of(context)!.save),
                    )),
                  ]),
                ]),
          ),
        ),
      );
}
