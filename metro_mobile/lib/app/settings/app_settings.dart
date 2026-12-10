import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Ngôn ngữ người dùng chọn (lưu `shared_preferences`).
@immutable
class AppSettings {
  const AppSettings({this.locale});

  /// `null` = tiếng Việt mặc định.
  final Locale? locale;
}

final appSettingsProvider =
    AsyncNotifierProvider<AppSettingsController, AppSettings>(
      AppSettingsController.new,
    );

class AppSettingsController extends AsyncNotifier<AppSettings> {
  static const _localeKey = 'locale';

  @override
  Future<AppSettings> build() async {
    final prefs = await SharedPreferences.getInstance();
    final code = prefs.getString(_localeKey);
    return AppSettings(locale: code == null ? null : Locale(code));
  }

  Future<void> setLocale(Locale locale) async {
    state = AsyncData(AppSettings(locale: locale));
    await (await SharedPreferences.getInstance()).setString(
      _localeKey,
      locale.languageCode,
    );
  }
}
