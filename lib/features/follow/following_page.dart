import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../l10n/l10n.dart';
import '../../shared/theme/theme_context.dart';
import 'follow_cubit.dart';

class FollowingPage extends StatelessWidget {
  const FollowingPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.followingTitle)),
      body: BlocBuilder<FollowCubit, List<FollowedSeller>>(
        builder: (context, items) {
          if (items.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  l10n.noFollowing,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: context.cs.onSurfaceVariant),
                ),
              ),
            );
          }
          return ListView.separated(
            itemCount: items.length,
            separatorBuilder: (_, _) => const Divider(height: 1),
            itemBuilder: (context, i) {
              final f = items[i];
              return ListTile(
                leading: const Icon(Icons.person_outline),
                title: Text(f.name.isEmpty ? l10n.neighbourhoodCook : f.name),
                trailing: TextButton(
                  onPressed: () =>
                      context.read<FollowCubit>().toggle(f.id, f.name),
                  child: Text(l10n.unfollow),
                ),
                onTap: () => context.push('/seller/${f.id}'),
              );
            },
          );
        },
      ),
    );
  }
}
