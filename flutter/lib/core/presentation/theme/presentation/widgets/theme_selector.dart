import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:taletime/core/presentation/theme/domain/app_theme.dart';
import 'package:taletime/core/presentation/theme/presentation/theme_cubit.dart';
import 'package:taletime/core/presentation/theme/presentation/theme_state.dart';

class ThemeSelector extends StatelessWidget {
  const ThemeSelector({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ThemeCubit, ThemeState>(
      builder: (context, state) {
        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            childAspectRatio: 1.5,
          ),
          itemCount: AppTheme.values.length,
          itemBuilder: (context, index) {
            final theme = AppTheme.values[index];
            final isSelected = state.currentTheme == theme;
            final previewTheme = ThemeCubit.buildThemeData(theme);

            return _ThemeCard(
              theme: theme,
              isSelected: isSelected,
              previewTheme: previewTheme,
              onTap: () => context.read<ThemeCubit>().setTheme(theme),
            );
          },
        );
      },
    );
  }
}

class _ThemeCard extends StatelessWidget {
  final AppTheme theme;
  final bool isSelected;
  final ThemeData previewTheme;
  final VoidCallback onTap;

  const _ThemeCard({required this.theme, required this.isSelected, required this.previewTheme, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? Theme.of(context).colorScheme.primary : Colors.grey.withValues(alpha: 0.3),
            width: isSelected ? 3 : 1,
          ),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(11),
          child: Column(
            children: [
              // Header with primary color
              Container(
                height: 40,
                color: previewTheme.colorScheme.primary,
                child: Center(
                  child: Text(
                    theme.displayName,
                    style: TextStyle(
                      color: previewTheme.colorScheme.onPrimary,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                ),
              ),
              // Body with surface color
              Expanded(
                child: Container(
                  color: previewTheme.colorScheme.surface,
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Sample text
                      Text('Sample Text', style: TextStyle(color: previewTheme.colorScheme.onSurface, fontSize: 12)),
                      const SizedBox(height: 8),
                      // Color dots
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          _ColorDot(color: previewTheme.colorScheme.primary),
                          const SizedBox(width: 8),
                          _ColorDot(color: previewTheme.colorScheme.secondary),
                          const SizedBox(width: 8),
                          _ColorDot(color: previewTheme.colorScheme.tertiary),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ColorDot extends StatelessWidget {
  final Color color;

  const _ColorDot({required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 16,
      height: 16,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.black.withValues(alpha: 0.1), width: 0.5),
      ),
    );
  }
}
