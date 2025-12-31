import 'package:flutter/material.dart';
import '../repositories/customer_repository.dart';
import 'home_screen.dart';
import 'register_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _loginController = TextEditingController();
  final _customerRepo = CustomerRepository();
  bool _isEmailLogin = false;

  void _login() async {
    if (_loginController.text.isEmpty) return;
    
    dynamic customer;
    if (_isEmailLogin) {
      customer = await _customerRepo.getCustomerByEmail(_loginController.text);
    } else {
      customer = await _customerRepo.getCustomerById(_loginController.text);
    }

    if (customer != null) {
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => HomeScreen(customer: customer)),
      );
    } else {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Không tìm thấy khách hàng với ${_isEmailLogin ? "email" : "ID"} này.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Đăng nhập - 2251172353')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: _loginController,
              decoration: InputDecoration(
                labelText: _isEmailLogin ? 'Nhập Email' : 'Nhập ID khách hàng (Mã SV)',
                hintText: _isEmailLogin ? 'example@mail.com' : '2251172353',
              ),
            ),
            Row(
              children: [
                Switch(
                  value: _isEmailLogin,
                  onChanged: (val) => setState(() => _isEmailLogin = val),
                ),
                const Text('Đăng nhập bằng Email'),
              ],
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _login, 
              style: ElevatedButton.styleFrom(minimumSize: const Size(double.infinity, 50)),
              child: const Text('Đăng nhập'),
            ),
            TextButton(
              onPressed: () {
                Navigator.push(context, MaterialPageRoute(builder: (_) => const RegisterScreen()));
              },
              child: const Text('Chưa có tài khoản? Đăng ký ngay'),
            )
          ],
        ),
      ),
    );
  }
}
