import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:taletime/core/theme/app_colors.dart';
import 'package:taletime/core/theme/app_spacing.dart';
import 'package:taletime/routing/app_routes.dart';

/// Main menu screen - the hub for TaleTime navigation
/// Provides access to Create Story, Saved Stories, and Settings
class MainMenuScreen extends StatelessWidget {
  const MainMenuScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<AgeGroupColors>();

    if (colors == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      backgroundColor: colors.background,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // TaleTime Logo/Title
                _buildTitle(context, colors),

                const SizedBox(height: AppSpacing.xl * 2),

                // Create New Story Button
                _MenuButton(
                  icon: Icons.auto_stories,
                  label: 'Create New Story',
                  onTap: () => context.pushNamed(AppRoutes.setupCharacter),
                  colors: colors,
                  gradient: LinearGradient(
                    colors: [colors.primary, colors.primaryVariant],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),

                const SizedBox(height: AppSpacing.lg),

                // Saved Stories Button
                _MenuButton(
                  icon: Icons.collections_bookmark,
                  label: 'Saved Stories',
                  onTap: () => context.pushNamed(AppRoutes.savedStories),
                  colors: colors,
                  gradient: LinearGradient(
                    colors: [colors.secondary, colors.secondaryVariant],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),

                const SizedBox(height: AppSpacing.lg),

                // Settings Button
                _MenuButton(
                  icon: Icons.settings,
                  label: 'Settings',
                  onTap: () => context.pushNamed(AppRoutes.settings),
                  colors: colors,
                  gradient: LinearGradient(
                    colors: [colors.accent, colors.accent.withOpacity(0.7)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTitle(BuildContext context, AgeGroupColors colors) {
    final textTheme = Theme.of(context).textTheme;

    return Column(
      children: [
        // App icon/mascot could go here
        Icon(
          Icons.book,
          size: 80,
          color: colors.primary,
        ),
        const SizedBox(height: AppSpacing.md),
        Text(
          'TaleTime',
          style: textTheme.displayLarge?.copyWith(
            color: colors.onBackground,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          'Create Your Adventure',
          style: textTheme.bodyLarge?.copyWith(
            color: colors.onBackground.withOpacity(0.7),
          ),
        ),
      ],
    );
  }
}

/// Animated menu button widget with age-appropriate styling
class _MenuButton extends StatefulWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final AgeGroupColors colors;
  final Gradient gradient;

  const _MenuButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    required this.colors,
    required this.gradient,
  });

  @override
  State<_MenuButton> createState() => _MenuButtonState();
}

class _MenuButtonState extends State<_MenuButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  late Animation<double> _elevationAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 150),
      vsync: this,
    );

    _scaleAnimation = Tween<double>(
      begin: 1.0,
      end: 0.95,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOut,
    ));

    _elevationAnimation = Tween<double>(
      begin: 8.0,
      end: 2.0,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOut,
    ));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _handleTapDown(TapDownDetails details) {
    _controller.forward();
  }

  void _handleTapUp(TapUpDetails details) {
    _controller.reverse();
  }

  void _handleTapCancel() {
    _controller.reverse();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return GestureDetector(
      onTapDown: _handleTapDown,
      onTapUp: _handleTapUp,
      onTapCancel: _handleTapCancel,
      onTap: widget.onTap,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          return Transform.scale(
            scale: _scaleAnimation.value,
            child: Container(
              width: double.infinity,
              height: 80,
              decoration: BoxDecoration(
                gradient: widget.gradient,
                borderRadius: BorderRadius.circular(AppSpacing.lg),
                boxShadow: [
                  BoxShadow(
                    color: widget.colors.shadow.withOpacity(0.3),
                    blurRadius: _elevationAnimation.value * 2,
                    offset: Offset(0, _elevationAnimation.value),
                  ),
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    widget.icon,
                    size: 32,
                    color: widget.colors.onPrimary,
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Text(
                    widget.label,
                    style: textTheme.headlineSmall?.copyWith(
                      color: widget.colors.onPrimary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
