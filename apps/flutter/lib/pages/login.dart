import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:saathi/components/my_button.dart';
import 'package:saathi/components/my_textfield.dart';
import 'package:saathi/services/auth_service.dart';
import 'package:saathi/services/auth_errors.dart';
import 'package:saathi/themes/app_theme.dart';

class LoginPage extends StatefulWidget {
  final AuthService? authService;
  const LoginPage({super.key, this.authService});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final nameController = TextEditingController();
  final confirmPasswordController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _hidePassword = true;

  late final AuthService _authService;
  bool isLogin = true;
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    _authService = widget.authService ?? AuthService();
  }

  String? _validateEmail(String? value) {
    final email = value?.trim() ?? '';
    if (!RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(email)) {
      return 'Enter a valid email address.';
    }
    return null;
  }

  void showErrorMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
      ),
    );
  }

  void _submit() async {
    if (isLoading || !(_formKey.currentState?.validate() ?? false)) return;
    FocusScope.of(context).unfocus();
    final email = emailController.text.trim();
    final password = passwordController.text;
    final name = nameController.text.trim();

    setState(() {
      isLoading = true;
    });

    try {
      if (isLogin) {
        await _authService.signInWithEmailPassword(email, password);
      } else {
        await _authService.signUpWithEmailPassword(email, password, name);
      }
      // Success is handled by StreamBuilder in SplashAuthGate, but we need to pop this page
      if (mounted) {
        Navigator.of(context).popUntil((route) => route.isFirst);
      }
    } catch (e) {
      showErrorMessage(authErrorMessage(e,
          localMode: const bool.fromEnvironment('LOCAL_SIMULATOR_MODE')));
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  void _googleSignIn() async {
    if (isLoading) return;
    if (kDebugMode && const bool.fromEnvironment('LOCAL_SIMULATOR_MODE')) {
      showErrorMessage(
          'Local mode uses email test accounts. Google sign-in needs a real configured deployment.');
      return;
    }
    setState(() {
      isLoading = true;
    });

    try {
      final credential = await _authService.signInWithGoogle();
      if (credential == null) return;
      // Success is handled by StreamBuilder in SplashAuthGate, but we need to pop this page
      if (mounted) {
        Navigator.of(context).popUntil((route) => route.isFirst);
      }
    } catch (e) {
      showErrorMessage(authErrorMessage(e,
          localMode: const bool.fromEnvironment('LOCAL_SIMULATOR_MODE')));
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  Future<void> _resetPassword() async {
    if (isLoading) return;
    final email = emailController.text.trim();
    if (_validateEmail(email) != null) {
      showErrorMessage('Enter your email above to reset your password.');
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() => isLoading = true);
    try {
      await _authService.sendPasswordReset(email);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text(
              'If an account exists for this email, a password reset link has been sent.')));
    } catch (error) {
      showErrorMessage(authErrorMessage(error,
          localMode: const bool.fromEnvironment('LOCAL_SIMULATOR_MODE')));
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    nameController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppTheme.backgroundGradient,
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              child: Form(
                key: _formKey,
                child: AutofillGroup(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const SizedBox(height: 50),

                      // logo
                      Container(
                        alignment: Alignment.center,
                        child: Image.asset("assets/images/otter-swim.gif",
                            height: 150, width: 150, fit: BoxFit.cover),
                      ),

                      const SizedBox(height: 30),
                      Text(
                        isLogin ? 'Welcome back, Saathi!' : 'Create an Account',
                        style: AppTheme.heading1,
                      ),
                      const SizedBox(height: 25),

                      if (!isLogin) ...[
                        MyTextField(
                          controller: nameController,
                          hintText: 'Name',
                          obscureText: false,
                          enabled: !isLoading,
                          textInputAction: TextInputAction.next,
                          autofillHints: const [AutofillHints.name],
                          validator: (value) =>
                              value == null || value.trim().isEmpty
                                  ? 'Enter your name.'
                                  : null,
                        ),
                        const SizedBox(height: 15),
                      ],

                      MyTextField(
                        controller: emailController,
                        hintText: 'Email',
                        obscureText: false,
                        enabled: !isLoading,
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.next,
                        autofillHints: const [AutofillHints.username],
                        validator: _validateEmail,
                      ),
                      const SizedBox(height: 15),

                      MyTextField(
                        controller: passwordController,
                        hintText: 'Password',
                        obscureText: _hidePassword,
                        enabled: !isLoading,
                        autofillHints: [
                          isLogin
                              ? AutofillHints.password
                              : AutofillHints.newPassword
                        ],
                        textInputAction: isLogin
                            ? TextInputAction.done
                            : TextInputAction.next,
                        onSubmitted: isLogin ? (_) => _submit() : null,
                        validator: (value) {
                          if (value == null || value.isEmpty)
                            return 'Enter your password.';
                          if (!isLogin && value.length < 6)
                            return 'Use at least 6 characters.';
                          return null;
                        },
                        suffixIcon: IconButton(
                          tooltip:
                              _hidePassword ? 'Show password' : 'Hide password',
                          onPressed: isLoading
                              ? null
                              : () => setState(
                                  () => _hidePassword = !_hidePassword),
                          icon: Icon(_hidePassword
                              ? Icons.visibility_outlined
                              : Icons.visibility_off_outlined),
                        ),
                      ),
                      if (!isLogin) ...[
                        const SizedBox(height: 15),
                        MyTextField(
                          controller: confirmPasswordController,
                          hintText: 'Confirm password',
                          obscureText: _hidePassword,
                          enabled: !isLoading,
                          autofillHints: const [AutofillHints.newPassword],
                          textInputAction: TextInputAction.done,
                          onSubmitted: (_) => _submit(),
                          validator: (value) =>
                              value != passwordController.text ||
                                      value == null ||
                                      value.isEmpty
                                  ? 'Passwords must match.'
                                  : null,
                        ),
                      ],
                      if (isLogin)
                        Align(
                          alignment: Alignment.centerRight,
                          child: Padding(
                            padding: const EdgeInsets.only(right: 25),
                            child: TextButton(
                              onPressed: isLoading ? null : _resetPassword,
                              child: const Text('Forgot password?'),
                            ),
                          ),
                        ),
                      const SizedBox(height: 25),

                      isLoading
                          ? const CircularProgressIndicator()
                          : MyButton(
                              onTap: _submit,
                              text: isLogin ? 'Sign In' : 'Sign Up',
                            ),

                      const SizedBox(height: 20),
                      GestureDetector(
                        onTap: isLoading
                            ? null
                            : () {
                                _formKey.currentState?.reset();
                                confirmPasswordController.clear();
                                setState(() => isLogin = !isLogin);
                              },
                        child: Text(
                          isLogin
                              ? 'Don\'t have an account? Sign up'
                              : 'Already have an account? Sign in',
                          style: AppTheme.body.copyWith(
                            color: AppTheme.primaryDark,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),

                      const SizedBox(height: 30),

                      if (const bool.fromEnvironment('LOCAL_SIMULATOR_MODE'))
                        const Text('Local test mode · Use a test email account')
                      else ...[
                        // Google sign-in
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 25.0),
                          child: Row(
                            children: [
                              Expanded(
                                child: Divider(
                                  thickness: 0.5,
                                  color:
                                      AppTheme.textSecondary.withOpacity(0.3),
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 10.0),
                                child: Text(
                                  'Or continue with',
                                  style: AppTheme.bodySmall,
                                ),
                              ),
                              Expanded(
                                child: Divider(
                                  thickness: 0.5,
                                  color:
                                      AppTheme.textSecondary.withOpacity(0.3),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 20),

                        Semantics(
                          label: 'Continue with Google',
                          button: true,
                          child: GestureDetector(
                            onTap: isLoading ? null : _googleSignIn,
                            child: Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: AppTheme.surface,
                                borderRadius:
                                    BorderRadius.circular(AppTheme.radiusCard),
                                boxShadow: AppTheme.cardShadow,
                              ),
                              child: Image.asset(
                                'assets/images/google.png',
                                height: 40,
                              ),
                            ),
                          ),
                        ),
                      ],
                      const SizedBox(height: 50),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
