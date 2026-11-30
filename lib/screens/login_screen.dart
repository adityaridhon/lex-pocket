import 'package:flutter/material.dart';
import '../../controllers/auth_controller.dart';
import '../../helpers/form_auth.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final AuthController _authController = AuthController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  bool _passwordTersembunyi = true;
  bool _sedangLogin = false;

  Future<void> _handleLogin() async {
    final String email = _emailController.text.trim();
    final String password = _passwordController.text;

    if (email.isEmpty || password.isEmpty) {
      _tampilkanPesan('Email dan password wajib diisi');
      return;
    }
    if (!polaEmail.hasMatch(email)) {
      _tampilkanPesan('Format email tidak valid');
      return;
    }
    if (password.length < 6) {
      _tampilkanPesan('Password minimal 6 karakter');
      return;
    }

    setState(() => _sedangLogin = true);

    try {
      final bool berhasil = await _authController.login(
        email: email,
        password: password,
      );
      if (berhasil && mounted) {
        Navigator.pushReplacementNamed(context, '/main');
      }
    } catch (e) {
      if (mounted) _tampilkanPesan('Gagal: ${e.toString()}');
    } finally {
      if (mounted) setState(() => _sedangLogin = false);
    }
  }

  void _tampilkanPesan(String pesan) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(pesan)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Container(
            margin: const EdgeInsets.fromLTRB(24, 40, 24, 40),
            child: Column(
              children: [
                Container(
                  margin: const EdgeInsets.only(bottom: 20),
                  child: Image.asset(
                    'assets/logo-transparent.png',
                    width: 72,
                    height: 72,
                    color: const Color(0xFF006199),
                  ),
                ),
                Container(
                  margin: const EdgeInsets.only(bottom: 6),
                  child: const Text(
                    'Selamat Datang!',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w700,
                      color: Colors.black,
                    ),
                  ),
                ),
                Container(
                  margin: const EdgeInsets.only(bottom: 32),
                  child: const Text(
                    'Masukkan informasi login anda',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 14, color: Colors.grey),
                  ),
                ),
                Container(
                  margin: const EdgeInsets.only(bottom: 16),
                  width: double.infinity,
                  child: TextField(
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    autocorrect: false,
                    decoration: dekorasiInputAuth('Email'),
                  ),
                ),
                Container(
                  margin: const EdgeInsets.only(bottom: 32),
                  width: double.infinity,
                  child: TextField(
                    controller: _passwordController,
                    obscureText: _passwordTersembunyi,
                    textInputAction: TextInputAction.done,
                    onSubmitted: (_) => _handleLogin(),
                    decoration: dekorasiInputAuth(
                      'Password',
                      ikon: tombolPassword(
                        tersembunyi: _passwordTersembunyi,
                        onTap: () => setState(() {
                          _passwordTersembunyi = !_passwordTersembunyi;
                        }),
                      ),
                    ),
                  ),
                ),
                GestureDetector(
                  onTap: _sedangLogin ? null : _handleLogin,
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    decoration: BoxDecoration(
                      color: const Color(0xFF006199),
                      borderRadius: BorderRadius.circular(30),
                    ),
                    child: Center(
                      child: _sedangLogin
                          ? Container(
                              width: 20,
                              height: 20,
                              child: const CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Text(
                              'Masuk',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                    ),
                  ),
                ),
                Container(
                  margin: const EdgeInsets.only(top: 40),
                  width: double.infinity,
                  child: GestureDetector(
                    onTap: () => Navigator.pushNamed(context, '/register'),
                    child: Text.rich(
                      const TextSpan(
                        text: "Belum memiliki akun? ",
                        style: TextStyle(color: Colors.grey, fontSize: 13),
                        children: [
                          TextSpan(
                            text: 'Daftar',
                            style: TextStyle(
                              color: Color(0xFF006199),
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
