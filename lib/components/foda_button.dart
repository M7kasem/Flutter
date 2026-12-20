import 'package:flutter/material.dart';
import 'package:foda/themes/app_theme.dart';

enum ButtonState { idle, loading, disabled }

class FodaButton extends StatelessWidget {
  final String title;
  final TextStyle? titleStyle;
  final ButtonState state;
  final Widget? leadingIcon;
  final List<Color>? gradient;
  final VoidCallback? onTap;
  final bool outline;

  const FodaButton({
    super.key,
    required this.title,
    this.titleStyle,
    this.state = ButtonState.idle,
    this.leadingIcon,
    this.gradient,
    required this.onTap,
    this.outline = false,
  });

  @override
  Widget build(BuildContext context) {
    final colors = gradient ?? [AppTheme.red, AppTheme.darkBlue];
    final isDisabled = state == ButtonState.disabled || onTap == null;

    return InkWell(
      borderRadius: BorderRadius.circular(99),
      onTap: isDisabled || state == ButtonState.loading ? null : onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppTheme.cardPadding * 1.5,
          vertical: AppTheme.elementSpacing,
        ),
        height: AppTheme.buttonHeight,
        decoration: BoxDecoration(
          color: colors.length < 2 ? colors.first : null,
          borderRadius: BorderRadius.circular(99),
          border: outline ? Border.all(color: AppTheme.grey) : null,
          gradient: colors.length > 1
              ? LinearGradient(
                  colors: isDisabled
                      ? [AppTheme.grey, AppTheme.darkBlueLight]
                      : colors,
                )
              : null,
        ),
        child: state == ButtonState.loading
            ? const Center(
                child: SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.5,
                    valueColor: AlwaysStoppedAnimation(AppTheme.white),
                  ),
                ),
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (leadingIcon != null)
                    Padding(
                      padding: const EdgeInsets.only(
                        right: AppTheme.elementSpacing,
                      ),
                      child: leadingIcon,
                    ),
                  Text(
                    title,
                    style: titleStyle ?? Theme.of(context).textTheme.titleMedium,
                  ),
                ],
              ),
      ),
    );
  }
}
