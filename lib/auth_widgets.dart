import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Soft gradient + faint geometric shapes behind auth heroes.
class AuthBackdrop extends StatelessWidget {
  const AuthBackdrop({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color(0xFFE8F8F6),
                Color(0xFFF5FBFA),
                Colors.white,
              ],
              stops: [0.0, 0.45, 1.0],
            ),
          ),
        ),
        Positioned(
          top: -40,
          right: -30,
          child: _blob(140, AppColors.teal.withValues(alpha: 0.07)),
        ),
        Positioned(
          top: 120,
          left: -50,
          child: _blob(110, AppColors.teal.withValues(alpha: 0.05)),
        ),
        Positioned(
          bottom: 180,
          right: 20,
          child: Icon(Icons.add_rounded, size: 28, color: AppColors.teal.withValues(alpha: 0.12)),
        ),
        Positioned(
          top: 200,
          right: 40,
          child: Icon(Icons.add_rounded, size: 22, color: AppColors.teal.withValues(alpha: 0.10)),
        ),
        child,
      ],
    );
  }

  static Widget _blob(double size, Color color) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color,
      ),
    );
  }
}

class MediCareLogoRow extends StatelessWidget {
  const MediCareLogoRow({super.key, this.trailing});

  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const MediCareLogoBadge(),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'MediCare',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: AppColors.navy,
                      fontWeight: FontWeight.w800,
                      fontSize: 20,
                      letterSpacing: -0.3,
                    ),
              ),
              const SizedBox(height: 2),
              Text(
                'Your Health, Our Priority',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppColors.muted,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w500,
                    ),
              ),
            ],
          ),
        ),
        ?trailing,
      ],
    );
  }
}

class MediCareLogoBadge extends StatelessWidget {
  const MediCareLogoBadge({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 46,
      height: 46,
      decoration: BoxDecoration(
        color: AppColors.teal,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: AppColors.teal.withValues(alpha: 0.35),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: const Stack(
        alignment: Alignment.center,
        children: [
          Icon(Icons.favorite_rounded, color: Colors.white, size: 22),
          Positioned(
            child: Icon(Icons.add_rounded, color: Colors.white, size: 12),
          ),
        ],
      ),
    );
  }
}

/// White panel with large rounded top corners (reference UI).
class AuthFormPanel extends StatelessWidget {
  const AuthFormPanel({
    super.key,
    required this.child,
    this.contentPadding,
    this.cornerRadius = 34,
    this.elevation = 18,
    this.shadowColor,
    /// Softer layered shadow outside the card (login-style lift).
    this.elevatedShadow = false,
  });

  final Widget child;
  /// When null, uses default comfortable padding.
  final EdgeInsetsGeometry? contentPadding;
  final double cornerRadius;
  final double elevation;
  final Color? shadowColor;
  final bool elevatedShadow;

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.paddingOf(context).bottom;
    final radius = BorderRadius.vertical(top: Radius.circular(cornerRadius));
    final pad = contentPadding ?? EdgeInsets.fromLTRB(22, 26, 22, 20 + bottom);
    final cardShadow = shadowColor ?? Colors.black.withValues(alpha: 0.12);

    final panel = Material(
      color: Colors.white,
      elevation: elevatedShadow ? 0 : elevation,
      shadowColor: cardShadow,
      surfaceTintColor: Colors.transparent,
      borderRadius: radius,
      clipBehavior: Clip.antiAlias,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: radius,
          border: Border(
            top: BorderSide(color: AppColors.divider.withValues(alpha: 0.6)),
          ),
        ),
        child: Padding(
          padding: pad,
          child: child,
        ),
      ),
    );

    if (!elevatedShadow) return panel;

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: radius,
        color: Colors.transparent,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.11),
            blurRadius: 34,
            offset: const Offset(0, 16),
            spreadRadius: -10,
          ),
          BoxShadow(
            color: AppColors.teal.withValues(alpha: 0.09),
            blurRadius: 48,
            offset: const Offset(0, 22),
            spreadRadius: -18,
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: panel,
      ),
    );
  }
}

class AuthTextField extends StatelessWidget {
  const AuthTextField({
    super.key,
    required this.controller,
    required this.hint,
    required this.icon,
    this.label,
    this.prefixIconColor,
    this.dense = false,
    this.large = false,
    this.keyboardType,
    this.obscureText = false,
    this.suffix,
  });

  final TextEditingController controller;
  final String hint;
  final IconData icon;
  /// Shown above the field (e.g. "Email Address") when set.
  final String? label;
  /// Defaults to teal when null.
  final Color? prefixIconColor;
  /// Tighter label/field spacing and field height.
  final bool dense;
  /// Larger type, padding, and corners (e.g. login).
  final bool large;
  final TextInputType? keyboardType;
  final bool obscureText;
  final Widget? suffix;

  @override
  Widget build(BuildContext context) {
    final prefixColor = prefixIconColor ?? AppColors.teal.withValues(alpha: 0.85);
    final fieldFont = large ? 16.0 : 14.0;
    final hintFont = large ? 15.0 : 14.0;
    final iconSize = large ? 24.0 : (dense ? 21.0 : 22.0);
    final verticalPad = large ? 18.0 : (dense ? 13.0 : 16.0);
    final horizontalPad = large ? 10.0 : 6.0;
    final radius = large ? 16.0 : 14.0;
    final borderWidth = large ? 1.25 : 1.2;

    final field = TextField(
      controller: controller,
      keyboardType: keyboardType,
      obscureText: obscureText,
      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: AppColors.navy,
            fontWeight: FontWeight.w600,
            fontSize: fieldFont,
          ),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: AppColors.muted.withValues(alpha: 0.75),
              fontWeight: FontWeight.w500,
              fontSize: hintFont,
            ),
        prefixIcon: Icon(icon, color: prefixColor, size: iconSize),
        suffixIcon: suffix,
        filled: true,
        fillColor: Colors.white,
        contentPadding: EdgeInsets.symmetric(horizontal: horizontalPad, vertical: verticalPad),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radius),
          borderSide: BorderSide(color: AppColors.fieldBorder, width: borderWidth),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radius),
          borderSide: BorderSide(color: AppColors.teal, width: large ? 1.55 : 1.4),
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radius),
          borderSide: BorderSide(color: AppColors.fieldBorder, width: borderWidth),
        ),
      ),
    );

    if (label == null) return field;

    final labelSize = large ? 15.0 : (dense ? 13.0 : 13.5);
    final labelGap = large ? 10.0 : (dense ? 6.0 : 8.0);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label!,
          style: Theme.of(context).textTheme.titleSmall?.copyWith(
                color: AppColors.navy,
                fontWeight: FontWeight.w800,
                fontSize: labelSize,
                letterSpacing: large ? -0.15 : -0.1,
              ),
        ),
        SizedBox(height: labelGap),
        field,
      ],
    );
  }
}

class AuthPrimaryButton extends StatelessWidget {
  const AuthPrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.height = 52,
    this.fontSize = 15,
    this.cornerRadius = 14,
    this.iconSize = 18,
  });

  final String label;
  final VoidCallback? onPressed;
  final double height;
  final double fontSize;
  final double cornerRadius;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: height,
      child: FilledButton(
        onPressed: onPressed,
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.teal,
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(cornerRadius)),
          textStyle: TextStyle(fontWeight: FontWeight.w800, fontSize: fontSize, letterSpacing: 0.2),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(label),
            SizedBox(width: fontSize >= 16 ? 10 : 8),
            Container(
              padding: EdgeInsets.all(fontSize >= 16 ? 5 : 4),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(Icons.arrow_forward_rounded, size: iconSize),
            ),
          ],
        ),
      ),
    );
  }
}

class AuthOrDivider extends StatelessWidget {
  const AuthOrDivider({super.key, this.label = 'or continue with'});

  final String label;

  @override
  Widget build(BuildContext context) {
    final line = Expanded(
      child: Container(height: 1, color: AppColors.divider),
    );
    return Row(
      children: [
        line,
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: Text(
            label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: AppColors.muted,
                  fontWeight: FontWeight.w600,
                  fontSize: 12,
                ),
          ),
        ),
        line,
      ],
    );
  }
}
