import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:food_hygiene_app/core/colors/app_colors.dart';
import 'package:food_hygiene_app/core/widgets/liquid_glass.dart';
import 'package:food_hygiene_app/view_models/auth_view_model.dart';
import 'package:provider/provider.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _fullNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  final _businessController = TextEditingController();
  bool _obscure = true;
  late final AnimationController _anim;
  late final Animation<double> _fade;

  @override
  void initState() {
    super.initState();
    _anim = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 650),
    )..forward();
    _fade = CurvedAnimation(parent: _anim, curve: Curves.easeOut);
  }

  @override
  void dispose() {
    _anim.dispose();
    _fullNameController.dispose();
    _emailController.dispose();
    _usernameController.dispose();
    _passwordController.dispose();
    _businessController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final authViewModel = Provider.of<AuthViewModel>(context);
    final width = MediaQuery.sizeOf(context).width;

    return Scaffold(
      body: LiquidAtmosphere(
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 4, 16, 0),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(CupertinoIcons.back, color: Colors.white),
                    ),
                    Expanded(
                      child: Text(
                        'Create account',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                            ),
                      ),
                    ),
                    const SizedBox(width: 48),
                  ],
                ),
              ),
              Expanded(
                child: Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(22, 8, 22, 24),
                    child: FadeTransition(
                      opacity: _fade,
                      child: ConstrainedBox(
                        constraints:
                            BoxConstraints(maxWidth: width > 520 ? 440 : width),
                        child: LiquidGlassSheet(
                          padding: const EdgeInsets.fromLTRB(22, 24, 22, 22),
                          child: Form(
                            key: _formKey,
                            child: Column(
                              children: [
                                Text(
                                  'Join Traq Food',
                                  style: Theme.of(context)
                                      .textTheme
                                      .headlineSmall
                                      ?.copyWith(
                                        fontWeight: FontWeight.w900,
                                        letterSpacing: -0.4,
                                      ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  'Set up your premium hygiene workspace',
                                  textAlign: TextAlign.center,
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodyMedium
                                      ?.copyWith(
                                        color: AppColors.textSecondary,
                                      ),
                                ),
                                const SizedBox(height: 22),
                                _field(
                                  controller: _fullNameController,
                                  label: 'Full name',
                                  icon: Icons.person_outline_rounded,
                                  hint: 'Alex Kitchen',
                                  validator: (v) => v == null || v.isEmpty
                                      ? 'Enter your full name'
                                      : null,
                                ),
                                const SizedBox(height: 12),
                                _field(
                                  controller: _businessController,
                                  label: 'Business / site',
                                  icon: Icons.storefront_outlined,
                                  hint: 'Traq Kitchen Central',
                                  validator: (v) => v == null || v.isEmpty
                                      ? 'Enter business name'
                                      : null,
                                ),
                                const SizedBox(height: 12),
                                _field(
                                  controller: _emailController,
                                  label: 'Email',
                                  icon: Icons.mail_outline_rounded,
                                  hint: 'you@kitchen.com',
                                  keyboardType: TextInputType.emailAddress,
                                  validator: (v) {
                                    if (v == null || v.isEmpty) {
                                      return 'Enter email';
                                    }
                                    if (!v.contains('@')) {
                                      return 'Enter a valid email';
                                    }
                                    return null;
                                  },
                                ),
                                const SizedBox(height: 12),
                                _field(
                                  controller: _usernameController,
                                  label: 'Username',
                                  icon: Icons.alternate_email_rounded,
                                  hint: 'alex.kitchen',
                                  validator: (v) {
                                    if (v == null || v.isEmpty) {
                                      return 'Enter username';
                                    }
                                    if (v.length < 4) {
                                      return 'At least 4 characters';
                                    }
                                    return null;
                                  },
                                ),
                                const SizedBox(height: 12),
                                _field(
                                  controller: _passwordController,
                                  label: 'Password',
                                  icon: Icons.lock_outline_rounded,
                                  hint: 'Min. 6 characters',
                                  obscure: _obscure,
                                  suffix: IconButton(
                                    onPressed: () =>
                                        setState(() => _obscure = !_obscure),
                                    icon: Icon(
                                      _obscure
                                          ? Icons.visibility_outlined
                                          : Icons.visibility_off_outlined,
                                    ),
                                  ),
                                  validator: (v) {
                                    if (v == null || v.isEmpty) {
                                      return 'Enter password';
                                    }
                                    if (v.length < 6) {
                                      return 'At least 6 characters';
                                    }
                                    return null;
                                  },
                                ),
                                if (authViewModel.error != null) ...[
                                  const SizedBox(height: 14),
                                  Container(
                                    width: double.infinity,
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      color: AppColors.errorSoft
                                          .withValues(alpha: 0.9),
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                    child: Text(
                                      authViewModel.error!,
                                      style: const TextStyle(
                                        color: AppColors.error,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ],
                                const SizedBox(height: 22),
                                PremiumGradientButton(
                                  label: 'Create Account',
                                  loading: authViewModel.isLoading,
                                  onPressed: () async {
                                    if (!_formKey.currentState!.validate()) {
                                      return;
                                    }
                                    try {
                                      await authViewModel.register(
                                        fullName:
                                            _fullNameController.text.trim(),
                                        email: _emailController.text.trim(),
                                        username:
                                            _usernameController.text.trim(),
                                        password: _passwordController.text,
                                      );
                                      if (!mounted) return;
                                      final loggedIn = await authViewModel.login(
                                        email: _emailController.text.trim(),
                                        password: _passwordController.text,
                                      );
                                      if (loggedIn != null && mounted) {
                                        Navigator.pushReplacementNamed(
                                          context,
                                          '/mainLayout',
                                        );
                                      }
                                    } catch (_) {}
                                  },
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _field({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    required String hint,
    required String? Function(String?) validator,
    bool obscure = false,
    Widget? suffix,
    TextInputType? keyboardType,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.labelLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          obscureText: obscure,
          keyboardType: keyboardType,
          validator: validator,
          decoration: GlassTextFieldDecoration.of(
            context,
            hint: hint,
            prefixIcon: Icon(icon),
            suffixIcon: suffix,
          ),
        ),
      ],
    );
  }
}
