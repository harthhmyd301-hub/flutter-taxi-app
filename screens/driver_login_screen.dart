import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/auth_mode.dart';
import '../providers/user_provider.dart';
import '../services/auth_services.dart';
import '../theme.dart';
import 'driver_home_screen.dart';
import 'driver_register_screen.dart';

class DriverLoginScreen extends StatefulWidget {
  const DriverLoginScreen({Key? key}) : super(key: key);
  static const String route = '/driver-login';

  @override
  State<DriverLoginScreen> createState() => _DriverLoginScreenState();
}

class _DriverLoginScreenState extends State<DriverLoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _auth = AuthServices();
  bool _isLoading = false;
  String? _error;
  String _email = '', _password = '';

  Future<void> _login() async {
    _formKey.currentState!.save();
    final userProvider = Provider.of<UserProvider>(context, listen: false);
    setState(() { _isLoading = true; _error = null; });

    final ok = await _auth.driverLogin(
      email: _email,
      password: _password,
      userProvider: userProvider,
    );

    if (!mounted) return;
    setState(() => _isLoading = false);

    if (ok) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const DriverHomeScreen()),
      );
    } else {
      setState(() => _error = 'فشل تسجيل الدخول. تأكد من بياناتك.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kWhite,
      body: Column(
        children: [
          // ===== Header بنر =====
          Container(
            height: 190,
            decoration: const BoxDecoration(
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(24)),
              image: DecorationImage(
                image: AssetImage('assets/images/banner.png'),
                fit: BoxFit.cover,
                alignment: Alignment.center,
              ),
            ),
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: Container(
                        width: 36, height: 36,
                        decoration: BoxDecoration(
                          color: kWhite.withOpacity(0.8),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(Icons.arrow_back_ios_new, size: 18, color: kBlack),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // ===== النموذج =====
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Directionality(
                textDirection: TextDirection.rtl,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 8),
                    const Text('بوابة السائق',
                      style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    const Text('سجّل دخولك للبدء باستقبال الرحلات',
                      style: TextStyle(color: kGrey, fontSize: 13)),
                    const SizedBox(height: 28),
                    Form(
                      key: _formKey,
                      child: Column(
                        children: [
                          TextFormField(
                            keyboardType: TextInputType.emailAddress,
                            decoration: const InputDecoration(
                              hintText: 'البريد الإلكتروني',
                              suffixIcon: Icon(Icons.email_outlined, color: kGrey),
                            ),
                            onSaved: (v) => _email = v ?? '',
                          ),
                          const SizedBox(height: 14),
                          TextFormField(
                            obscureText: true,
                            decoration: const InputDecoration(
                              hintText: 'كلمة المرور',
                              suffixIcon: Icon(Icons.lock_outline, color: kGrey),
                            ),
                            onSaved: (v) => _password = v ?? '',
                          ),
                          if (_error != null) ...[
                            const SizedBox(height: 10),
                            Text(_error!, style: const TextStyle(color: kRed, fontSize: 12)),
                          ],
                          const SizedBox(height: 24),
                          _isLoading
                              ? const CircularProgressIndicator(color: kYellow)
                              : SizedBox(
                                  width: double.infinity,
                                  child: ElevatedButton(
                                    onPressed: _login,
                                    child: const Text('تسجيل الدخول كسائق'),
                                  ),
                                ),
                          const SizedBox(height: 16),
                          const Divider(),
                          const SizedBox(height: 16),
                          SizedBox(
                            width: double.infinity,
                            child: OutlinedButton.icon(
                              onPressed: () => Navigator.of(context).pushReplacement(
                                MaterialPageRoute(builder: (_) => const DriverRegisterScreen()),
                              ),
                              icon: const Icon(Icons.person_add_outlined, color: kYellow),
                              label: const Text('تسجيل كسائق جديد',
                                style: TextStyle(color: kBlack, fontWeight: FontWeight.bold)),
                            ),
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
    );
  }
}
