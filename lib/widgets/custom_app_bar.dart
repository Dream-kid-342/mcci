import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Custom AppBar widget implementing Contemporary Sacred Minimalism design
/// Provides clean, reverent header design optimized for religious mobile applications
class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  /// The title to display in the app bar
  final String title;

  /// Whether to show the back button (defaults to true when there's a previous route)
  final bool showBackButton;

  /// Custom leading widget (overrides back button if provided)
  final Widget? leading;

  /// List of action widgets to display on the right side
  final List<Widget>? actions;

  /// Whether to show elevation shadow
  final bool showElevation;

  /// Custom background color (defaults to theme background)
  final Color? backgroundColor;

  /// Custom text color (defaults to theme text color)
  final Color? textColor;

  /// Whether to center the title
  final bool centerTitle;

  /// Custom bottom widget (like TabBar)
  final PreferredSizeWidget? bottom;

  const CustomAppBar({
    super.key,
    required this.title,
    this.showBackButton = true,
    this.leading,
    this.actions,
    this.showElevation = false,
    this.backgroundColor,
    this.textColor,
    this.centerTitle = true,
    this.bottom,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final canPop = Navigator.of(context).canPop();

    return AppBar(
      title: Text(
        title,
        style: GoogleFonts.inter(
          fontSize: 20,
          fontWeight: FontWeight.w600,
          color: textColor ?? theme.colorScheme.onSurface,
          letterSpacing: -0.2,
        ),
      ),
      centerTitle: centerTitle,
      backgroundColor: backgroundColor ?? theme.colorScheme.surface,
      foregroundColor: textColor ?? theme.colorScheme.onSurface,
      elevation: showElevation ? 1 : 0,
      scrolledUnderElevation: showElevation ? 2 : 0,
      surfaceTintColor: Colors.transparent,
      leading: leading ??
          (canPop && showBackButton ? _buildBackButton(context) : null),
      actions: actions,
      bottom: bottom,
      iconTheme: IconThemeData(
        color: textColor ?? theme.colorScheme.onSurface,
        size: 24,
      ),
      actionsIconTheme: IconThemeData(
        color: textColor ?? theme.colorScheme.onSurface,
        size: 24,
      ),
    );
  }

  Widget _buildBackButton(BuildContext context) {
    return IconButton(
      onPressed: () => Navigator.of(context).pop(),
      icon: const Icon(Icons.arrow_back_ios_new_rounded),
      tooltip: 'Back',
      splashRadius: 20,
    );
  }

  @override
  Size get preferredSize => Size.fromHeight(
        kToolbarHeight + (bottom?.preferredSize.height ?? 0.0),
      );

  /// Factory constructor for home screen app bar with profile navigation
  factory CustomAppBar.home({
    Key? key,
    required String title,
    List<Widget>? additionalActions,
  }) {
    return CustomAppBar(
      key: key,
      title: title,
      showBackButton: false,
      actions: [
        Builder(
          builder: (context) => IconButton(
            onPressed: () => Navigator.pushNamed(context, '/profile-screen'),
            icon: const Icon(Icons.person_outline_rounded),
            tooltip: 'Profile',
            splashRadius: 20,
          ),
        ),
        if (additionalActions != null) ...additionalActions,
      ],
    );
  }

  /// Factory constructor for livestream app bar with minimal design
  factory CustomAppBar.livestream({
    Key? key,
    required String title,
    VoidCallback? onSharePressed,
  }) {
    return CustomAppBar(
      key: key,
      title: title,
      backgroundColor: Colors.black.withValues(alpha: 0.7),
      textColor: Colors.white,
      actions: [
        if (onSharePressed != null)
          Builder(
            builder: (context) => IconButton(
              onPressed: onSharePressed,
              icon: const Icon(Icons.share_outlined),
              tooltip: 'Share',
              splashRadius: 20,
            ),
          ),
        Builder(
          builder: (context) => IconButton(
            onPressed: () => Navigator.pushNamed(context, '/profile-screen'),
            icon: const Icon(Icons.person_outline_rounded),
            tooltip: 'Profile',
            splashRadius: 20,
          ),
        ),
      ],
    );
  }

  /// Factory constructor for admin dashboard with admin-specific actions
  factory CustomAppBar.admin({
    Key? key,
    required String title,
    VoidCallback? onNotificationPressed,
  }) {
    return CustomAppBar(
      key: key,
      title: title,
      showBackButton: false,
      showElevation: true,
      actions: [
        if (onNotificationPressed != null)
          Builder(
            builder: (context) => IconButton(
              onPressed: onNotificationPressed,
              icon: const Icon(Icons.notifications_outlined),
              tooltip: 'Notifications',
              splashRadius: 20,
            ),
          ),
        Builder(
          builder: (context) => IconButton(
            onPressed: () => Navigator.pushNamed(context, '/profile-screen'),
            icon: const Icon(Icons.admin_panel_settings_outlined),
            tooltip: 'Admin Profile',
            splashRadius: 20,
          ),
        ),
      ],
    );
  }

  /// Factory constructor for authentication screens (login/registration)
  factory CustomAppBar.auth({
    Key? key,
    required String title,
    bool showBackButton = true,
  }) {
    return CustomAppBar(
      key: key,
      title: title,
      showBackButton: showBackButton,
      centerTitle: true,
    );
  }
}
