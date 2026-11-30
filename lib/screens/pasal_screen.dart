import 'dart:async';
import 'package:flutter/material.dart';
import '../controllers/pasal_controller.dart';
import '../helpers/auth_session.dart';
import '../models/pasal_model.dart';
import '../widgets/banner_promo.dart';
import '../widgets/card_pasal.dart';

class PasalScreen extends StatefulWidget {
  const PasalScreen({super.key, this.onBukaFavorit});

  final VoidCallback? onBukaFavorit;

  @override
  State<PasalScreen> createState() => _PasalScreenState();
}

class _PasalScreenState extends State<PasalScreen> {
  static const List<Map<String, String>> _typeFilters = [
    {'label': 'Semua', 'value': ''},
    {'label': 'UU', 'value': 'uu'},
    {'label': 'PP', 'value': 'pp'},
    {'label': 'PERPRES', 'value': 'perpres'},
    {'label': 'PERPPU', 'value': 'perppu'},
    {'label': 'UUD 1945', 'value': 'uud'},
    {'label': 'Putusan MK', 'value': 'putusan_mk'},
    {'label': 'PERMEN', 'value': 'permen'},
  ];

  // Nilai chip selain "Semua", dipakai untuk menggabungkan feed semua jenis.
  static final List<String> _jenisSemua = [
    for (final filter in _typeFilters)
      if (filter['value']!.isNotEmpty) filter['value']!,
  ];

  final PasalController _pasalController = PasalController();
  final TextEditingController _searchController = TextEditingController();
  // Lazy agar state lama hasil hot reload tetap jalan (field baru terbaca undefined).
  FocusNode? _searchFocusNode;
  FocusNode get _searchFocus =>
      _searchFocusNode ??= (FocusNode()..addListener(() => setState(() {})));
  Timer? _debounce;

  List<PasalModel> _listPasal = [];
  bool _isLoading = true;
  String _errorMessage = '';
  String _selectedType = '';

  String get _namaPengguna =>
      AuthSession.currentUserProfile?.nama ?? 'Pengguna';

  @override
  void initState() {
    super.initState();
    _loadPasalData();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    _searchFocusNode?.dispose();
    super.dispose();
  }

  Future<void> _loadPasalData() async {
    setState(() {
      _isLoading = true;
      _errorMessage = '';
    });

    final String query = _searchController.text.trim();

    try {
      final List<PasalModel> data;
      if (query.isNotEmpty) {
        data = await _pasalController.searchLaws(
          query: query,
          limit: 15,
          type: _selectedType,
        );
      } else if (_selectedType.isEmpty) {
        data = await _pasalController.fetchLawsSemua(
          jenis: _jenisSemua,
          limit: 15,
        );
      } else {
        data = await _pasalController.fetchLaws(
          limit: 15,
          type: _selectedType,
        );
      }

      if (!mounted) return;
      setState(() {
        _listPasal = data;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = e.toString().replaceFirst('Exception: ', '');
        _isLoading = false;
      });
    }
  }

  void _onSearchChanged(String value) {
    setState(() {});
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), _loadPasalData);
  }

  void _onSearchSubmitted(String value) {
    _debounce?.cancel();
    _loadPasalData();
  }

  void _clearSearch() {
    _debounce?.cancel();
    _searchController.clear();
    _loadPasalData();
  }

  void _onSelectType(String typeValue) {
    if (_selectedType == typeValue) return;
    setState(() => _selectedType = typeValue);
    _loadPasalData();
  }

  Widget _buildSearchBar() {
    return Container(
      margin: const EdgeInsets.only(left: 20, right: 20, bottom: 20),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xFFF4F4F5),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: _searchFocus.hasFocus
              ? const Color(0xFF006199)
              : Colors.grey.shade200,
        ),
      ),
      child: Row(
        children: [
          Container(
            margin: const EdgeInsets.only(right: 10),
            child: const Icon(Icons.search, color: Colors.grey, size: 20),
          ),
          Expanded(
            child: TextField(
              controller: _searchController,
              focusNode: _searchFocus,
              textInputAction: TextInputAction.search,
              onChanged: _onSearchChanged,
              onSubmitted: _onSearchSubmitted,
              decoration: const InputDecoration(
                hintText: 'Cari nomor, tahun, atau judul...',
                hintStyle: TextStyle(color: Colors.grey, fontSize: 14),
                border: InputBorder.none,
                isDense: true,
                contentPadding: EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ),
          if (_searchController.text.isNotEmpty)
            GestureDetector(
              onTap: _clearSearch,
              child: Container(
                padding: const EdgeInsets.only(left: 8),
                child: const Icon(Icons.close, color: Colors.grey, size: 20),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildFilterJenis() {
    return Container(
      margin: const EdgeInsets.only(bottom: 18),
      child: Column(
        children: [
          Container(
            width: double.infinity,
            margin: const EdgeInsets.only(left: 20, right: 20, bottom: 10),
            child: const Text(
              'Jenis Peraturan',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: Colors.black87,
              ),
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                for (final filter in _typeFilters)
                  GestureDetector(
                    onTap: () => _onSelectType(filter['value']!),
                    child: Container(
                      margin: const EdgeInsets.only(right: 8),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 9,
                      ),
                      decoration: BoxDecoration(
                        color: _selectedType == filter['value']
                            ? const Color(0xFF006199)
                            : Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: _selectedType == filter['value']
                              ? const Color(0xFF006199)
                              : Colors.grey.shade300,
                        ),
                      ),
                      child: Text(
                        filter['label']!,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: _selectedType == filter['value']
                              ? Colors.white
                              : Colors.black87,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDaftarPasal() {
    if (_isLoading) {
      return Container(
        margin: const EdgeInsets.symmetric(vertical: 40),
        child: const Center(
          child: CircularProgressIndicator(color: Color(0xFF006199)),
        ),
      );
    }

    if (_errorMessage.isNotEmpty) {
      return Container(
        margin: const EdgeInsets.symmetric(vertical: 40, horizontal: 20),
        child: Text(
          _errorMessage,
          textAlign: TextAlign.center,
          style: const TextStyle(color: Colors.red),
        ),
      );
    }

    if (_listPasal.isEmpty) {
      return Container(
        margin: const EdgeInsets.symmetric(vertical: 40, horizontal: 20),
        child: const Text(
          'Tidak ada peraturan yang ditemukan.',
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.grey),
        ),
      );
    }

    return Column(
      children: [
        for (final PasalModel pasal in _listPasal)
          CardPasal(
            jenis: pasal.type,
            nomor: pasal.number,
            tahun: pasal.year,
            status: pasal.status,
            judul: pasal.title,
            cuplikan: pasal.snippet,
            onTap: () {
              Navigator.pushNamed(
                context,
                '/detail_pasal',
                arguments: {
                  'type': pasal.type,
                  'raw_type': pasal.rawType,
                  'number': pasal.number,
                  'year': pasal.year,
                  'status': pasal.status,
                  'title': pasal.title,
                  'frbr_uri': pasal.frbrUri,
                  'url': pasal.url,
                },
              );
            },
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool isSearching = _searchController.text.trim().isNotEmpty;
    final String judulDaftar = isSearching
        ? 'Hasil Pencarian (${_listPasal.length})'
        : 'Peraturan Terbaru';

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _loadPasalData,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: Column(
              children: [
                Container(
                  width: double.infinity,
                  margin: const EdgeInsets.fromLTRB(20, 28, 20, 20),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          children: [
                            Container(
                              width: double.infinity,
                              margin: const EdgeInsets.only(bottom: 1),
                              child: const Text(
                                'Selamat datang,',
                                style: TextStyle(
                                  color: Colors.grey,
                                  fontSize: 13,
                                  fontStyle: FontStyle.italic
                                ),
                              ),
                            ),
                            Container(
                              width: double.infinity,
                              child: Text(
                                _namaPengguna,
                                style: const TextStyle(
                                  color: Colors.black,
                                  fontSize: 23,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        margin: const EdgeInsets.only(left: 16),
                        child: Image.asset(
                          'assets/logo-transparent.png',
                          width: 48,
                          height: 48,
                          color: const Color(0xFF006199),
                        ),
                      ),
                    ],
                  ),
                ),
                _buildSearchBar(),
                Container(
                  margin: const EdgeInsets.only(left: 20, right: 20, bottom: 18),
                  child: BannerPromo(
                    judul: 'Pelajari hukum dari satu genggaman',
                    labelTombol: 'Favoritmu',
                    onTap: widget.onBukaFavorit,
                  ),
                ),
                _buildFilterJenis(),
                Container(
                  width: double.infinity,
                  margin: const EdgeInsets.fromLTRB(20, 0, 20, 12),
                  child: Text(
                    judulDaftar,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                _buildDaftarPasal(),
                Container(margin: const EdgeInsets.only(bottom: 40)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
