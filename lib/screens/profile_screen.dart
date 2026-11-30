import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../controllers/auth_controller.dart';
import '../../helpers/auth_session.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  static const String _urlPrivasi =
      'https://adityaridhon.github.io/lexpocket-privacy/';

  final AuthController _authController = AuthController();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    if (AuthSession.currentUserId != null && AuthSession.currentUserProfile == null) {
      setState(() => _isLoading = true);
      await _authController.fetchUserProfile(AuthSession.currentUserId!);
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _handleLogout() async {
    final bool? keluar = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Keluar Akun?'),
          content: const Text(
            'Anda akan keluar dari akun LexPocket. Favorit dan catatan tetap '
            'tersimpan dan bisa diakses saat login kembali.',
            style: TextStyle(fontSize: 14, height: 1.5),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              child: const Text(
                'Keluar',
                style: TextStyle(color: Colors.white),
              ),
            ),
          ],
        );
      },
    );

    if (keluar != true || !mounted) return;

    _authController.logout();
    Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
  }

  Future<void> _konfirmasiBukaKebijakan() async {
    final bool? buka = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Buka Kebijakan Privasi?'),
          content: Text(
            'Anda akan membuka browser menuju:\n\n$_urlPrivasi',
            style: const TextStyle(fontSize: 14, height: 1.5),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF006199),
              ),
              child: const Text(
                'Buka',
                style: TextStyle(color: Colors.white),
              ),
            ),
          ],
        );
      },
    );

    if (buka != true || !mounted) return;

    final bool berhasil = await launchUrl(
      Uri.parse(_urlPrivasi),
      mode: LaunchMode.externalApplication,
    );

    if (!berhasil && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Tidak dapat membuka browser untuk tautan ini.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    double landscapeHori =
        MediaQuery.of(context).padding.left + MediaQuery.of(context).padding.right;
    double lebarLayar = MediaQuery.of(context).size.width - landscapeHori;
    double x = 18.0;
    double lebarTengah = lebarLayar - (2 * x);

    final user = AuthSession.currentUserProfile;

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Header Card Profil
            Container(
              padding: const EdgeInsets.all(24),
              margin: const EdgeInsets.only(top: 50, left: 20, right: 20, bottom: 24),
              width: lebarTengah,
              decoration: const BoxDecoration(
                color: Color(0xFF006199),
                borderRadius: BorderRadius.all(Radius.circular(30)),
              ),
              child: Column(
                children: [
                  Container(
                    width: 70,
                    height: 70,
                    margin: const EdgeInsets.only(bottom: 12),
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white24,
                    ),
                    child: const Icon(Icons.person, size: 40, color: Colors.white),
                  ),
                  Text(
                    user?.nama ?? 'Pengguna LexPocket',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Container(
                    margin: const EdgeInsets.only(top: 4),
                    child: Text(
                      user?.email ?? 'Belum terautentikasi',
                      style: const TextStyle(color: Colors.white70, fontSize: 14),
                    ),
                  ),
                ],
              ),
            ),

            // Card Detail Informasi Akun
            if (_isLoading)
              Container(
                margin: const EdgeInsets.symmetric(vertical: 40),
                child: const CircularProgressIndicator(),
              )
            else
              Container(
                margin: EdgeInsets.symmetric(horizontal: x),
                width: lebarTengah,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.grey.shade300),
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        const Text(
                          'Informasi Akun',
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                        ),
                      ],
                    ),
                    const Divider(height: 24),

                    Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      child: Row(
                        children: [
                          Text(
                            'Nama: ${user?.nama ?? '-'}',
                            style: TextStyle(color: Colors.grey.shade700, fontSize: 13),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      child: Row(
                        children: [
                          Text(
                            'Email: ${user?.email ?? '-'}',
                            style: TextStyle(color: Colors.grey.shade700, fontSize: 13),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

            // Card Privasi & Data
            Container(
              margin: EdgeInsets.only(top: 20, left: x, right: x),
              width: lebarTengah,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.shield_outlined,
                        size: 18,
                        color: Color(0xFF006199),
                      ),
                      Container(
                        margin: const EdgeInsets.only(left: 8),
                        child: const Text(
                          'Privasi & Data',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                      ),
                    ],
                  ),
                  Container(
                    width: double.infinity,
                    margin: const EdgeInsets.only(top: 12),
                    child: Text(
                      'LexPocket hanya menyimpan nama, email, kata sandi '
                      '(terenkripsi), daftar favorit, catatan studi, dan kata '
                      'kunci pencarian. Data disimpan di Supabase melalui '
                      'HTTPS dan tidak dijual atau dibagikan. Metadata '
                      'peraturan diambil dari pasal.id. Favorit dan catatan '
                      'bisa dihapus kapan saja lewat tab Favorit; permintaan '
                      'hapus akun dikirim via email ke pengembang.',
                      style: TextStyle(
                        color: Colors.grey.shade700,
                        fontSize: 13,
                        height: 1.5,
                      ),
                    ),
                  ),
                  GestureDetector(
                    onTap: _konfirmasiBukaKebijakan,
                    child: Container(
                      width: double.infinity,
                      margin: const EdgeInsets.only(top: 14),
                      child: const Text(
                        _urlPrivasi,
                        style: TextStyle(
                          fontSize: 12,
                          color: Color(0xFF006199),
                          decoration: TextDecoration.underline,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Tombol Logout
            Container(
              margin: EdgeInsets.only(top: 30, left: x, right: x, bottom: 40),
              child: GestureDetector(
                onTap: _handleLogout,
                child: Container(
                  width: lebarTengah,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  decoration: BoxDecoration(
                    color: Colors.red.shade50,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.red.shade200),
                  ),
                  child: const Center(
                    child: Text(
                      'Keluar / Logout',
                      style: TextStyle(
                        color: Colors.red,
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}