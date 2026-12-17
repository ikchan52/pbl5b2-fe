import 'dart:math' as math;
import 'package:flutter/material.dart';

class FeatureCarouselSection extends StatefulWidget {
  final int pageIndex;
  final bool ignorePointer;
  final double opacity;

  const FeatureCarouselSection({
    super.key,
    required this.pageIndex,
    required this.ignorePointer,
    required this.opacity,
  });

  @override
  State<FeatureCarouselSection> createState() =>
      _FeatureCarouselSectionState();
}

class _FeatureCarouselSectionState extends State<FeatureCarouselSection> {
  final PageController _pageController = PageController(
    viewportFraction: 0.78,
  );
  int _currentCard = 0;

  final _cardsPage3 = [
    {
      'number': '01',
      'title': 'Pilih Volume',
      'description': 'Pilih 600ml, 1L, atau custom',
      'icon': Icons.auto_awesome,
    },
    {
      'number': '02',
      'title': 'Bayar QRIS',
      'description': 'Scan QR dengan e-wallet favorit.',
      'icon': Icons.waves,
    },
    {
      'number': '03',
      'title': 'Ambil Air',
      'description': 'Masukkan kode dan ambil air.',
      'icon': Icons.anchor,
    },
  ];

  final _cardsPage4 = [
    {
      'number': '01',
      'title': 'Ramah Lingkungan',
      'description': 'Mengurangi botol plastik.',
      'icon': Icons.water_drop,
    },
    {
      'number': '02',
      'title': 'Cepat & Praktis',
      'description': 'Transaksi cepat dan efisien dengan harga terjangkau.',
      'icon': Icons.eco,
    },
    {
      'number': '03',
      'title': 'Aman & Terpercaya',
      'description': 'Sistem terenkripsi & aman.',
      'icon': Icons.savings,
    },
  ];

  dynamic get _cards => widget.pageIndex == 4 ? _cardsPage4 : _cardsPage3;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Widget _buildCard(int index) {
    final card = _cards[index];

    return Container(
      margin: const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 12,
      ),
      padding: const EdgeInsets.all(26),
      decoration: const BoxDecoration(
        image: DecorationImage(
          image: AssetImage('assets/images/carousel_card.png'),
          fit: BoxFit.fill,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                card['number'],
                style: const TextStyle(
                  color: Color(0xFF00E5FF),
                  fontSize: 14,
                  letterSpacing: 4,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Icon(
                Icons.arrow_outward,
                color: Colors.white54,
                size: 20,
              ),
            ],
          ),
          const Spacer(),
          Container(
            width: 75,
            height: 75,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: const Color(0xFF00E5FF).withOpacity(0.10),
              border: Border.all(
                color: const Color(0xFF00E5FF).withOpacity(0.45),
              ),
            ),
            child: Icon(
              card['icon'],
              size: 36,
              color: const Color(0xFF00E5FF),
            ),
          ),
          const SizedBox(height: 28),
          Text(
            card['title'],
            style: const TextStyle(
              color: Colors.white,
              fontSize: 23,
              fontWeight: FontWeight.bold,
              letterSpacing: 3,
              fontFamily: 'Serif',
            ),
          ),
          const SizedBox(height: 12),
          Text(
            card['description'],
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 14,
              height: 1.7,
              letterSpacing: 0.5,
            ),
          ),
          const Spacer(),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);
    final screenHeight = mediaQuery.size.height;
    final topPadding = mediaQuery.padding.top;
    final cards = _cards;

    return Center(
      child: IgnorePointer(
        ignoring: widget.ignorePointer,
        child: Opacity(
          opacity: widget.opacity,
          child: Padding(
            padding: EdgeInsets.only(
              top: topPadding + 75,
              bottom: 15,
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SizedBox(
                  height: math.min(screenHeight * 0.56, 430.0),
                  child: PageView.builder(
                    controller: _pageController,
                    itemCount: cards.length,
                    onPageChanged: (index) {
                      setState(() {
                        _currentCard = index;
                      });
                    },
                    itemBuilder: (context, index) => _buildCard(index),
                  ),
                ),
                const SizedBox(height: 18),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(cards.length, (index) {
                    final bool selected = _currentCard == index;

                    return AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      margin: const EdgeInsets.symmetric(horizontal: 5),
                      width: selected ? 25 : 7,
                      height: 7,
                      decoration: BoxDecoration(
                        color: selected
                            ? const Color(0xFF00E5FF)
                            : Colors.white30,
                        borderRadius: BorderRadius.circular(10),
                      ),
                    );
                  }),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
