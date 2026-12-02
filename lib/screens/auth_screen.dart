import 'package:flutter/material.dart';
import '../state/grocery_go_state.dart';
import '../theme/app_theme.dart';
import '../widgets/app_icon.dart';
import '../widgets/common_widgets.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key, this.startInSignUp = false});

  final bool startInSignUp;

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  late bool _isSignUp;
  bool _rememberMe = true;
  bool _obscurePassword = true;

  @override
  void initState() {
    super.initState();
    _isSignUp = widget.startInSignUp;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    GroceryGoScope.of(context).signIn(
      email: _emailController.text,
      fullName: _nameController.text,
    );
    Navigator.of(context).pop(true);
  }

  void _continueWithGoogle() {
    GroceryGoScope.of(context).signIn(
      email: 'bilal.ahmed@gmail.com',
      fullName: 'Bilal Ahmed',
    );
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        leading: IconButton(
          tooltip: 'Back',
          onPressed: () => Navigator.of(context).pop(false),
          icon: const AppIcon(
            AppIconKind.arrowLeft,
            size: 21,
            color: AppColors.textPrimary,
          ),
        ),
        title: const BrandLogo(size: 34),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(22, 12, 22, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              EyebrowLabel(_isSignUp ? 'CREATE ACCOUNT' : 'WELCOME BACK'),
              const SizedBox(height: 6),
              Text(
                _isSignUp
                    ? 'Create your GroceryGo\naccount'
                    : 'Sign in to GroceryGo',
                style: AppTextStyles.screenTitle,
              ),
              const SizedBox(height: 8),
              const Text(
                'Sync your GroceryGo repeat shortcuts, saved G-13 addresses, and order history.',
                style: AppTextStyles.body,
              ),
              const SizedBox(height: 22),
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(AppRadii.xl),
                  border: Border.all(color: AppColors.border),
                  boxShadow: AppShadows.card,
                ),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (_isSignUp) ...[
                        const Text('Full name', style: AppTextStyles.label),
                        const SizedBox(height: 8),
                        TextFormField(
                          key: const Key('auth_name_input'),
                          controller: _nameController,
                          textCapitalization: TextCapitalization.words,
                          decoration: const InputDecoration(
                            hintText: 'e.g. Bilal Ahmed',
                            prefixIcon: Padding(
                              padding: EdgeInsets.all(13),
                              child: AppIcon(
                                AppIconKind.profile,
                                size: 19,
                                color: AppColors.textMuted,
                              ),
                            ),
                          ),
                          validator: (v) =>
                              _isSignUp && (v == null || v.trim().isEmpty)
                                  ? 'Please enter your name'
                                  : null,
                        ),
                        const SizedBox(height: 14),
                      ],
                      const Text('Email address', style: AppTextStyles.label),
                      const SizedBox(height: 8),
                      TextFormField(
                        key: const Key('auth_email_input'),
                        controller: _emailController,
                        keyboardType: TextInputType.emailAddress,
                        decoration: const InputDecoration(
                          hintText: 'you@example.com',
                          prefixIcon: Padding(
                            padding: EdgeInsets.all(13),
                            child: AppIcon(
                              AppIconKind.mail,
                              size: 19,
                              color: AppColors.textMuted,
                            ),
                          ),
                        ),
                        validator: (v) => (v == null || !v.contains('@'))
                            ? 'Enter a valid email address'
                            : null,
                      ),
                      const SizedBox(height: 14),
                      const Text('Password', style: AppTextStyles.label),
                      const SizedBox(height: 8),
                      TextFormField(
                        key: const Key('auth_password_input'),
                        controller: _passwordController,
                        obscureText: _obscurePassword,
                        decoration: InputDecoration(
                          hintText: 'At least 6 characters',
                          prefixIcon: const Padding(
                            padding: EdgeInsets.all(13),
                            child: AppIcon(
                              AppIconKind.lock,
                              size: 19,
                              color: AppColors.textMuted,
                            ),
                          ),
                          suffixIcon: IconButton(
                            tooltip: _obscurePassword
                                ? 'Show password'
                                : 'Hide password',
                            onPressed: () => setState(
                              () => _obscurePassword = !_obscurePassword,
                            ),
                            icon: AppIcon(
                              _obscurePassword
                                  ? AppIconKind.eye
                                  : AppIconKind.eyeOff,
                              size: 19,
                              color: AppColors.textMuted,
                            ),
                          ),
                        ),
                        validator: (v) => (v == null || v.length < 6)
                            ? 'Use at least 6 characters'
                            : null,
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Checkbox(
                            value: _rememberMe,
                            activeColor: AppColors.primary,
                            onChanged: (v) =>
                                setState(() => _rememberMe = v ?? true),
                          ),
                          const Expanded(
                            child: Text(
                              'Remember me',
                              style: AppTextStyles.bodySmall,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      PrimaryPillButton(
                        key: const Key('auth_submit_button'),
                        label: _isSignUp ? 'Create account' : 'Sign in',
                        onPressed: _submit,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 18),
              SecondaryPillButton(
                label: 'Continue with Google',
                leading: Container(
                  width: 22,
                  height: 22,
                  decoration: BoxDecoration(
                    color: AppColors.surfaceWarm,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  alignment: Alignment.center,
                  child: const Text(
                    'G',
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w900,
                      color: AppColors.primaryDeep,
                    ),
                  ),
                ),
                onPressed: _continueWithGoogle,
              ),
              const SizedBox(height: 20),
              Center(
                child: Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      _isSignUp
                          ? 'Already have an account? '
                          : "Don't have an account? ",
                      style: AppTextStyles.bodySmall,
                    ),
                    TextButton(
                      onPressed: () => setState(() => _isSignUp = !_isSignUp),
                      child: Text(
                        _isSignUp ? 'Sign in' : 'Sign up',
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          color: AppColors.primaryDeep,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
