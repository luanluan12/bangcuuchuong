import 'package:flutter/material.dart';
import '../../l10n/generated/app_localizations.dart';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

import '../../core/firebase_service.dart';
import 'phone_login_screen.dart';

class FirebaseSettings extends StatefulWidget {
  const FirebaseSettings({super.key});
  @override
  State<FirebaseSettings> createState() => _FirebaseSettingsState();
}

class _FirebaseSettingsState extends State<FirebaseSettings> {
  final service = FirebaseService.instance;
  bool busy = false;

  Future<void> copyTestToken() async {
    try {
      final token = await FirebaseMessaging.instance.getToken();
      if (token == null || token.isEmpty) {
        throw StateError('FCM token unavailable');
      }
      await Clipboard.setData(ClipboardData(text: token));
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(L10n.of(context)!.fcmTokenCopied)),
        );
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(L10n.of(context)!.fcmTokenUnavailable)),
        );
      }
    }
  }

  Future<void> changePush(bool enabled) async {
    if (!service.ready) {
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(L10n.of(context)!.firebaseSetupRequired)));
      return;
    }
    setState(() => busy = true);
    try {
      final ok = await service.setPushEnabled(enabled);
      if (!ok && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text(L10n.of(context)!.notificationPermissionRequired)));
      }
    } catch (_) {
      if (mounted)
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text(L10n.of(context)!.notificationUpdateFailed)));
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> account() async {
    if (service.user == null) {
      await Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => const PhoneLoginScreen()));
      return;
    }
    final confirm = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
              title: Text(L10n.of(context)!.signOutQuestion),
              actions: [
                TextButton(
                    onPressed: () => Navigator.pop(context, false),
                    child: Text(L10n.of(context)!.cancel)),
                FilledButton(
                    onPressed: () => Navigator.pop(context, true),
                    child: Text(L10n.of(context)!.signOut))
              ],
            ));
    if (confirm == true) {
      try {
        await service.signOut();
      } catch (_) {
        if (mounted)
          ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(L10n.of(context)!.signOutFailed)));
      }
    }
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: service,
        builder: (context, _) => Column(children: [
          Material(
              color: Colors.white,
              borderRadius: BorderRadius.circular(22),
              clipBehavior: Clip.antiAlias,
              child: ListTile(
                  leading: const Icon(Icons.phone_android_rounded,
                      color: Color(0xff087e94)),
                  title: Text(service.user == null
                      ? L10n.of(context)!.phoneLogin
                      : L10n.of(context)!.signOut),
                  subtitle: Text(
                      service.user?.phoneNumber ?? L10n.of(context)!.verifyOtp),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: account)),
          const SizedBox(height: 14),
          Material(
              color: Colors.white,
              borderRadius: BorderRadius.circular(22),
              clipBehavior: Clip.antiAlias,
              child: SwitchListTile(
                  secondary: const Icon(Icons.notifications_rounded,
                      color: Color(0xff087e94)),
                  title: Text(L10n.of(context)!.pushNotifications),
                  subtitle: Text(service.ready && !service.supportsPush
                      ? L10n.of(context)!.androidIosOnly
                      : L10n.of(context)!.pushSubtitle),
                  value: service.pushEnabled,
                  onChanged: busy || (service.ready && !service.supportsPush)
                      ? null
                      : changePush)),
          if (kDebugMode && service.supportsPush && service.pushEnabled) ...[
            const SizedBox(height: 8),
            TextButton.icon(
              onPressed: copyTestToken,
              icon: const Icon(Icons.copy_rounded),
              label: Text(L10n.of(context)!.copyTestToken),
            ),
          ],
        ]),
      );
}
