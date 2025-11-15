import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:taletime/core/presentation/theme/domain/app_theme.dart';

class ThemeState extends Equatable {
  final AppTheme currentTheme;
  final ThemeData themeData;

  const ThemeState({required this.currentTheme, required this.themeData});

  @override
  List<Object?> get props => [currentTheme, themeData];
}
