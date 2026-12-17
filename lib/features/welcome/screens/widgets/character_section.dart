import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class CharacterSection extends StatefulWidget {
  const CharacterSection({super.key});

  @override
  State<CharacterSection> createState() => _CharacterSectionState();
}

class _CharacterSectionState extends State<CharacterSection> {
  int _selectedCharacter = 0;

  final _characterImages = [
    'assets/images/cordelia.png',
    'assets/images/shina.png',
    'assets/images/kiba.png',
  ];

  final _characterNames = [
    'CORDELIA',
    'SHINA',
    'KIBA',
  ];

  // Deskripsi sementara. Silakan ganti dengan lore asli.
  final _characterDescriptions = [
    'Cordelia adalah seorang gadis misterius yang memiliki '
        'masa lalu yang belum sepenuhnya terungkap. '
        'Di balik sikapnya, tersimpan cerita yang menunggu '
        'untuk ditemukan.',
    'Shina adalah sosok yang memiliki kepribadian unik '
        'dan menyimpan berbagai cerita di balik kehidupannya. '
        'Kenali dirinya lebih jauh melalui perjalanan ini.',
    'Kiba adalah karakter dengan kisahnya sendiri. '
        'Ada banyak hal tentang dirinya yang belum diketahui '
        'dan perlahan akan terungkap.',
  ];

  void _showCharacterDescription(int index) {
    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierColor: Colors.black.withOpacity(0.78),
      barrierLabel: 'Tutup deskripsi',
      transitionDuration: const Duration(milliseconds: 350),
      pageBuilder: (dialogContext, animation, secondaryAnimation) {
        final screenSize = MediaQuery.of(dialogContext).size;
        final carouselHeight = math.min(screenSize.height * 0.56, 430.0);
        final cardWidth = screenSize.width * 0.78;

        return Center(
          child: Dialog(
            backgroundColor: Colors.transparent,
            elevation: 0,
            insetPadding: EdgeInsets.zero,
            child: SizedBox(
              width: cardWidth,
              height: carouselHeight,
              child: Container(
                margin: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 12,
                ),
                padding: const EdgeInsets.all(26),
                decoration: const BoxDecoration(
                  image: DecorationImage(
                    image: AssetImage('assets/images/deskripsi.png'),
                    fit: BoxFit.fill,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Flexible(
                          child: Text(
                            _characterNames[index],
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Color(0xFF00E5FF),
                              fontSize: 23,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 3,
                              fontFamily: 'Serif',
                            ),
                          ),
                        ),
                        Transform.scale(
                          scale: 5,
                          child: GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: () => Navigator.of(dialogContext).pop(),
                            child: SizedBox(
                              width: 48,
                              height: 48,
                              child: Center(
                                child: Image.asset(
                                  'assets/images/tombol_keluar.png',
                                  width: 48,
                                  height: 48,
                                  fit: BoxFit.contain,
                                  filterQuality: FilterQuality.high,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Container(
                      width: 55,
                      height: 2,
                      color: const Color(0xFF00E5FF),
                    ),
                    const SizedBox(height: 22),
                    Expanded(
                      child: SingleChildScrollView(
                        child: Text(
                          _characterDescriptions[index],
                          textAlign: TextAlign.left,
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 14,
                            height: 1.9,
                            letterSpacing: 0.4,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
      transitionBuilder: (context, animation, secondaryAnimation, child) {
        final curvedAnimation = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
          reverseCurve: Curves.easeInCubic,
        );
        return FadeTransition(
          opacity: curvedAnimation,
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.85, end: 1.0).animate(curvedAnimation),
            child: child,
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;

    return SizedBox.expand(
      child: Padding(
        padding: EdgeInsets.only(
          left: 0,
          right: 0,
          top: MediaQuery.of(context).padding.top + 75,
          bottom: 0,
        ),
        child: Column(
          children: [
            Expanded(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 450),
                switchInCurve: Curves.easeOut,
                switchOutCurve: Curves.easeIn,
                transitionBuilder: (child, animation) {
                  return FadeTransition(
                    opacity: animation,
                    child: ScaleTransition(
                      scale: Tween<double>(begin: 0.95, end: 1.0)
                          .animate(animation),
                      child: child,
                    ),
                  );
                },
                child: Image.asset(
                  _characterImages[_selectedCharacter],
                  key: ValueKey(_selectedCharacter),
                  width: double.infinity,
                  height: double.infinity,
                  fit: BoxFit.contain,
                ),
              ),
            ),
            const SizedBox(height: 12),
            Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: -10,
                  child: Transform.translate(
                    offset: const Offset(0, -10),
                    child: SizedBox(
                      width: double.infinity,
                      height: 720,
                      child: Image.asset(
                        'assets/images/bg_char.png',
                        fit: BoxFit.fill,
                      ),
                    ),
                  ),
                ),
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.fromLTRB(
                    (screenSize.width * 0.045).clamp(12.0, 28.0).toDouble(),
                    (screenSize.height * 0.04).clamp(18.0, 42.0).toDouble(),
                    (screenSize.width * 0.045).clamp(12.0, 28.0).toDouble(),
                    (screenSize.height * 0.04).clamp(18.0, 42.0).toDouble(),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Align(
                              alignment: const Alignment(-1, 0),
                              child: AnimatedSwitcher(
                                duration: const Duration(milliseconds: 300),
                                transitionBuilder: (child, animation) {
                                  return FadeTransition(
                                    opacity: animation,
                                    child: SlideTransition(
                                      position: Tween<Offset>(
                                        begin: const Offset(0.25, 0),
                                        end: Offset.zero,
                                      ).animate(
                                        CurvedAnimation(
                                          parent: animation,
                                          curve: Curves.easeOutCubic,
                                        ),
                                      ),
                                      child: child,
                                    ),
                                  );
                                },
                                child: Text(
                                  _characterNames[_selectedCharacter],
                                  key: ValueKey(_selectedCharacter),
                                  style: GoogleFonts.playfairDisplay(
                                    color: const Color(0xFF00E5FF),
                                    fontSize: 19,
                                    fontWeight: FontWeight.bold,
                                    letterSpacing: 3,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          SizedBox(
                            width: 110,
                            height: 46,
                            child: InkWell(
                              onTap: () {
                                _showCharacterDescription(_selectedCharacter);
                              },
                              child: Transform.translate(
                                offset: const Offset(605, -2),
                                child: Transform.scale(
                                  scale: 12,
                                  alignment: Alignment.centerRight,
                                  child: Image.asset(
                                    'assets/images/tombol_deskripsi.png',
                                    height: 46,
                                    width: 120,
                                    fit: BoxFit.contain,
                                    filterQuality: FilterQuality.high,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      Container(
                        width: double.infinity,
                        height: 1,
                        color: const Color(0x4400E5FF),
                      ),
                      const SizedBox(height: 18),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(3, (index) {
                          final bool selected = _selectedCharacter == index;

                          return GestureDetector(
                            onTap: () {
                              setState(() {
                                _selectedCharacter = index;
                              });
                            },
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 300),
                              margin: const EdgeInsets.symmetric(
                                horizontal: 12,
                              ),
                              width: 55,
                              height: 55,
                              padding: const EdgeInsets.all(2),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: selected
                                      ? const Color(0xFF00E5FF)
                                      : Colors.white38,
                                  width: selected ? 2.5 : 1,
                                ),
                                boxShadow: selected
                                    ? [
                                        BoxShadow(
                                          color: const Color(0xFF00E5FF)
                                              .withOpacity(0.4),
                                          blurRadius: 12,
                                        ),
                                      ]
                                    : [],
                              ),
                              child: ClipOval(
                                child: Image.asset(
                                  _characterImages[index],
                                  fit: BoxFit.cover,
                                ),
                              ),
                            ),
                          );
                        }),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
