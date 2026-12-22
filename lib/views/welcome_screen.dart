import 'package:flutter/material.dart';
import 'package:foda/components/amaoba_paint.dart';
import 'package:foda/components/app_scaffold.dart';
import 'package:foda/components/foda_button.dart';
import 'package:foda/components/oval_paint.dart';
import 'package:foda/constant/image_path.dart';
import 'package:foda/models/user.dart';
import 'package:foda/repositories/auth_repository.dart';
import 'package:foda/repositories/food_repository.dart';
import 'package:foda/themes/app_theme.dart';
import 'package:foda/views/food_catalog_screen.dart';

/// Entry screen featuring FODA branding, local credential storage, and setState().
class WelcomeScreen extends StatefulWidget {
  final FoodRepository foodRepository;
  final AuthRepository authRepository;

  const WelcomeScreen({
    super.key,
    required this.foodRepository,
    required this.authRepository,
  });

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _passcodeController = TextEditingController();

  bool _isCheckingSession = true;
  bool _isRegisterMode = true;
  bool _obscurePasscode = true;
  bool _rememberSession = true;
  bool _isSubmitting = false;

  String? _nameError;
  String? _passcodeError;
  String? _authError;

  @override
  void initState() {
    super.initState();
    _restoreSession();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _passcodeController.dispose();
    super.dispose();
  }

  Future<void> _restoreSession() async {
    try {
      final savedUser = await widget.authRepository.getSavedUser();
      if (!mounted) return;
      if (savedUser != null) {
        _navigateToCatalog(savedUser);
        return;
      }

      final hasUsers = await widget.authRepository.hasRegisteredUsers();
      if (!mounted) return;
      setState(() {
        _isRegisterMode = !hasUsers;
      });
    } catch (_) {
      // Fall back to manual sign-in form if local storage cannot be read.
    } finally {
      if (mounted) {
        setState(() {
          _isCheckingSession = false;
        });
      }
    }
  }

  void _togglePasscodeVisibility() {
    setState(() {
      _obscurePasscode = !_obscurePasscode;
    });
  }

  void _switchAuthMode(bool registerMode) {
    if (_isRegisterMode == registerMode) return;
    setState(() {
      _isRegisterMode = registerMode;
      _authError = null;
      _nameError = null;
      _passcodeError = null;
    });
  }

  Future<void> _handleContinue({bool asGuest = false}) async {
    if (_isSubmitting) return;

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
      _authError = null;
    });

    if (_nameError != null || _passcodeError != null) {
      return;
    }

    setState(() {
      _isSubmitting = true;
    });

    try {
      final User user = _isRegisterMode
          ? await widget.authRepository.register(
              name: name,
              passcode: passcode,
              rememberSession: _rememberSession,
            )
          : await widget.authRepository.login(
              name: name,
              passcode: passcode,
              rememberSession: _rememberSession,
            );

      if (!mounted) return;
      _navigateToCatalog(user);
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _authError = error.toString().replaceFirst('Exception: ', '');
      });
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  void _navigateToCatalog(User user) {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => FoodCatalogScreen(
          user: user,
          foodRepository: widget.foodRepository,
          authRepository: widget.authRepository,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    if (_isCheckingSession) {
      return const AppScaffold(
        body: Center(
          child: CircularProgressIndicator(color: AppTheme.orange),
        ),
      );
    }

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
                        height: 165,
                        errorBuilder: (_, __, ___) => const Icon(
                          Icons.fastfood_rounded,
                          size: 96,
                          color: AppTheme.orange,
                        ),
                      ),
                      const SizedBox(height: AppTheme.elementSpacing),
                      Image.asset(
                        ImagePath.logo,
                        height: 110,
                        errorBuilder: (_, __, ___) => Text(
                          'Aklah',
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
                          color: AppTheme.white.withValues(alpha: 0.75),
                        ),
                      ),
                      const SizedBox(height: AppTheme.cardPadding),
                      Container(
                        padding: const EdgeInsets.all(AppTheme.cardPadding),
                        decoration: BoxDecoration(
                          color: AppTheme.purpleDark.withValues(alpha: 0.85),
                          borderRadius: AppTheme.cardRadius,
                          border: Border.all(color: AppTheme.darkBlueLight),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            _AuthModeToggle(
                              isRegisterMode: _isRegisterMode,
                              onSelect: _switchAuthMode,
                            ),
                            const SizedBox(height: 16),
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
                                    color: AppTheme.white.withValues(alpha: 0.8),
                                  ),
                                ),
                                errorText: _passcodeError,
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                Checkbox(
                                  value: _rememberSession,
                                  activeColor: AppTheme.orange,
                                  checkColor: AppTheme.black,
                                  onChanged: (value) {
                                    setState(() {
                                      _rememberSession = value ?? true;
                                    });
                                  },
                                ),
                                Expanded(
                                  child: Text(
                                    'Keep me signed in on this device',
                                    style: textTheme.bodySmall?.copyWith(
                                      color: AppTheme.white
                                          .withValues(alpha: 0.85),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            if (_authError != null) ...[
                              const SizedBox(height: 8),
                              Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: AppTheme.red.withValues(alpha: 0.15),
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(color: AppTheme.red),
                                ),
                                child: Text(
                                  _authError!,
                                  style: textTheme.bodySmall?.copyWith(
                                    color: AppTheme.white,
                                  ),
                                ),
                              ),
                            ],
                            const SizedBox(height: AppTheme.cardPadding),
                            FodaButton(
                              title: _isRegisterMode
                                  ? 'Create Account'
                                  : 'Sign In',
                              state: _isSubmitting
                                  ? ButtonState.loading
                                  : ButtonState.idle,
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

class _AuthModeToggle extends StatelessWidget {
  final bool isRegisterMode;
  final ValueChanged<bool> onSelect;

  const _AuthModeToggle({
    required this.isRegisterMode,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppTheme.black,
        borderRadius: BorderRadius.circular(99),
        border: Border.all(color: AppTheme.darkBlueLight),
      ),
      child: Row(
        children: [
          Expanded(
            child: _ModeTab(
              label: 'Sign In',
              selected: !isRegisterMode,
              onTap: () => onSelect(false),
            ),
          ),
          Expanded(
            child: _ModeTab(
              label: 'Create Account',
              selected: isRegisterMode,
              onTap: () => onSelect(true),
            ),
          ),
        ],
      ),
    );
  }
}

class _ModeTab extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _ModeTab({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(99),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: selected ? AppTheme.orange : Colors.transparent,
          borderRadius: BorderRadius.circular(99),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: selected ? AppTheme.black : AppTheme.white,
                fontWeight: FontWeight.w700,
              ),
        ),
      ),
    );
  }
}
