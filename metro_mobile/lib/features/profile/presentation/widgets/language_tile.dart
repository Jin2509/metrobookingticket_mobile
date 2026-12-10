import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:metro_mobile/app/settings/app_settings.dart';
import 'package:metro_mobile/design_system/design_system.dart';
import 'package:metro_mobile/l10n/gen/app_localizations.dart';

/// Một dòng đổi ngôn ngữ vi/en trong nhóm Cài đặt.
class LanguageTile extends ConsumerWidget {
  const LanguageTile({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lang =
        ref.watch(appSettingsProvider).value?.locale?.languageCode ?? 'vi';
    return ListTile(
      leading: Icon(LucideIcons.globe, color: context.colors.primary),
      title: Text(
        AppLocalizations.of(context).language,
        style: context.text.bodyLarge,
      ),
      trailing: SegmentedButton<String>(
        showSelectedIcon: false,
        segments: const [
          ButtonSegment(value: 'vi', label: Text('VI'), tooltip: 'Tiếng Việt'),
          ButtonSegment(value: 'en', label: Text('EN'), tooltip: 'English'),
        ],
        selected: {lang},
        onSelectionChanged: (v) =>
            ref.read(appSettingsProvider.notifier).setLocale(Locale(v.first)),
      ),
    );
  }
}
