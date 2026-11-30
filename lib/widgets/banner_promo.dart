import 'package:flutter/material.dart';

class BannerPromo extends StatelessWidget {
  const BannerPromo({
    super.key,
    required this.judul,
    this.labelTombol,
    this.onTap,
  });

  final String judul;
  final String? labelTombol;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 18, 10, 0),
      decoration: BoxDecoration(
        color: const Color(0xFF006199),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          Expanded(
            child: Container(
              padding: const EdgeInsets.only(bottom: 18, right: 8),
              child: Column(
                children: [
                  Container(
                    width: double.infinity,
                    child: Text(
                      judul,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.w700,
                        height: 1.35,
                      ),
                    ),
                  ),
                  if (labelTombol != null)
                    Container(
                      width: double.infinity,
                      margin: const EdgeInsets.only(top: 14),
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: GestureDetector(
                          onTap: onTap,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 18,
                              vertical: 9,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              labelTombol!,
                              style: const TextStyle(
                                color: Color(0xFF006199),
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          Image.asset(
            'assets/homecard.png',
            width: 135,
            height: 165,
            fit: BoxFit.contain,
            alignment: Alignment.bottomCenter,
          ),
        ],
      ),
    );
  }
}
