import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/auth_mode.dart';
import '../providers/user_provider.dart';
import '../services/auth_services.dart';
import '../theme.dart';
import 'driver_login_screen.dart';
import 'forgot_password_screen.dart';
import 'passenger_home_screen.dart';

class LoginSignupScreen extends StatefulWidget {
  const LoginSignupScreen({Key? key}) : super(key: key);
  static const String route = '/login-signup';

  @override
  State<LoginSignupScreen> createState() => _LoginSignupScreenState();
}

class _LoginSignupScreenState extends State<LoginSignupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _auth = AuthServices();
  AuthMode authMode = AuthMode.login;
  bool _isLoading = false;
  bool _isArabic = true;
  String? _error;
  String _name = '', _email = '', _password = '';

  Future<void> _authenticate() async {
    _formKey.currentState!.save();
    final userProvider = Provider.of<UserProvider>(context, listen: false);
    setState(() { _isLoading = true; _error = null; });

    bool ok = authMode == AuthMode.login
        ? await _auth.login(email: _email, password: _password, userProvider: userProvider)
        : await _auth.createAccount(username: _name, email: _email, password: _password, userProvider: userProvider);

    if (!mounted) return;
    setState(() => _isLoading = false);

    if (ok) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const PassengerHomeScreen()),
      );
    } else {
      setState(() => _error = _isArabic
          ? 'فشل تسجيل الدخول. تحقق من بياناتك.'
          : 'Authentication failed.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kWhite,
      body: Directionality(
        textDirection: _isArabic ? TextDirection.rtl : TextDirection.ltr,
        child: Column(
          children: [
            // ===== Header بنر =====
            Container(
              height: 190,
              decoration: const BoxDecoration(
                borderRadius: BorderRadius.vertical(bottom: Radius.circular(28)),
                image: DecorationImage(
                  image: AssetImage('assets/images/banner.png'),
                  fit: BoxFit.cover,
                ),
              ),
              child: SafeArea(
                child: Stack(
                  children: [
                    Positioned(
                      bottom: 0, left: 0,
                      child: Row(
                        children: List.generate(12,
                          (i) => Container(width: 22, height: 22,
                            color: i.isEven ? kBlack.withOpacity(0.15) : Colors.transparent)),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(20),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Row(children: const [
                                Icon(Icons.location_on, size: 24, color: kBlack),
                                SizedBox(width: 4),
                                Text('تكسي', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                              ]),
                              const Text('رحلة',
                                style: TextStyle(fontSize: 44, fontWeight: FontWeight.w900, height: 1)),
                              const Text('—— رحلتك... راحتنا ——',
                                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
                            ],
                          ),
                          const Spacer(),
                          const Icon(Icons.local_taxi, size: 80, color: kBlack),
                        ],
                      ),
                    ),
                    Positioned(
                      top: 12,
                      left: _isArabic ? 12 : null,
                      right: _isArabic ? null : 12,
                      child: GestureDetector(
                        onTap: () => setState(() => _isArabic = !_isArabic),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: kWhite.withOpacity(0.4),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(_isArabic ? 'EN' : 'ع',
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // ===== النموذج =====
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      const SizedBox(height: 10),
                      if (authMode == AuthMode.signup) ...[
                        _buildField(_isArabic ? 'الاسم الكامل' : 'Full Name',
                          Icons.person_outline, (v) => _name = v ?? ''),
                        const SizedBox(height: 14),
                      ],
                      _buildField(_isArabic ? 'البريد الإلكتروني' : 'Email',
                        Icons.email_outlined, (v) => _email = v ?? ''),
                      const SizedBox(height: 14),
                      _buildField(_isArabic ? 'كلمة المرور' : 'Password',
                        Icons.lock_outline, (v) => _password = v ?? '', isPassword: true),
                      if (authMode == AuthMode.login)
                        Align(
                          alignment: Alignment.centerLeft,
                          child: TextButton(
                            onPressed: () => Navigator.of(context).push(
                              MaterialPageRoute(builder: (_) => const ForgotPasswordScreen())),
                            child: Text(_isArabic ? 'نسيت كلمة المرور؟' : 'Forgot password?',
                              style: const TextStyle(fontSize: 12)),
                          ),
                        ),
                      if (_error != null) ...[
                        const SizedBox(height: 6),
                        Text(_error!, style: const TextStyle(color: kRed, fontSize: 12)),
                      ],
                      const SizedBox(height: 16),
                      _isLoading
                          ? const CircularProgressIndicator(color: kYellow)
                          : SizedBox(
                              width: double.infinity,
                              child: ElevatedButton(
                                onPressed: _authenticate,
                                child: Text(authMode == AuthMode.login
                                  ? (_isArabic ? 'تسجيل الدخول' : 'Login')
                                  : (_isArabic ? 'إنشاء حساب' : 'Sign Up')),
                              ),
                            ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton(
                          onPressed: () => setState(() {
                            authMode = authMode == AuthMode.login ? AuthMode.signup : AuthMode.login;
                            _error = null;
                          }),
                          child: Text(authMode == AuthMode.login
                            ? (_isArabic ? 'إنشاء حساب جديد' : 'Create Account')
                            : (_isArabic ? 'لدي حساب بالفعل' : 'Already have account')),
                        ),
                      ),
                      const SizedBox(height: 24),
                      const Divider(),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          onPressed: () => Navigator.of(context).push(
                            MaterialPageRoute(builder: (_) => const DriverLoginScreen())),
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(color: kYellow, width: 1.5),
                          ),
                          icon: const Icon(Icons.local_taxi, color: kYellow),
                          label: Text(_isArabic ? 'دخول كسائق' : 'Login as Driver',
                            style: const TextStyle(color: kBlack, fontWeight: FontWeight.bold)),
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

  Widget _buildField(String hint, IconData icon, Function(String?) onSaved, {bool isPassword = false}) {
    return TextFormField(
      obscureText: isPassword,
      decoration: InputDecoration(
        hintText: hint,
        suffixIcon: Icon(icon, color: kGrey),
      ),
      onSaved: onSaved,
    );
  }
}
