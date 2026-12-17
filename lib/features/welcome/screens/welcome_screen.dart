import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'widgets/auth_modals.dart';
import 'widgets/character_section.dart';
import 'widgets/feature_carousel_section.dart';
import 'widgets/wave_animation.dart';
import 'widgets/welcome_top_bar.dart';

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen>
    with SingleTickerProviderStateMixin {
  final ScrollController _scrollController = ScrollController();
  double _scrollOffset = 0.0;
  late AnimationController _waveController;

  @override
  void initState() {
    super.initState();
    _waveController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 8),
    )..repeat();
    _scrollController.addListener(_handleScroll);
  }

  void _handleScroll() {
    if (!_scrollController.hasClients) return;
    final newOffset = _scrollController.offset;
    if (newOffset != _scrollOffset && mounted) {
      setState(() {
        _scrollOffset = newOffset;
      });
    }
  }

  void _handleContentDragUpdate(DragUpdateDetails details) {
    if (!_scrollController.hasClients) return;
    final position = _scrollController.position;
    final nextOffset = (_scrollController.offset - details.delta.dy).clamp(
      position.minScrollExtent,
      position.maxScrollExtent,
    );
    _scrollController.jumpTo(nextOffset.toDouble());
  }

  void _handleContentDragEnd(DragEndDetails details) {
    if (!_scrollController.hasClients) return;
    final position = _scrollController.position;
    final velocity = -details.velocity.pixelsPerSecond.dy;
    final targetOffset = (_scrollController.offset + velocity * 0.12)
        .clamp(position.minScrollExtent, position.maxScrollExtent)
        .toDouble();

    if ((targetOffset - _scrollController.offset).abs() < 1) return;

    _scrollController.animateTo(
      targetOffset,
      duration: const Duration(milliseconds: 220),
      curve: Curves.decelerate,
    );
  }

  void _handleContentPointerSignal(PointerSignalEvent event) {
    if (!_scrollController.hasClients) return;
    if (event is PointerScrollEvent) {
      final position = _scrollController.position;
      final nextOffset = (_scrollController.offset + event.scrollDelta.dy)
          .clamp(position.minScrollExtent, position.maxScrollExtent);

      if (nextOffset != _scrollController.offset) {
        _scrollController.jumpTo(nextOffset.toDouble());
      }
    }
  }

  void _handleContentPanZoomUpdate(PointerPanZoomUpdateEvent event) {
    if (!_scrollController.hasClients) return;
    final position = _scrollController.position;
    final nextOffset = (_scrollController.offset - event.panDelta.dy)
        .clamp(position.minScrollExtent, position.maxScrollExtent);
    _scrollController.jumpTo(nextOffset.toDouble());
  }

  @override
  void dispose() {
    _scrollController.removeListener(_handleScroll);
    _scrollController.dispose();
    _waveController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final screenWidth = MediaQuery.of(context).size.width;
    final topPadding = MediaQuery.of(context).padding.top;

    final double totalScrollSpace = screenHeight * 10.0;
    final double rawProgress =
        (_scrollOffset / (screenHeight * 3.0)).clamp(0.0, 1.0);
    final double rawProgress3 =
        ((_scrollOffset - (screenHeight * 3.0)) / (screenHeight * 3.0))
            .clamp(0.0, 1.0);
    final double rawProgress4 =
        ((_scrollOffset - (screenHeight * 6.0)) / (screenHeight * 3.0))
            .clamp(0.0, 1.0);

    final double firstZoom =
        1.0 + (smoothStep((rawProgress / 0.65).clamp(0.0, 1.0)) * 0.12);
    final double secondZoom = 1.12 -
        (smoothStep(((rawProgress - 0.65) / 0.35).clamp(0.0, 1.0)) * 0.12);
    final double thirdZoom = 1.12 -
        (smoothStep(((rawProgress3 - 0.65) / 0.35).clamp(0.0, 1.0)) * 0.12);
    final double fourthZoom = 1.12 -
        (smoothStep(((rawProgress4 - 0.65) / 0.35).clamp(0.0, 1.0)) * 0.12);

    final double heightFactor = smoothStep(rawProgress) * 1.5;
    final double heightFactor3 = smoothStep(rawProgress3) * 1.5;
    final double heightFactor4 = smoothStep(rawProgress4) * 1.5;

    final double secondFade =
        smoothStep(((rawProgress - 0.65) / 0.35).clamp(0.0, 1.0));
    final double thirdFade =
        smoothStep(((rawProgress3 - 0.65) / 0.35).clamp(0.0, 1.0));
    final double fourthFade =
        smoothStep(((rawProgress4 - 0.65) / 0.35).clamp(0.0, 1.0));
    final double thirdCarouselExitFade =
        1.0 - smoothStep((rawProgress4 / 0.5).clamp(0.0, 1.0));

    final double underwaterTop = screenHeight * 0.46;
    final double headerTop = topPadding + 24.0;

    final double underwaterFade =
        smoothStep(((rawProgress - 0.45) / 0.13).clamp(0.0, 1.0));
    final double titleMovement =
        smoothStep(((rawProgress - 0.62) / 0.24).clamp(0.0, 1.0));
    final double titleTop =
        underwaterTop + (headerTop - underwaterTop) * titleMovement;
    final double underwaterLayerOpacity =
        underwaterFade * 0.42 * (1.0 - titleMovement);

    final double underwaterFade3 =
        smoothStep(((rawProgress3 - 0.45) / 0.13).clamp(0.0, 1.0));
    final double titleMovement3 =
        smoothStep(((rawProgress3 - 0.62) / 0.24).clamp(0.0, 1.0));
    final double titleTop3 =
        underwaterTop + (headerTop - underwaterTop) * titleMovement3;
    final double underwaterLayerOpacity3 =
        underwaterFade3 * 0.42 * (1.0 - titleMovement3);

    final double underwaterFade4 =
        smoothStep(((rawProgress4 - 0.45) / 0.13).clamp(0.0, 1.0));
    final double titleMovement4 =
        smoothStep(((rawProgress4 - 0.62) / 0.24).clamp(0.0, 1.0));
    final double titleTop4 =
        underwaterTop + (headerTop - underwaterTop) * titleMovement4;
    final double underwaterLayerOpacity4 =
        underwaterFade4 * 0.42 * (1.0 - titleMovement4);

    return Scaffold(
      backgroundColor: const Color(0xFF040810),
      body: Stack(
        children: [
          Positioned.fill(
            child: Listener(
              onPointerSignal: _handleContentPointerSignal,
              onPointerPanZoomUpdate: _handleContentPanZoomUpdate,
              child: GestureDetector(
                behavior: HitTestBehavior.translucent,
                onVerticalDragUpdate: _handleContentDragUpdate,
                onVerticalDragEnd: _handleContentDragEnd,
                child: Stack(
                  children: [
                    SingleChildScrollView(
                      controller: _scrollController,
                      physics: const PageScrollPhysics(
                        parent: ClampingScrollPhysics(),
                      ),
                      child: SizedBox(
                        height: totalScrollSpace,
                        width: screenWidth,
                      ),
                    ),
                    Positioned.fill(
                      child: IgnorePointer(
                        child: Transform.scale(
                          scale: fourthZoom,
                          child: Image.asset(
                            'assets/images/bg4.jpeg',
                            width: double.infinity,
                            height: double.infinity,
                            fit: BoxFit.cover,
                            alignment: Alignment.center,
                            filterQuality: FilterQuality.high,
                          ),
                        ),
                      ),
                    ),
                    Positioned.fill(
                      child: IgnorePointer(
                        child: AnimatedBuilder(
                          animation: _waveController,
                          builder: (context, child) {
                            return ClipPath(
                              clipper: WaveAboveClipper(
                                heightFactor: heightFactor4,
                                animationValue: _waveController.value,
                              ),
                              child: Transform.scale(
                                scale: thirdZoom,
                                child: Image.asset(
                                  'assets/images/bg3.jpeg',
                                  width: double.infinity,
                                  height: double.infinity,
                                  fit: BoxFit.cover,
                                  alignment: Alignment.center,
                                  filterQuality: FilterQuality.high,
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                    Positioned.fill(
                      child: IgnorePointer(
                        child: AnimatedBuilder(
                          animation: _waveController,
                          builder: (context, child) {
                            return ClipPath(
                              clipper: WaveAboveClipper(
                                heightFactor: heightFactor3,
                                animationValue: _waveController.value,
                              ),
                              child: Transform.scale(
                                scale: secondZoom,
                                child: Image.asset(
                                  'assets/images/bg2.jpeg',
                                  width: double.infinity,
                                  height: double.infinity,
                                  fit: BoxFit.cover,
                                  alignment: Alignment.center,
                                  filterQuality: FilterQuality.high,
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                    Positioned.fill(
                      child: IgnorePointer(
                        child: AnimatedBuilder(
                          animation: _waveController,
                          builder: (context, child) {
                            return ClipPath(
                              clipper: WaveAboveClipper(
                                heightFactor: heightFactor,
                                animationValue: _waveController.value,
                              ),
                              child: Transform.scale(
                                scale: firstZoom,
                                child: Image.asset(
                                  'assets/images/bg1.jpeg',
                                  width: double.infinity,
                                  height: double.infinity,
                                  fit: BoxFit.cover,
                                  alignment: Alignment.center,
                                  filterQuality: FilterQuality.high,
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                    Positioned.fill(
                      child: AnimatedBuilder(
                        animation: _waveController,
                        builder: (context, child) {
                          return ClipPath(
                            clipper: WaveAboveClipper(
                              heightFactor: heightFactor,
                              animationValue: _waveController.value,
                            ),
                            child: Align(
                              alignment: const Alignment(0, 0.30),
                              child: Transform.translate(
                                offset: const Offset(0, 150),
                                child: SizedBox(
                                  width: 160,
                                  height: 52,
                                  child: InkWell(
                                    onTap: () => showWelcomeLoginModal(context),
                                    child: Transform.scale(
                                      scale: 15,
                                      alignment: Alignment.center,
                                      child: Image.asset(
                                        'assets/images/tombol_login.png',
                                        width: screenWidth * 0.55,
                                        height: screenWidth * 0.24,
                                        fit: BoxFit.contain,
                                        filterQuality: FilterQuality.high,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    Positioned.fill(
                      child: IgnorePointer(
                        child: AnimatedBuilder(
                          animation: _waveController,
                          builder: (context, child) {
                            return CustomPaint(
                              painter: ResponsiveWavePainter(
                                heightFactor: heightFactor,
                                animationValue: _waveController.value,
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                    Positioned.fill(
                      child: AnimatedBuilder(
                        animation: _waveController,
                        builder: (context, child) {
                          return ClipPath(
                            clipper: WaveAboveClipper(
                              heightFactor: heightFactor3,
                              animationValue: _waveController.value,
                            ),
                            child: Stack(
                              children: [
                                Center(
                                  child: IgnorePointer(
                                    ignoring: secondFade < 0.95,
                                    child: Opacity(
                                      opacity: secondFade,
                                      child: const CharacterSection(),
                                    ),
                                  ),
                                ),
                                Positioned(
                                  top: titleTop,
                                  left: 28,
                                  child: IgnorePointer(
                                    child: Opacity(
                                      opacity: underwaterLayerOpacity,
                                      child: Text(
                                        'Pengenalan Project',
                                        style: GoogleFonts.playfairDisplay(
                                          color: Colors.black,
                                          fontSize: 30,
                                          fontWeight: FontWeight.w900,
                                          letterSpacing: 1.7,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                    Positioned.fill(
                      child: IgnorePointer(
                        child: AnimatedBuilder(
                          animation: _waveController,
                          builder: (context, child) {
                            return CustomPaint(
                              painter: ResponsiveWavePainter(
                                heightFactor: heightFactor3,
                                animationValue: _waveController.value,
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                    Positioned.fill(
                      child: IgnorePointer(
                        child: AnimatedBuilder(
                          animation: _waveController,
                          builder: (context, child) {
                            return CustomPaint(
                              painter: ResponsiveWavePainter(
                                heightFactor: heightFactor4,
                                animationValue: _waveController.value,
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                    Positioned(
                      top: titleTop3,
                      left: 28,
                      child: IgnorePointer(
                        child: Opacity(
                          opacity: underwaterLayerOpacity3,
                          child: Text(
                            'Cara Kerja Mesin',
                            style: GoogleFonts.playfairDisplay(
                              color: Colors.black,
                              fontSize: 30,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 1.7,
                            ),
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      top: titleTop4,
                      left: 28,
                      child: IgnorePointer(
                        child: Opacity(
                          opacity: underwaterLayerOpacity4,
                          child: Text(
                            'Manfaat Mesin',
                            style: GoogleFonts.playfairDisplay(
                              color: Colors.black,
                              fontSize: 30,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 1.7,
                            ),
                          ),
                        ),
                      ),
                    ),
                    FeatureCarouselSection(
                      pageIndex: 3,
                      ignorePointer: thirdFade < 0.95 || fourthFade > 0.0,
                      opacity: thirdFade * thirdCarouselExitFade,
                    ),
                    FeatureCarouselSection(
                      pageIndex: 4,
                      ignorePointer: fourthFade < 0.95,
                      opacity: fourthFade,
                    ),
                  ],
                ),
              ),
            ),
          ),
          WelcomeTopBar(
            onLoginTap: () => showWelcomeLoginModal(context),
          ),
        ],
      ),
    );
  }
}
