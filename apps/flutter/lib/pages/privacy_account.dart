import 'package:saathi/release_features.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:url_launcher/url_launcher.dart';
import '../services/account_storage.dart';
import '../services/auth_service.dart';
import '../services/backend_client.dart';
import '../services/privacy_service.dart';
import '../themes/app_theme.dart';

Future<bool> reviewDataConsent(BuildContext context, {required bool ai}) async {
  if (BackendClient.baseUrl.isEmpty) {
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
      content: Text(
          'This build has no server connected. Community and Panda Chat are unavailable.'),
    ));
    return false;
  }
  final service = PrivacyService();
  try {
    final account = await service.account();
    final consent = account['consent'];
    if (consent is Map &&
        consent['version'] == PrivacyService.version &&
        consent['terms'] == true &&
        (!ai || consent['ai'] == true)) return true;
    if (!context.mounted) return false;
    final accepted = await showDialog<bool>(
        context: context,
        builder: (dialog) => AlertDialog(
              title:
                  Text(ai ? 'Before you chat with Panda' : 'Community terms'),
              content: SingleChildScrollView(
                  child: Text(ai &&
                          const bool.fromEnvironment('LOCAL_SIMULATOR_MODE')
                      ? 'Local test only. Messages are saved in the local emulator. Panda replies are simulated. Use fictional details.'
                      : ai
                          ? 'Panda is an AI wellbeing companion, not a therapist or emergency service. Responses may be inaccurate. Your messages are sent through Saathi’s server to Google Gemini and saved with the replies in your account. Do not include identifying or sensitive information. You can report responses, withdraw AI consent, or delete your account in Privacy & account. Read the privacy policy before choosing Agree.'
                          : 'Posts and comments are visible to signed-in users after moderator approval. Do not share private information. Harassment, hate, exploitation, threats, self-harm instructions, spam, and illegal content are prohibited. Report content and users, and block users from Post Details. Reports are not an emergency response channel. Read the community terms before choosing Agree.')),
              actions: [
                TextButton(
                    onPressed: () => launchUrl(
                        Uri.parse(
                            '${BackendClient.baseUrl}/${ai ? 'privacy' : 'terms'}'),
                        mode: LaunchMode.externalApplication),
                    child: Text(ai ? 'Privacy policy' : 'Read terms')),
                TextButton(
                    onPressed: () => Navigator.pop(dialog, false),
                    child: const Text('Not now')),
                FilledButton(
                    onPressed: () => Navigator.pop(dialog, true),
                    child: const Text('Agree'))
              ],
            ));
    if (accepted != true) return false;
    await service.consent(ai: ai || (consent is Map && consent['ai'] == true));
    return true;
  } catch (_) {
    if (context.mounted)
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text(
              'Could not verify your privacy choices. Please try again.')));
    return false;
  }
}

class PrivacyAccountPage extends StatefulWidget {
  const PrivacyAccountPage({super.key});
  @override
  State<PrivacyAccountPage> createState() => _PrivacyAccountPageState();
}

class _PrivacyAccountPageState extends State<PrivacyAccountPage> {
  bool busy = false;
  String? message;
  Future<void> _run(Future<void> Function() action) async {
    setState(() {
      busy = true;
      message = null;
    });
    try {
      await action();
    } catch (_) {
      if (mounted)
        setState(() => message =
            'The operation did not complete. Please try again. Your account was not confirmed deleted.');
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<bool> _reauthenticate(User user) async {
    if (user.providerData.any((p) => p.providerId == 'google.com')) {
      final google = await GoogleSignIn().signIn();
      if (google == null) return false;
      final tokens = await google.authentication;
      await user.reauthenticateWithCredential(GoogleAuthProvider.credential(
          accessToken: tokens.accessToken, idToken: tokens.idToken));
    } else {
      final controller = TextEditingController();
      final password = await showDialog<String>(
          context: context,
          builder: (dialog) => AlertDialog(
                  title: const Text('Confirm it’s you'),
                  content: TextField(
                      controller: controller,
                      obscureText: true,
                      autofocus: true,
                      decoration:
                          const InputDecoration(labelText: 'Current password')),
                  actions: [
                    TextButton(
                        onPressed: () => Navigator.pop(dialog),
                        child: const Text('Cancel')),
                    TextButton(
                        onPressed: () => Navigator.pop(dialog, controller.text),
                        child: const Text('Continue'))
                  ]));
      // Let the dialog finish its route transition before releasing its controller.
      Future<void>.delayed(const Duration(seconds: 1), controller.dispose);
      if (password == null || user.email == null) return false;
      await user.reauthenticateWithCredential(
          EmailAuthProvider.credential(email: user.email!, password: password));
    }
    await user.getIdToken(true);
    return true;
  }

  Future<void> _delete() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    final confirmed = await showDialog<bool>(
        context: context,
        builder: (dialog) => AlertDialog(
                title: const Text('Delete account and data?'),
                content: const Text(
                    'This permanently removes your sign-in account and associated server data. Local journals and buddy details on this device will be erased after server deletion succeeds. Clear app storage on your other devices. This cannot be undone.'),
                actions: [
                  TextButton(
                      onPressed: () => Navigator.pop(dialog, false),
                      child: const Text('Cancel')),
                  TextButton(
                      onPressed: () => Navigator.pop(dialog, true),
                      child: const Text('Delete account'))
                ]));
    if (confirmed != true) return;
    await _run(() async {
      if (!await _reauthenticate(user)) return;
      await PrivacyService().deleteAccount();
      bool localErased = true;
      try {
        await AccountStorage(user.uid).deletePersonalData();
      } catch (_) {
        localErased = false;
      }
      try {
        await AuthService().signOut();
      } finally {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
              content: Text(localErased
                  ? 'Your account and data were deleted.'
                  : 'Server account deleted. Clear this app’s storage to finish removing local data.')));
          Navigator.of(context).popUntil((route) => route.isFirst);
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) => Scaffold(
      appBar: AppTheme.standardAppBar('Privacy & account'),
      body: ListView(padding: const EdgeInsets.all(24), children: [
        const Text('Your data, your choices',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
        const SizedBox(height: 16),
        const Text(enableChatAndCommunity
            ? 'Journals, buddy details and assessment answers stay on your device in this version. Optional AI chat sends messages to Google Gemini through Saathi’s API. Community contributions are shared with signed-in users after moderation. Saathi is not a healthcare or emergency service.'
            : 'Journals, buddy details and assessment answers stay on your device. Saathi is not a healthcare or emergency service.'),
        ListTile(
            title: const Text('Privacy policy'),
            trailing: const Icon(Icons.open_in_new),
            onTap: () async {
              if (!await launchUrl(
                      Uri.parse('${BackendClient.baseUrl}/privacy'),
                      mode: LaunchMode.externalApplication) &&
                  mounted)
                setState(() => message = 'Could not open the privacy policy.');
            }),
        if (enableChatAndCommunity) ...[
          ListTile(
              title: const Text('Community terms'),
              onTap: () => launchUrl(
                  Uri.parse('${BackendClient.baseUrl}/terms'),
                  mode: LaunchMode.externalApplication)),
          ListTile(
              title: const Text('Withdraw AI consent'),
              subtitle: const Text(
                  'Stops future AI messages. Existing history remains until account deletion.'),
              onTap: busy
                  ? null
                  : () => _run(() async {
                        await PrivacyService().consent(ai: false);
                        if (mounted)
                          setState(() => message = 'AI consent withdrawn.');
                      })),
          const Divider(),
          const Text('Blocked community users'),
          FutureBuilder<Map<String, dynamic>>(
              future: PrivacyService().account(),
              builder: (context, snapshot) {
                final blocked = snapshot.data?['blocked'] as List? ?? [];
                return Column(
                    children: blocked
                        .map((uid) => ListTile(
                            title: const Text('Blocked community user'),
                            subtitle: Text(uid.toString()),
                            trailing: TextButton(
                                onPressed: busy
                                    ? null
                                    : () => _run(() async {
                                          await PrivacyService().block(
                                              uid.toString(),
                                              blocked: false);
                                          if (mounted) setState(() {});
                                        }),
                                child: const Text('Unblock'))))
                        .toList());
              }),
        ],
        const Divider(),
        FilledButton(
            onPressed: busy ? null : _delete,
            child: const Text('Delete account and data')),
        if (busy)
          const Padding(
              padding: EdgeInsets.all(16),
              child: Center(child: CircularProgressIndicator())),
        if (message != null)
          Padding(
              padding: const EdgeInsets.all(12),
              child: Text(message!, semanticsLabel: message)),
      ]));
}
