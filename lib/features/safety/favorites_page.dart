import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../l10n/l10n.dart';
import '../../shared/theme/app_colors.dart';
import 'favorites_cubit.dart';
import '../../shared/theme/theme_context.dart';

class FavoritesPage extends StatelessWidget {
  const FavoritesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.favoriteSellers)),
      body: BlocBuilder<FavoritesCubit, List<FavoriteSeller>>(
        builder: (context, items) {
          if (items.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  l10n.noFavorites,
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
                leading: const Icon(Icons.favorite, color: AppColors.error),
                title: Text(f.name.isEmpty ? l10n.neighbourhoodCook : f.name),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.push('/seller/${f.id}'),
              );
            },
          );
        },
      ),
    );
  }
}
