import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import '../controllers/favorit_controller.dart';
import '../helpers/auth_session.dart';
import '../models/favorit_model.dart';

class DetailPasalScreen extends StatefulWidget {
  const DetailPasalScreen({super.key});

  @override
  State<DetailPasalScreen> createState() => _DetailPasalScreenState();
}

class _DetailPasalScreenState extends State<DetailPasalScreen> {
  static const int _minCatatan = FavoritModel.minCatatan;
  static const int _maxCatatan = FavoritModel.maxCatatan;

  final FavoritController _favoritController = FavoritController();
  bool _isFavorited = false;
  bool _sedangProses = false;
  bool _sudahCekBookmark = false;
  final TextEditingController _catatanController = TextEditingController();

  Color _getStatusColor(String status) {
    final s = status.toLowerCase();
    if (s == 'berlaku' || s == 'tetap') return Colors.green;
    if (s == 'diubah') return Colors.orange;
    if (s == 'dicabut') return Colors.red;
    return Colors.grey;
  }

  String _resolvePasalUrl(Map? args) {
    final String rawUrl = (args?['url'] ?? '').toString().trim();
    if (rawUrl.isNotEmpty) return rawUrl;

    final String frbrUri = (args?['frbr_uri'] ?? '').toString().trim();
    if (frbrUri.startsWith('/')) {
      return 'https://pasal.id$frbrUri';
    }

    return 'https://pasal.id';
  }

  String _resolveFrbrUri(Map? args) {
    final String frbrUri = (args?['frbr_uri'] ?? '').toString().trim();
    if (frbrUri.isNotEmpty) return frbrUri;

    final String url = (args?['url'] ?? '').toString().trim();
    if (url.isNotEmpty) return url;

    final String rawType =
        (args?['raw_type'] ?? args?['type'] ?? '-').toString();
    final String year = (args?['year'] ?? '-').toString();
    final String number = (args?['number'] ?? '-').toString();
    return '$rawType/$year/$number';
  }

  String _resolveNamaDokumen(Map? args) {
    final String jenis = (args?['type'] ?? '-').toString();
    final String nomor = (args?['number'] ?? '-').toString();
    final String tahun = (args?['year'] ?? '-').toString();
    final String judul = (args?['title'] ?? 'Tanpa Judul').toString();
    return '[$jenis] $nomor/$tahun - $judul';
  }

  Future<void> _bukaUrlResmi(String urlString) async {
    final Uri? uri = Uri.tryParse(urlString);
    if (uri == null) {
      _tampilkanPesan('Format tautan tidak valid.');
      return;
    }

    final bool berhasil = await launchUrl(
      uri,
      mode: LaunchMode.externalApplication,
    );

    if (!berhasil && mounted) {
      _tampilkanPesan('Tidak dapat membuka browser untuk tautan ini.');
    }
  }

  Future<void> _konfirmasiBukaUrl(String urlString) async {
    final bool? buka = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Buka Tautan?'),
          content: Text(
            'Anda akan membuka browser menuju:\n\n$urlString',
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
    await _bukaUrlResmi(urlString);
  }

  void _salinUrl(String urlString) {
    Clipboard.setData(ClipboardData(text: urlString));
    _tampilkanPesan('Tautan pasal.id berhasil disalin');
  }

  void _tampilkanPesan(String pesan) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(pesan),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_sudahCekBookmark) return;
    _sudahCekBookmark = true;
    _cekBookmarkTersimpan();
  }

  Future<void> _cekBookmarkTersimpan() async {
    if (!AuthSession.isLoggedIn) return;

    final args = ModalRoute.of(context)?.settings.arguments as Map?;

    try {
      final FavoritModel? favorit =
          await _favoritController.getBookmarkByUri(_resolveFrbrUri(args));
      if (favorit == null || !mounted) return;

      setState(() {
        _isFavorited = true;
        _catatanController.text = favorit.catatanStudi;
      });
    } catch (_) {
      // Status favorit opsional, kegagalan jaringan tidak menghalangi halaman.
    }
  }

  Future<void> _bukaDialogFavorit() async {
    if (_sedangProses) return;

    if (!AuthSession.isLoggedIn) {
      _tampilkanPesan('Silakan login untuk menyimpan favorit.');
      return;
    }

    final args = ModalRoute.of(context)?.settings.arguments as Map?;
    final String frbrUri = _resolveFrbrUri(args);
    final String namaDokumen = _resolveNamaDokumen(args);

    if (_isFavorited) return;

    String pesanError = '';

    final bool? disimpan = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (dialogContext, setStateDialog) {
            return AlertDialog(
              title: const Text('Simpan ke Favorit'),
              content: TextField(
                controller: _catatanController,
                maxLength: _maxCatatan,
                maxLines: 3,
                decoration: InputDecoration(
                  hintText:
                      'Tulis catatan pasal (minimal $_minCatatan karakter)...',
                  border: const OutlineInputBorder(),
                  errorText: pesanError.isEmpty ? null : pesanError,
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext, false),
                  child: const Text('Batal'),
                ),
                ElevatedButton(
                  onPressed: () {
                    final String catatan = _catatanController.text.trim();

                    if (catatan.length < _minCatatan) {
                      setStateDialog(() {
                        pesanError = 'Catatan minimal $_minCatatan karakter.';
                      });
                      return;
                    }

                    if (catatan.length > _maxCatatan) {
                      setStateDialog(() {
                        pesanError = 'Catatan maksimal $_maxCatatan karakter.';
                      });
                      return;
                    }

                    _catatanController.text = catatan;
                    Navigator.pop(dialogContext, true);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF006199),
                  ),
                  child: const Text(
                    'Simpan',
                    style: TextStyle(color: Colors.white),
                  ),
                ),
              ],
            );
          },
        );
      },
    );

    if (disimpan != true || !mounted) return;

    setState(() {
      _sedangProses = true;
    });

    try {
      await _favoritController.addBookmark(
        frbrUri: frbrUri,
        namaDokumen: namaDokumen,
        catatanStudi: _catatanController.text,
      );
      if (!mounted) return;

      setState(() {
        _isFavorited = true;
      });
      _tampilkanPesan('Pasal disimpan ke favorit');
    } catch (e) {
      _tampilkanPesan('Gagal menyimpan favorit: $e');
    } finally {
      if (mounted) {
        setState(() {
          _sedangProses = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _catatanController.dispose();
    super.dispose();
  }

  Widget _buildCard(Widget child) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: child,
    );
  }

  Widget _buildMetadataCard({
    required String jenis,
    required String nomor,
    required String tahun,
    required String status,
  }) {
    final Color statusColor = _getStatusColor(status);

    return _buildCard(
      Wrap(
        spacing: 10,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey.shade400),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              jenis,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          Text(
            '$nomor/$tahun',
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 14,
              color: Colors.black87,
              fontWeight: FontWeight.w600,
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: statusColor.withValues(alpha: 0.1),
              border: Border.all(color: statusColor.withValues(alpha: 0.5)),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Text(
              status.toUpperCase(),
              style: TextStyle(
                fontSize: 11,
                color: statusColor,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildJudulCard(String judul, String isiLengkap) {
    return _buildCard(
      Column(
        children: [
          Container(
            width: double.infinity,
            child: const Text(
              'Judul',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: Colors.grey,
              ),
            ),
          ),
          Container(
            width: double.infinity,
            margin: const EdgeInsets.only(top: 6),
            child: Text(
              judul,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                height: 1.4,
              ),
            ),
          ),
          // Container(
          //   width: double.infinity,
          //   margin: const EdgeInsets.only(top: 12),
          //   child: Text(
          //     isiLengkap,
          //     style: TextStyle(
          //       fontSize: 14,
          //       color: Colors.grey.shade700,
          //       height: 1.6,
          //     ),
          //   ),
          // ),
        ],
      ),
    );
  }

  Widget _buildSumberCard(String pasalUrl) {
    return _buildCard(
      Column(
        children: [
          Row(
            children: [
              Container(
                margin: const EdgeInsets.only(right: 8),
                child: const Icon(
                  Icons.language,
                  size: 18,
                  color: Color(0xFF006199),
                ),
              ),
              Expanded(
                child: const Text(
                  'Sumber Dokumen Resmi',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                ),
              ),
              GestureDetector(
                onTap: () => _salinUrl(pasalUrl),
                child: Container(
                  padding: const EdgeInsets.all(4),
                  child: const Icon(
                    Icons.copy_rounded,
                    size: 18,
                    color: Color(0xFF006199),
                  ),
                ),
              ),
            ],
          ),
          GestureDetector(
            onTap: () => _konfirmasiBukaUrl(pasalUrl),
            child: Container(
              width: double.infinity,
              margin: const EdgeInsets.only(top: 8),
              child: Text(
                pasalUrl,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 12,
                  color: Color(0xFF006199),
                  decoration: TextDecoration.underline,
                ),
              ),
            ),
          ),
          GestureDetector(
            onTap: () => _konfirmasiBukaUrl(pasalUrl),
            child: Container(
              width: double.infinity,
              margin: const EdgeInsets.only(top: 14),
              padding: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: const Text(
                'Buka Naskah Lengkap di pasal.id',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTopBar() {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Container(
              padding: const EdgeInsets.all(4),
              child: const Icon(
                Icons.arrow_back,
                color: Colors.black87,
              ),
            ),
          ),
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: const Text(
                'Detail Peraturan',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
            ),
          ),
          GestureDetector(
            onTap: _isFavorited ? null : _bukaDialogFavorit,
            child: Container(
              padding: const EdgeInsets.all(4),
              child: Icon(
                _isFavorited ? Icons.favorite : Icons.favorite_border,
                color: _isFavorited
                    ? const Color(0xFF006199)
                    : Colors.black87,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTombolFavorit() {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 14),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(
          top: BorderSide(color: Colors.grey.shade300, width: 1),
        ),
      ),
      child: GestureDetector(
        onTap: _isFavorited || _sedangProses ? null : _bukaDialogFavorit,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            color: _isFavorited ? Colors.grey.shade200 : const Color(0xFF006199),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Text(
            _isFavorited ? 'Tersimpan di Favorit' : 'Simpan ke Favorit',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: _isFavorited ? Colors.grey.shade600 : Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final args = ModalRoute.of(context)?.settings.arguments as Map?;

    final String jenis = (args?['type'] ?? 'Undef').toString();
    final String nomor = (args?['number'] ?? '-').toString();
    final String tahun = (args?['year'] ?? '-').toString();
    final String status = (args?['status'] ?? '-').toString();
    final String judul = (args?['title'] ?? 'Judul Tidak Tersedia').toString();
    final String isiLengkap = (args?['isi_lengkap'] ??
            'Naskah lengkap peraturan tersedia melalui portal resmi pasal.id.')
        .toString();
    final String pasalUrl = _resolvePasalUrl(args);

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      body: SafeArea(
        child: Column(
          children: [
            _buildTopBar(),
            Expanded(
              child: SingleChildScrollView(
                child: Container(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                  child: Column(
                    children: [
                      _buildMetadataCard(
                        jenis: jenis,
                        nomor: nomor,
                        tahun: tahun,
                        status: status,
                      ),
                      _buildJudulCard(judul, isiLengkap),
                      _buildSumberCard(pasalUrl),
                    ],
                  ),
                ),
              ),
            ),
            _buildTombolFavorit(),
          ],
        ),
      ),
    );
  }
}
