import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/user_provider.dart';
import '../services/auth_services.dart';
import '../theme.dart';
import 'driver_home_screen.dart';

class DriverRegisterScreen extends StatefulWidget {
  const DriverRegisterScreen({super.key});

  static const String route = '/driver-register';

  @override
  State<DriverRegisterScreen> createState() => _DriverRegisterScreenState();
}

class _DriverRegisterScreenState extends State<DriverRegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _auth = AuthServices();

  bool _isLoading = false;
  bool _agreed = false;
  String? _error;

  // نخليها مستخدمة فعلياً داخل الفورم لتختفي التحذيرات
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _licenseController = TextEditingController();
  final TextEditingController _plateController = TextEditingController();
  final TextEditingController _colorController = TextEditingController();
  final TextEditingController _yearController = TextEditingController();

  String _fullName = '';
  String _nationalId = '';
  String _email = '';
  String _gender = 'ذكر';
  String _carType = 'سيارة صغيرة';

  Future<void> _submit() async {
    if (!_agreed) {
      setState(() => _error = 'يجب الموافقة على الشروط أولاً');
      return;
    }

    _formKey.currentState?.save();

    setState(() {
      _isLoading = true;
      _error = null;
    });

    final userProvider =
        Provider.of<UserProvider>(context, listen: false);

    final success = await _auth.driverCreateAccount(
      username: _fullName,
      email: _email,
      password: _nationalId,
      userProvider: userProvider,
    );

    if (!mounted) return;

    setState(() => _isLoading = false);

    if (success) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => const DriverHomeScreen(),
        ),
      );
    } else {
      setState(() => _error = 'حدث خطأ في التسجيل');
    }
  }

  @override
  void dispose() {
    _phoneController.dispose();
    _licenseController.dispose();
    _plateController.dispose();
    _colorController.dispose();
    _yearController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kWhite,
      body: Column(
        children: [
          Container(
            height: 150,
            decoration: const BoxDecoration(
              image: DecorationImage(
                image: AssetImage('assets/images/banner.png'),
                fit: BoxFit.cover,
              ),
            ),
            child: SafeArea(
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.arrow_back),
                  ),
                  const Spacer(),
                  const Text(
                    'تسجيل سائق',
                    style: TextStyle(
                        fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const Spacer(),
                ],
              ),
            ),
          ),

          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    _field('الاسم الكامل', (v) => _fullName = v ?? ''),
                    _field('رقم الهوية', (v) => _nationalId = v ?? ''),
                    _field('البريد الإلكتروني', (v) => _email = v ?? ''),

                    TextFormField(
                      controller: _phoneController,
                      decoration:
                          const InputDecoration(labelText: 'رقم الهاتف'),
                    ),

                    TextFormField(
                      controller: _licenseController,
                      decoration:
                          const InputDecoration(labelText: 'رقم الرخصة'),
                    ),

                    TextFormField(
                      controller: _plateController,
                      decoration:
                          const InputDecoration(labelText: 'رقم اللوحة'),
                    ),

                    TextFormField(
                      controller: _colorController,
                      decoration:
                          const InputDecoration(labelText: 'لون السيارة'),
                    ),

                    TextFormField(
                      controller: _yearController,
                      decoration:
                          const InputDecoration(labelText: 'سنة الصنع'),
                    ),

                    DropdownButtonFormField<String>(
                      value: _gender,
                      items: const [
                        DropdownMenuItem(value: 'ذكر', child: Text('ذكر')),
                        DropdownMenuItem(value: 'أنثى', child: Text('أنثى')),
                      ],
                      onChanged: (v) =>
                          setState(() => _gender = v ?? 'ذكر'),
                      decoration:
                          const InputDecoration(labelText: 'الجنس'),
                    ),

                    DropdownButtonFormField<String>(
                      value: _carType,
                      items: const [
                        DropdownMenuItem(
                            value: 'سيارة صغيرة',
                            child: Text('سيارة صغيرة')),
                        DropdownMenuItem(
                            value: 'سيارة كبيرة',
                            child: Text('سيارة كبيرة')),
                        DropdownMenuItem(
                            value: 'سيارة باص',
                            child: Text('سيارة باص')),
                      ],
                      onChanged: (v) =>
                          setState(() => _carType = v ?? 'سيارة صغيرة'),
                      decoration:
                          const InputDecoration(labelText: 'نوع السيارة'),
                    ),

                    const SizedBox(height: 20),

                    CheckboxListTile(
                      value: _agreed,
                      onChanged: (v) =>
                          setState(() => _agreed = v ?? false),
                      title: const Text('أوافق على الشروط'),
                    ),

                    if (_error != null)
                      Text(
                        _error!,
                        style: const TextStyle(color: Colors.red),
                      ),
                  ],
                ),
              ),
            ),
          ),

          Padding(
            padding: const EdgeInsets.all(16),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _submit,
                child: _isLoading
                    ? const CircularProgressIndicator()
                    : const Text('تسجيل'),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _field(String label, Function(String?) onSave) {
    return TextFormField(
      decoration: InputDecoration(labelText: label),
      onSaved: onSave,
    );
  }
}