import 'package:flutter/material.dart';
import '../../controllers/auth_controller.dart';
import '../../helpers/form_auth.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final AuthController _authController = AuthController();
  final TextEditingController _namaController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _konfirmasiController = TextEditingController();

  bool _passwordTersembunyi = true;
  bool _konfirmasiTersembunyi = true;
  bool _sedangDaftar = false;

  Future<void> _handleRegister() async {
    final String nama = _namaController.text.trim();
    final String email = _emailController.text.trim();
    final String password = _passwordController.text;
    final String konfirmasi = _konfirmasiController.text;

    if (nama.isEmpty || email.isEmpty || password.isEmpty || konfirmasi.isEmpty) {
      _tampilkanPesan('Semua field wajib diisi');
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
    if (password != konfirmasi) {
      _tampilkanPesan('Konfirmasi password tidak cocok');
      return;
    }

    setState(() => _sedangDaftar = true);

    try {
      final bool berhasil = await _authController.register(
        nama: nama,
        email: email,
        password: password,
      );

      if (berhasil && mounted) {
        _tampilkanPesan('Registrasi berhasil! Silakan login.');
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) _tampilkanPesan('Gagal: ${e.toString()}');
    } finally {
      if (mounted) setState(() => _sedangDaftar = false);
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
            margin: const EdgeInsets.fromLTRB(24, 24, 24, 40),
            child: Column(
              children: [
                Row(
                  children: [
                    GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        child: const Icon(
                          Icons.arrow_back,
                          color: Colors.black87,
                          size: 24,
                        ),
                      ),
                    ),
                  ],
                ),
                Container(
                  margin: const EdgeInsets.only(top: 8, bottom: 20),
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
                    'Buat Akun Baru',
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
                    'Daftar untuk menggunakan LexPocket.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 14, color: Colors.grey),
                  ),
                ),
                Container(
                  margin: const EdgeInsets.only(bottom: 16),
                  width: double.infinity,
                  child: TextField(
                    controller: _namaController,
                    textCapitalization: TextCapitalization.words,
                    textInputAction: TextInputAction.next,
                    decoration: dekorasiInputAuth('Nama Lengkap'),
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
                  margin: const EdgeInsets.only(bottom: 16),
                  width: double.infinity,
                  child: TextField(
                    controller: _passwordController,
                    obscureText: _passwordTersembunyi,
                    textInputAction: TextInputAction.next,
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
                Container(
                  margin: const EdgeInsets.only(bottom: 32),
                  width: double.infinity,
                  child: TextField(
                    controller: _konfirmasiController,
                    obscureText: _konfirmasiTersembunyi,
                    textInputAction: TextInputAction.done,
                    onSubmitted: (_) => _handleRegister(),
                    decoration: dekorasiInputAuth(
                      'Konfirmasi Password',
                      ikon: tombolPassword(
                        tersembunyi: _konfirmasiTersembunyi,
                        onTap: () => setState(() {
                          _konfirmasiTersembunyi = !_konfirmasiTersembunyi;
                        }),
                      ),
                    ),
                  ),
                ),
                GestureDetector(
                  onTap: _sedangDaftar ? null : _handleRegister,
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    decoration: BoxDecoration(
                      color: const Color(0xFF006199),
                      borderRadius: BorderRadius.circular(30),
                    ),
                    child: Center(
                      child: _sedangDaftar
                          ? Container(
                              width: 20,
                              height: 20,
                              child: const CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Text(
                              'Daftar',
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
                    onTap: () => Navigator.pop(context),
                    child: Text.rich(
                      const TextSpan(
                        text: 'Sudah punya akun? ',
                        style: TextStyle(color: Colors.grey, fontSize: 13),
                        children: [
                          TextSpan(
                            text: 'Login',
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
