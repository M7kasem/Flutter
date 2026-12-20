import 'package:flutter/material.dart';
import 'package:foda/components/amaoba_paint.dart';
import 'package:foda/components/app_scaffold.dart';
import 'package:foda/components/foda_button.dart';
import 'package:foda/components/oval_paint.dart';
import 'package:foda/constant/image_path.dart';
import 'package:foda/models/user.dart';
import 'package:foda/repositories/food_repository.dart';
import 'package:foda/themes/app_theme.dart';
import 'package:foda/views/food_catalog_screen.dart';

/// Entry screen featuring FODA branding, local form validation, and setState().
class WelcomeScreen extends StatefulWidget {
  final FoodRepository foodRepository;

  const WelcomeScreen({
    super.key,
    required this.foodRepository,
  });

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _passcodeController = TextEditingController();

  bool _obscurePasscode = true;
  String? _nameError;
  String? _passcodeError;

  @override
  void dispose() {
    _nameController.dispose();
    _passcodeController.dispose();
    super.dispose();
  }

  void _togglePasscodeVisibility() {
    setState(() {
      _obscurePasscode = !_obscurePasscode;
    });
  }

  void _handleContinue({bool asGuest = false}) {
    if (asGuest) {
      _navigateToCatalog(
        const User(
          id: 'guest_01',
          name: 'Guest Foodie',
          email: 'guest@foda.local',
        ),
      );
      return;
    }

    final name = _nameController.text.trim();
    final passcode = _passcodeController.text.trim();

    setState(() {
      _nameError = name.isEmpty ? 'Please enter your name' : null;
      _passcodeError = passcode.length < 4
          ? 'Enter an access code (at least 4 characters)'
          : null;
    });

    if (_nameError != null || _passcodeError != null) {
      return;
    }

    final slug = name.toLowerCase().replaceAll(RegExp(r'\s+'), '.');
    _navigateToCatalog(
      User(
        id: 'user_01',
        name: name,
        email: '$slug@foda.local',
      ),
    );
  }

  void _navigateToCatalog(User user) {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => FoodCatalogScreen(
          user: user,
          foodRepository: widget.foodRepository,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return AppScaffold(
      body: SafeArea(
        child: Stack(
          children: [
            const OvalPaint(),
            const AmaobaPaint(),
            Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppTheme.cardPadding),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 420),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Image.asset(
                        ImagePath.discuss,
                        height: 180,
                        errorBuilder: (_, __, ___) => const Icon(
                          Icons.fastfood_rounded,
                          size: 96,
                          color: AppTheme.orange,
                        ),
                      ),
                      const SizedBox(height: AppTheme.elementSpacing),
                      Image.asset(
                        ImagePath.logo,
                        height: 44,
                        errorBuilder: (_, __, ___) => Text(
                          'FODA',
                          style: textTheme.displayLarge,
                        ),
                      ),
                      const SizedBox(height: AppTheme.elementSpacing),
                      Text(
                        'Welcome to\nFood Delivery',
                        textAlign: TextAlign.center,
                        style: textTheme.displayLarge?.copyWith(height: 1.1),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Fresh meals delivered from our local kitchen menu',
                        textAlign: TextAlign.center,
                        style: textTheme.bodyMedium?.copyWith(
                          color: AppTheme.white.withOpacity(0.75),
                        ),
                      ),
                      const SizedBox(height: AppTheme.cardPadding),
                      Container(
                        padding: const EdgeInsets.all(AppTheme.cardPadding),
                        decoration: BoxDecoration(
                          color: AppTheme.purpleDark.withOpacity(0.85),
                          borderRadius: AppTheme.cardRadius,
                          border: Border.all(color: AppTheme.darkBlueLight),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            TextField(
                              controller: _nameController,
                              textInputAction: TextInputAction.next,
                              decoration: InputDecoration(
                                labelText: 'Your Name',
                                hintText: 'e.g. Muhammed',
                                prefixIcon: const Icon(
                                  Icons.person_outline,
                                  color: AppTheme.orange,
                                ),
                                errorText: _nameError,
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                              ),
                            ),
                            const SizedBox(height: 14),
                            TextField(
                              controller: _passcodeController,
                              obscureText: _obscurePasscode,
                              onSubmitted: (_) => _handleContinue(),
                              decoration: InputDecoration(
                                labelText: 'Order Passcode',
                                hintText: 'Minimum 4 characters',
                                prefixIcon: const Icon(
                                  Icons.lock_outline,
                                  color: AppTheme.orange,
                                ),
                                suffixIcon: IconButton(
                                  tooltip: _obscurePasscode
                                      ? 'Show passcode'
                                      : 'Hide passcode',
                                  onPressed: _togglePasscodeVisibility,
                                  icon: Icon(
                                    _obscurePasscode
                                        ? Icons.visibility_off_outlined
                                        : Icons.visibility_outlined,
                                    color: AppTheme.white.withOpacity(0.8),
                                  ),
                                ),
                                errorText: _passcodeError,
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                              ),
                            ),
                            const SizedBox(height: AppTheme.cardPadding),
                            FodaButton(
                              title: 'Start Ordering',
                              gradient: const [
                                AppTheme.orangeDark,
                                AppTheme.red,
                              ],
                              onTap: () => _handleContinue(),
                            ),
                            const SizedBox(height: AppTheme.elementSpacing),
                            FodaButton(
                              title: 'Continue as Guest',
                              gradient: const [AppTheme.darkBlue],
                              outline: true,
                              onTap: () => _handleContinue(asGuest: true),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
