import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../../../domain/entities/enums.dart';

class SettingsState extends Equatable {
  final ThemePreference theme;
  const SettingsState({this.theme = ThemePreference.system});
  @override
  List<Object?> get props => [theme];
}

class SettingsCubit extends Cubit<SettingsState> {
  static const _boxName = 'settings';
  static const _themeKey = 'theme';

  SettingsCubit() : super(const SettingsState()) {
    _load();
  }

  Future<void> _load() async {
    final box = await Hive.openBox(_boxName);
    final index = box.get(_themeKey, defaultValue: ThemePreference.system.index) as int;
    emit(SettingsState(theme: ThemePreference.values[index]));
  }

  Future<void> setTheme(ThemePreference theme) async {
    final box = await Hive.openBox(_boxName);
    await box.put(_themeKey, theme.index);
    emit(SettingsState(theme: theme));
  }
}
