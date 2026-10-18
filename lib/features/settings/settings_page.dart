import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../core/di/injection_container.dart';
import '../../core/services/messaging_service.dart';
import '../../l10n/l10n.dart';
import '../../shared/theme/app_colors.dart';
import '../auth/presentation/bloc/auth_bloc.dart';
import 'app_lock_cubit.dart';
import 'locale_cubit.dart';
import 'theme_cubit.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final current = Localizations.localeOf(context).languageCode;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsTitle)),
      body: ListView(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
            child: Text(
              l10n.appLanguage,
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
          RadioGroup<String>(
            groupValue: current,
            onChanged: (v) {
              if (v != null) context.read<LocaleCubit>().set(Locale(v));
            },
            child: const Column(
              children: [
                RadioListTile<String>(value: 'ru', title: Text('Русский')),
                RadioListTile<String>(value: 'ky', title: Text('Кыргызча')),
              ],
            ),
          ),
          const Divider(),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: Text(
              l10n.appearance,
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
          RadioGroup<ThemeMode>(
            groupValue: context.watch<ThemeCubit>().state,
            onChanged: (v) {
              if (v != null) context.read<ThemeCubit>().set(v);
            },
            child: Column(
              children: [
                RadioListTile<ThemeMode>(
                  value: ThemeMode.system,
                  title: Text(l10n.themeSystem),
                ),
                RadioListTile<ThemeMode>(
                  value: ThemeMode.light,
                  title: Text(l10n.themeLight),
                ),
                RadioListTile<ThemeMode>(
                  value: ThemeMode.dark,
                  title: Text(l10n.themeDark),
                ),
              ],
            ),
          ),
          const Divider(),
          const _NotificationsTile(),
          BlocBuilder<AppLockCubit, AppLockState>(
            bloc: sl<AppLockCubit>(),
            builder: (context, lock) {
              if (!lock.available) return const SizedBox.shrink();
              return SwitchListTile(
                secondary: const Icon(Icons.fingerprint),
                title: Text(l10n.appLockTitle),
                subtitle: Text(l10n.appLockSubtitle),
                value: lock.enabled,
                onChanged: (v) => sl<AppLockCubit>().setEnabled(
                  v,
                  reason: l10n.appLockReason,
                ),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.block),
            title: Text(l10n.blockedUsers),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push('/blocked'),
          ),
          ListTile(
            leading: const Icon(Icons.favorite_border),
            title: Text(l10n.favoriteSellers),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push('/favorites'),
          ),
          ListTile(
            leading: const Icon(Icons.help_outline),
            title: Text(l10n.helpTitle),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push('/help'),
          ),
          ListTile(
            leading: const Icon(Icons.policy_outlined),
            title: Text(l10n.rulesAndPrivacy),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push('/rules'),
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.delete_outline, color: AppColors.error),
            title: Text(
              l10n.deleteAccount,
              style: const TextStyle(color: AppColors.error),
            ),
            onTap: () => context.push('/delete-account'),
          ),
        ],
      ),
    );
  }
}

/// Shows whether push notifications are on; when off, opens the OS settings.
class _NotificationsTile extends StatelessWidget {
  const _NotificationsTile();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return FutureBuilder<AuthorizationStatus>(
      future: sl<MessagingService>().permissionStatus(),
      builder: (context, snap) {
        final on =
            snap.data == AuthorizationStatus.authorized ||
            snap.data == AuthorizationStatus.provisional;
        return ListTile(
          leading: Icon(
            on
                ? Icons.notifications_active_outlined
                : Icons.notifications_off_outlined,
          ),
          title: Text(l10n.notificationsTitle),
          subtitle: Text(on ? l10n.notifStatusOn : l10n.notifStatusOff),
          trailing: on
              ? null
              : TextButton(
                  onPressed: Geolocator.openAppSettings,
                  child: Text(l10n.openSettings),
                ),
        );
      },
    );
  }
}

class DeleteAccountPage extends StatefulWidget {
  const DeleteAccountPage({super.key});

  @override
  State<DeleteAccountPage> createState() => _DeleteAccountPageState();
}

class _DeleteAccountPageState extends State<DeleteAccountPage> {
  bool _understood = false;
  bool _busy = false;
  String? _error;

  Future<void> _delete() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await sl<FirebaseFunctions>().httpsCallable('deleteAccount').call();
      if (!mounted) return;
      // The Auth user is gone; the auth stream sends the app to login.
      context.read<AuthBloc>().add(const AuthSignOutRequested());
    } on FirebaseFunctionsException catch (e) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = e.code == 'failed-precondition'
            ? context.l10n.deleteBlockedByOrders
            : context.l10n.reportFailed;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = context.l10n.reportFailed;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.deleteAccount)),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            l10n.deleteAccountWarning,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 12),
          Text(l10n.deleteAccountWhat),
          const SizedBox(height: 16),
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            value: _understood,
            onChanged: _busy
                ? null
                : (v) => setState(() => _understood = v ?? false),
            title: Text(l10n.deleteAccountConfirm),
          ),
          if (_error != null)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Text(
                _error!,
                style: const TextStyle(color: AppColors.error),
              ),
            ),
          const SizedBox(height: 8),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.error),
            onPressed: _understood && !_busy ? _delete : null,
            child: _busy
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : Text(l10n.deleteAccount),
          ),
          const SizedBox(height: 12),
          OutlinedButton(
            onPressed: _busy ? null : () => context.pop(),
            child: Text(l10n.keepAccount),
          ),
        ],
      ),
    );
  }
}
