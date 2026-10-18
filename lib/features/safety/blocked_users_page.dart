import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../l10n/l10n.dart';
import 'blocked_cubit.dart';
import 'safety_service.dart';
import '../../shared/theme/theme_context.dart';

class BlockedUsersPage extends StatelessWidget {
  const BlockedUsersPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.blockedUsers)),
      body: BlocBuilder<BlockedCubit, List<BlockedUser>>(
        builder: (context, blocked) {
          if (blocked.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  l10n.noBlockedUsers,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: context.cs.onSurfaceVariant),
                ),
              ),
            );
          }
          return ListView.separated(
            itemCount: blocked.length,
            separatorBuilder: (_, _) => const Divider(height: 1),
            itemBuilder: (context, i) {
              final b = blocked[i];
              return ListTile(
                leading: const Icon(Icons.block),
                title: Text(b.name.isEmpty ? l10n.neighbour : b.name),
                subtitle: b.since == null
                    ? null
                    : Text(
                        l10n.blockedSince(
                          MaterialLocalizations.of(
                            context,
                          ).formatMediumDate(b.since!),
                        ),
                      ),
                trailing: TextButton(
                  onPressed: () => context.read<BlockedCubit>().unblock(b.id),
                  child: Text(l10n.unblock),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
