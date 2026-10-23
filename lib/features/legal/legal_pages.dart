import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/constants/app_constants.dart';
import '../../core/constants/firestore_paths.dart';
import '../../core/services/analytics_service.dart';
import '../../l10n/l10n.dart';
import '../../shared/widgets/app_primary_button.dart';
import 'legal_texts.dart';

class RulesPage extends StatelessWidget {
  const RulesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final lang = Localizations.localeOf(context).languageCode;
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Text(l10n.rulesAndPrivacy),
          bottom: TabBar(
            tabs: [
              Tab(text: l10n.rulesTab),
              Tab(text: l10n.privacyTab),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _TextScroll(LegalTexts.rulesFor(lang)),
            _TextScroll(LegalTexts.privacyFor(lang)),
          ],
        ),
      ),
    );
  }
}

class _TextScroll extends StatelessWidget {
  final String text;
  const _TextScroll(this.text);

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    padding: const EdgeInsets.all(20),
    child: Text(text.trim(), style: const TextStyle(height: 1.5)),
  );
}

class HelpPage extends StatelessWidget {
  const HelpPage({super.key});

  Future<void> _open(String url) async {
    try {
      await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.helpTitle)),
      body: ListView(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(l10n.helpIntro),
          ),
          ListTile(
            leading: const Icon(Icons.email_outlined),
            title: const Text(AppConstants.supportEmail),
            onTap: () => _open('mailto:${AppConstants.supportEmail}'),
          ),
          ListTile(
            leading: const Icon(Icons.phone_outlined),
            title: const Text(AppConstants.supportPhone),
            onTap: () => _open('tel:${AppConstants.supportPhone}'),
          ),
          ListTile(
            leading: const Icon(Icons.send_outlined),
            title: const Text(AppConstants.supportTelegram),
            onTap: () => _open(AppConstants.supportTelegramUrl),
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.policy_outlined),
            title: Text(l10n.rulesAndPrivacy),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push('/rules'),
          ),
        ],
      ),
    );
  }
}

/// Shown once after the first sign-in. Cannot be dismissed without accepting.
class ConsentPage extends StatefulWidget {
  final String userId;
  const ConsentPage({super.key, required this.userId});

  static String prefsKey(String uid) => 'consent_v1_$uid';

  static Future<bool> isAccepted(String uid) async {
    try {
      return (await SharedPreferences.getInstance()).getBool(prefsKey(uid)) ??
          false;
    } catch (_) {
      return false;
    }
  }

  @override
  State<ConsentPage> createState() => _ConsentPageState();
}

class _ConsentPageState extends State<ConsentPage> {
  bool _agree = false;
  bool _busy = false;

  Future<void> _accept() async {
    setState(() => _busy = true);
    try {
      (await SharedPreferences.getInstance()).setBool(
        ConsentPage.prefsKey(widget.userId),
        true,
      );
      await FirebaseFirestore.instance
          .collection(FirestorePaths.users)
          .doc(widget.userId)
          .set({
            'consentAcceptedAt': FieldValue.serverTimestamp(),
          }, SetOptions(merge: true))
          .timeout(const Duration(seconds: 5));
    } catch (_) {
      // The local flag is enough to continue; the server record is retried
      // implicitly the next time the profile is saved.
    }
    Analytics.event(AnalyticsEvents.consentAccepted);
    // From here on events are linked to this user.
    Analytics.identify(widget.userId);
    if (mounted) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return PopScope(
      canPop: false,
      child: Scaffold(
        appBar: AppBar(
          title: Text(l10n.consentTitle),
          automaticallyImplyLeading: false,
        ),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(l10n.consentIntro),
                const SizedBox(height: 12),
                TextButton(
                  onPressed: () => context.push('/rules'),
                  child: Text(l10n.rulesAndPrivacy),
                ),
                const Spacer(),
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  controlAffinity: ListTileControlAffinity.leading,
                  value: _agree,
                  onChanged: (v) => setState(() => _agree = v ?? false),
                  title: Text(l10n.consentAgree),
                ),
                AppPrimaryButton(
                  label: l10n.consentContinue,
                  isLoading: _busy,
                  onPressed: _agree && !_busy ? _accept : null,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
