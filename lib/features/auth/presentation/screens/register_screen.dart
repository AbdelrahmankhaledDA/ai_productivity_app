import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/utils/custom_exceptions.dart';

import '../../../../core/constants/app_sizes.dart';
import '../../../../core/localization/app_localizations.dart';
import '../../../../core/utils/validators.dart';
import '../controllers/auth_controller.dart';
import '../utils/auth_ui_helpers.dart';
import '../widgets/auth_header.dart';
import '../widgets/auth_scaffold.dart';
import 'home_screen.dart';

class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  bool get _isLoading {
    final auth = ref.watch(authProvider);
    return auth.isLoading;
  }

  String? _validateName(String? value) {
    final result = Validators.name(value);
    if (result != null && result == 'Name is required') {
      return context.l10n.nameRequired;
    }
    return result;
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    await ref
        .read(authProvider.notifier)
        .register(
          name: _nameController.text.trim(),
          email: _emailController.text,
          password: _passwordController.text,
        );

    if (!mounted) {
      return;
    }

    final auth = ref.read(authProvider);
    auth.when(
      data: (user) {
        if (user != null) {
          Navigator.of(
            context,
          ).pushAndRemoveUntil(fadeRoute(const HomeScreen()), (route) => false);
        }
      },
      error: (error, _) {
        if (error is AuthException &&
            error.code == 'email_confirmation_required') {
          showDialog<void>(
            context: context,
            builder: (_) => AlertDialog(
              title: const Text('Check your email'),
              content: Text(error.message),
              actions: [
                FilledButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('OK'),
                ),
              ],
            ),
          );
        } else {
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
              const SizedBox(height: AppSizes.spacingLg),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: IconButton(
                  onPressed: _isLoading
                      ? null
                      : () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.arrow_back_rounded),
                ),
              ),
              AuthHeader(
                title: l10n.createAccount,
                subtitle: l10n.joinToday,
              ).animate().fadeIn().slideY(begin: 0.12, end: 0),
              const SizedBox(height: AppSizes.spacingXl),
              TextFormField(
                controller: _nameController,
                textInputAction: TextInputAction.next,
                textCapitalization: TextCapitalization.words,
                decoration: InputDecoration(
                  labelText: l10n.name,
                  prefixIcon: const Icon(Icons.person_outline_rounded),
                ),
                validator: _validateName,
                enabled: !_isLoading,
              ).animate().fadeIn(delay: 100.ms).slideX(begin: 0.05, end: 0),
              const SizedBox(height: AppSizes.spacingMd),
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
              ).animate().fadeIn(delay: 160.ms).slideX(begin: 0.05, end: 0),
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
              ).animate().fadeIn(delay: 220.ms).slideX(begin: 0.05, end: 0),
              const SizedBox(height: AppSizes.spacingLg),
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
                          l10n.signUp,
                          style: GoogleFonts.poppins(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                ),
              ).animate().fadeIn(delay: 280.ms).slideY(begin: 0.08, end: 0),
              const SizedBox(height: AppSizes.spacingMd),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(l10n.alreadyHaveAccount),
                  TextButton(
                    onPressed: _isLoading
                        ? null
                        : () => Navigator.of(context).pop(),
                    child: Text(l10n.signIn),
                  ),
                ],
              ).animate().fadeIn(delay: 340.ms),
              const SizedBox(height: AppSizes.spacingXl),
            ],
          ),
        ),
      ),
    );
  }
}
