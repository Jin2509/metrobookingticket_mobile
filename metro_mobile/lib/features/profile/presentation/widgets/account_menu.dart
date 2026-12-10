import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:metro_mobile/design_system/design_system.dart';
import 'package:metro_mobile/features/profile/presentation/widgets/account_menu_items.dart';
import 'package:metro_mobile/features/profile/presentation/widgets/language_tile.dart';
import 'package:metro_mobile/l10n/gen/app_localizations.dart';

/// Mục tài khoản chia theo nhóm, mỗi nhóm một thẻ.
class AccountMenu extends StatelessWidget {
  const AccountMenu({required this.items, super.key});

  final List<AccountMenuItem> items;

  void _soon(BuildContext context, AccountMenuItem item) {
    MascotToast.of(context)(
      AppLocalizations.of(context).comingSoon(item.label),
    );
  }

  @override
  Widget build(BuildContext context) {
    final m = context.metro;
    final sections = <String, List<AccountMenuItem>>{};
    for (final item in items) {
      sections.putIfAbsent(item.section, () => []).add(item);
    }
    // Nhóm Cài đặt luôn có (kèm ngôn ngữ), kể cả khi vai trò không có mục nào.
    final settings = AppLocalizations.of(context).settingsTitle;
    sections.putIfAbsent(settings, () => []);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, section) in sections.entries.indexed) ...[
          if (i > 0) MetroSpacing.gapMd,
          MetroSectionHeader(title: section.key),
          MetroSpacing.gapXs,
          MetroCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                for (final item in section.value)
                  ListTile(
                    leading: Icon(item.icon, color: context.colors.primary),
                    title: Text(item.label, style: context.text.bodyLarge),
                    trailing: Icon(
                      LucideIcons.chevronRight,
                      color: m.mutedForeground,
                    ),
                    onTap: () => item.route == null
                        ? _soon(context, item)
                        : context.push(item.route!),
                  ),
                if (section.key == settings) const LanguageTile(),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
