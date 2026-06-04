import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/constants/app_sizes.dart';
import '../../../../core/localization/app_localizations.dart';
import '../../../../core/utils/custom_exceptions.dart';
import '../../../../core/utils/validators.dart';
import '../controllers/auth_controller.dart';
import '../utils/auth_ui_helpers.dart';
import '../widgets/auth_header.dart';
import '../widgets/auth_scaffold.dart';
import '../widgets/google_sign_in_button.dart';
import 'home_screen.dart';
import 'register_screen.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _rememberMe = false;
  bool _obscurePassword = true;

  @override
  void initState() {
    super.initState();
    _loadRememberMe();
  }

  Future<void> _loadRememberMe() async {
    final saved = await ref.read(authProvider.notifier).loadRememberMe();
    if (!mounted) {
      return;
    }
    setState(() {
      _rememberMe = saved.isEnabled;
      if (saved.email != null) {
        _emailController.text = saved.email!;
      }
    });
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  bool get _isLoading {
    final auth = ref.watch(authProvider);
    return auth.isLoading;
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    await ref
        .read(authProvider.notifier)
        .login(
          email: _emailController.text,
          password: _passwordController.text,
          rememberMe: _rememberMe,
        );

    if (!mounted) {
      return;
    }

    final auth = ref.read(authProvider);
    auth.when(
      data: (user) {
        if (user != null) {
          Navigator.of(context).pushReplacement(fadeRoute(const HomeScreen()));
        }
      },
      error: (error, _) => showAuthErrorSnackBar(context, error),
      loading: () {},
    );
  }

  Future<void> _submitGoogle() async {
    await ref.read(authProvider.notifier).loginWithGoogle();
    if (!mounted) {
      return;
    }

    final auth = ref.read(authProvider);
    auth.when(
      data: (user) {
        if (user != null) {
          Navigator.of(context).pushReplacement(fadeRoute(const HomeScreen()));
        }
      },
      error: (error, _) {
        if (error is AuthException) {
          showAuthErrorSnackBar(context, error);
        }
      },
      loading: () {},
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return AuthScaffold(
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: AppSizes.spacingXl),
              AuthHeader(
                title: l10n.welcomeBack,
                subtitle: l10n.welcomeMessage,
              ).animate().fadeIn().slideY(begin: 0.1, end: 0),
              const SizedBox(height: AppSizes.spacingXl),
              TextFormField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                decoration: InputDecoration(
                  labelText: l10n.email,
                  prefixIcon: const Icon(Icons.mail_outline_rounded),
                ),
                validator: Validators.email,
                enabled: !_isLoading,
              ).animate().fadeIn(delay: 120.ms).slideX(begin: 0.04, end: 0),
              const SizedBox(height: AppSizes.spacingMd),
              TextFormField(
                controller: _passwordController,
                obscureText: _obscurePassword,
                textInputAction: TextInputAction.done,
                onFieldSubmitted: (_) => _submit(),
                decoration: InputDecoration(
                  labelText: l10n.password,
                  prefixIcon: const Icon(Icons.lock_outline_rounded),
                  suffixIcon: IconButton(
                    onPressed: () {
                      setState(() => _obscurePassword = !_obscurePassword);
                    },
                    icon: Icon(
                      _obscurePassword
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                    ),
                  ),
                ),
                validator: Validators.password,
                enabled: !_isLoading,
              ).animate().fadeIn(delay: 180.ms).slideX(begin: 0.04, end: 0),
              const SizedBox(height: AppSizes.spacingSm),
              Row(
                children: [
                  Checkbox(
                    value: _rememberMe,
                    onChanged: _isLoading
                        ? null
                        : (value) {
                            setState(() => _rememberMe = value ?? false);
                          },
                  ),
                  Expanded(
                    child: Text(
                      l10n.rememberMe,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ),
                ],
              ).animate().fadeIn(delay: 220.ms),
              const SizedBox(height: AppSizes.spacingMd),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _isLoading ? null : _submit,
                  child: _isLoading
                      ? const SizedBox(
                          height: 22,
                          width: 22,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(
                          l10n.signIn,
                          style: GoogleFonts.poppins(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                ),
              ).animate().fadeIn(delay: 260.ms).slideY(begin: 0.06, end: 0),
              const SizedBox(height: AppSizes.spacingMd),
              GoogleSignInButton(
                label: l10n.signInWithGoogle,
                isLoading: _isLoading,
                onPressed: _submitGoogle,
              ),
              const SizedBox(height: AppSizes.spacingLg),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(l10n.dontHaveAccount),
                  TextButton(
                    onPressed: _isLoading
                        ? null
                        : () {
                            Navigator.of(
                              context,
                            ).push(fadeRoute(const RegisterScreen()));
                          },
                    child: Text(l10n.createAccount),
                  ),
                ],
              ).animate().fadeIn(delay: 320.ms),
              const SizedBox(height: AppSizes.spacingXl),
            ],
          ),
        ),
      ),
    );
  }
}
