import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'package:flutter/services.dart';

import '../../core/firebase_service.dart';
import '../../core/widgets/common_app_bar.dart';
import '../../l10n/generated/app_localizations.dart';

class PhoneLoginScreen extends StatefulWidget {
  const PhoneLoginScreen({super.key});
  @override
  State<PhoneLoginScreen> createState() => _PhoneLoginScreenState();
}

class _PhoneLoginScreenState extends State<PhoneLoginScreen> {
  final phone = TextEditingController();
  final code = TextEditingController();
  String? verificationId, error;
  ConfirmationResult? webConfirmation;
  bool busy = false;

  @override
  void dispose() {
    phone.dispose();
    code.dispose();
    super.dispose();
  }

  void fail(String message) {
    if (mounted)
      setState(() {
        busy = false;
        error = message;
      });
  }

  String messageFor(Object e) {
    final l10n = L10n.of(context)!;
    if (e is FirebaseAuthException) {
      return switch (e.code) {
        'invalid-phone-number' => l10n.invalidPhoneNumber,
        'invalid-verification-code' => l10n.invalidOtp,
        'session-expired' => l10n.otpExpired,
        'too-many-requests' => l10n.tooManyRequests,
        'quota-exceeded' => l10n.smsQuotaExceeded,
        _ => l10n.authenticationFailed,
      };
    }
    return l10n.connectionFailed;
  }

  Future<void> signIn(PhoneAuthCredential credential) async {
    try {
      await FirebaseAuth.instance.signInWithCredential(credential);
      if (mounted) Navigator.of(context).pop(true);
    } catch (e) {
      fail(messageFor(e));
    }
  }

  Future<void> sendCode() async {
    var number = phone.text.replaceAll(RegExp(r'[\s\-()]'), '');
    if (number.startsWith('0')) number = '+84${number.substring(1)}';
    if (!RegExp(r'^\+[1-9]\d{7,14}$').hasMatch(number)) {
      fail(L10n.of(context)!.enterValidPhone);
      return;
    }
    setState(() {
      busy = true;
      error = null;
    });
    try {
      if (kIsWeb) {
        final confirmation =
            await FirebaseAuth.instance.signInWithPhoneNumber(number);
        if (mounted)
          setState(() {
            webConfirmation = confirmation;
            busy = false;
          });
        return;
      }
      await FirebaseAuth.instance.verifyPhoneNumber(
        phoneNumber: number,
        verificationCompleted: signIn,
        verificationFailed: (e) => fail(messageFor(e)),
        codeSent: (id, _) {
          if (mounted)
            setState(() {
              verificationId = id;
              busy = false;
            });
        },
        codeAutoRetrievalTimeout: (_) {},
      );
    } catch (e) {
      fail(messageFor(e));
    }
  }

  Future<void> verify() async {
    if (!RegExp(r'^\d{6}$').hasMatch(code.text.trim())) {
      fail(L10n.of(context)!.enterSixDigitOtp);
      return;
    }
    setState(() {
      busy = true;
      error = null;
    });
    try {
      if (kIsWeb) {
        await webConfirmation!.confirm(code.text.trim());
        if (mounted) Navigator.of(context).pop(true);
      } else {
        await signIn(PhoneAuthProvider.credential(
            verificationId: verificationId!, smsCode: code.text.trim()));
      }
    } catch (e) {
      fail(messageFor(e));
    }
  }

  @override
  Widget build(BuildContext context) {
    final sent = verificationId != null || webConfirmation != null;
    return Scaffold(
      appBar: const CommonAppBar(),
      body: SafeArea(
          child: Center(
              child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 460),
        child: ListView(padding: const EdgeInsets.all(24), children: [
          const Icon(Icons.phonelink_lock_rounded,
              size: 56, color: Color(0xff087e94)),
          const SizedBox(height: 16),
          Text(
              sent
                  ? L10n.of(context)!.confirmOtp
                  : L10n.of(context)!.phoneLogin,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 12),
          if (!FirebaseService.instance.ready)
            Text(L10n.of(context)!.firebaseMissing)
          else ...[
            Text(L10n.of(context)!.phoneLoginPrivacy),
            const SizedBox(height: 16),
            if (!sent)
              TextField(
                  controller: phone,
                  keyboardType: TextInputType.phone,
                  decoration: InputDecoration(
                      labelText: L10n.of(context)!.phoneNumber,
                      hintText: L10n.of(context)!.phoneNumberHint))
            else
              TextField(
                  controller: code,
                  keyboardType: TextInputType.number,
                  autofillHints: const [AutofillHints.oneTimeCode],
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(6)
                  ],
                  decoration:
                      InputDecoration(labelText: L10n.of(context)!.otpCode)),
            if (error != null)
              Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Text(error!,
                      style: TextStyle(
                          color: Theme.of(context).colorScheme.error))),
            const SizedBox(height: 16),
            FilledButton(
                onPressed: busy
                    ? null
                    : sent
                        ? verify
                        : sendCode,
                child: Text(busy
                    ? L10n.of(context)!.processing
                    : sent
                        ? L10n.of(context)!.confirm
                        : L10n.of(context)!.sendOtp)),
            if (sent)
              TextButton(
                  onPressed: busy
                      ? null
                      : () => setState(() {
                            verificationId = null;
                            webConfirmation = null;
                            code.clear();
                            error = null;
                          }),
                  child: Text(L10n.of(context)!.changePhoneOrResend)),
          ],
        ]),
      ))),
    );
  }
}
