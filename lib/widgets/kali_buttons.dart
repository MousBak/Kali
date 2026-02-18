import 'package:flutter/material.dart';
import 'package:kali_app/core/constants/app_dimensions.dart';
import 'package:kali_app/core/theme/kali_theme.dart';

class KaliPrimaryButton extends StatelessWidget {
  final String text;
  final VoidCallback onPressed;
  final bool isLoading;

  const KaliPrimaryButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: AppDimensions.buttonHeight,
      width: double.infinity,
      child: ElevatedButton(
        onPressed: isLoading ? null : onPressed,
        style: Theme.of(context).elevatedButtonTheme.style,
        child: isLoading
            ? const SizedBox(
                height: 20,
                width: 20,
                child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
              )
            : Text(text),
      ),
    );
  }
}

class KaliSecondaryButton extends StatelessWidget {
  final String text;
  final VoidCallback onPressed;

  const KaliSecondaryButton({
    super.key,
    required this.text,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    // Determine strict color mode for styling
    final isDark = theme.brightness == Brightness.dark;
    
    return SizedBox(
      height: AppDimensions.buttonHeight,
      width: double.infinity,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          side: BorderSide(color: theme.colorScheme.primary, width: 1.5),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadii.m)),
          foregroundColor: theme.colorScheme.primary,
          textStyle: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
        ),
        child: Text(text),
      ),
    );
  }
}

class KaliGhostButton extends StatelessWidget {
  final String text;
  final VoidCallback onPressed;
  final Color? color;

  const KaliGhostButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        foregroundColor: color ?? Theme.of(context).colorScheme.onSurface,
        textStyle: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
      ),
      child: Text(text),
    );
  }
}
