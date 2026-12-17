import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

void showWelcomeLoginModal(BuildContext context) {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  const double assetWidth = 1080.0;
  const double assetHeight = 2400.0;
  const double modalScale = 0.36;
  const String kFontPlayfair = 'Playfair Display';

  showGeneralDialog(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'Tutup login',
    barrierColor: Colors.black.withOpacity(0.82),
    transitionDuration: const Duration(milliseconds: 300),
    pageBuilder: (dialogContext, animation, secondaryAnimation) {
      return Center(
        child: Material(
          color: Colors.transparent,
          child: OverflowBox(
            maxWidth: double.infinity,
            maxHeight: double.infinity,
            child: Transform.scale(
              scale: modalScale,
              child: SizedBox(
                width: assetWidth,
                height: assetHeight,
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: Image.asset(
                        'assets/images/bg_login.png',
                        fit: BoxFit.fill,
                      ),
                    ),
                    Positioned(
                      top: 710,
                      right: 145,
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => Navigator.of(dialogContext).pop(),
                        child: SizedBox(
                          width: 140,
                          height: 140,
                          child: OverflowBox(
                            maxWidth: double.infinity,
                            maxHeight: double.infinity,
                            child: Transform.scale(
                              scale: 6,
                              child: Image.asset(
                                'assets/images/tombol_keluar_login.png',
                                width: 110,
                                height: 110,
                                fit: BoxFit.contain,
                                filterQuality: FilterQuality.high,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      top: 560,
                      bottom: 460,
                      left: 145,
                      right: 145,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            'Email :',
                            style: GoogleFonts.playfairDisplay(
                              color: Colors.black,
                              fontSize: 30,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 10),
                          TextField(
                            controller: emailController,
                            keyboardType: TextInputType.emailAddress,
                            style: GoogleFonts.playfairDisplay(
                              color: Colors.black87,
                              fontSize: 34,
                            ),
                            decoration: InputDecoration(
                              hintText: 'Masukkan email',
                              hintStyle: GoogleFonts.playfairDisplay(
                                color: Colors.black45,
                                fontSize: 28,
                              ),
                              contentPadding: const EdgeInsets.symmetric(
                                vertical: 26,
                                horizontal: 24,
                              ),
                              filled: true,
                              fillColor: Colors.white,
                              enabledBorder: const OutlineInputBorder(
                                borderSide: BorderSide(
                                  color: Color(0xFFFFD27A),
                                  width: 3,
                                ),
                              ),
                              focusedBorder: const OutlineInputBorder(
                                borderSide: BorderSide(
                                  color: Color(0xFFB8862B),
                                  width: 4,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 24),
                          Text(
                            'Password :',
                            style: GoogleFonts.playfairDisplay(
                              color: Colors.black,
                              fontSize: 30,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 10),
                          TextField(
                            controller: passwordController,
                            obscureText: true,
                            style: GoogleFonts.playfairDisplay(
                              color: Colors.black87,
                              fontSize: 34,
                            ),
                            decoration: InputDecoration(
                              hintText: 'Masukkan password',
                              hintStyle: GoogleFonts.playfairDisplay(
                                color: Colors.black45,
                                fontSize: 28,
                              ),
                              contentPadding: const EdgeInsets.symmetric(
                                vertical: 26,
                                horizontal: 24,
                              ),
                              filled: true,
                              fillColor: Colors.white,
                              enabledBorder: const OutlineInputBorder(
                                borderSide: BorderSide(
                                  color: Color(0xFFFFD27A),
                                  width: 3,
                                ),
                              ),
                              focusedBorder: const OutlineInputBorder(
                                borderSide: BorderSide(
                                  color: Color(0xFFB8862B),
                                  width: 4,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 110),
                          SizedBox(
                            width: double.infinity,
                            height: 96,
                            child: OutlinedButton(
                              onPressed: () {
                                Navigator.of(dialogContext).pop();
                                showWelcomeRegisterModal(context);
                              },
                              style: OutlinedButton.styleFrom(
                                shape: const RoundedRectangleBorder(
                                  borderRadius: BorderRadius.zero,
                                ),
                                side: const BorderSide(
                                  color: Color(0xFFFFD27A),
                                  width: 3,
                                ),
                                backgroundColor: Colors.black.withOpacity(0.25),
                              ),
                              child: Text(
                                'Registrasi',
                                style: GoogleFonts.playfairDisplay(
                                  color: Colors.white,
                                  fontSize: 32,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 20),
                          SizedBox(
                            width: double.infinity,
                            height: 96,
                            child: OutlinedButton.icon(
                              onPressed: () {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      'Login dengan Google belum dihubungkan.',
                                      style: GoogleFonts.playfairDisplay(),
                                    ),
                                  ),
                                );
                              },
                              icon: const Icon(
                                Icons.g_mobiledata,
                                color: Colors.white,
                                size: 56,
                              ),
                              label: const Text(
                                'Login dengan Google',
                                style: TextStyle(
                                  fontFamily: kFontPlayfair,
                                  color: Colors.white,
                                  fontSize: 32,
                                ),
                              ),
                              style: OutlinedButton.styleFrom(
                                side: const BorderSide(
                                  color: Color(0xFFFFD27A),
                                  width: 3,
                                ),
                                backgroundColor: Colors.black.withOpacity(0.25),
                              ),
                            ),
                          ),
                          const SizedBox(height: 36),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Expanded(
                                child: GestureDetector(
                                  behavior: HitTestBehavior.opaque,
                                  onTap: () {
                                    emailController.clear();
                                    passwordController.clear();
                                  },
                                  child: Center(
                                    child: SizedBox(
                                      width: 140,
                                      height: 130,
                                      child: OverflowBox(
                                        maxWidth: double.infinity,
                                        maxHeight: double.infinity,
                                        child: Transform.scale(
                                          scale: 15,
                                          child: Image.asset(
                                            'assets/images/tombol_cancel.png',
                                            height: 130,
                                            fit: BoxFit.contain,
                                            filterQuality: FilterQuality.high,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 28),
                              Expanded(
                                child: GestureDetector(
                                  behavior: HitTestBehavior.opaque,
                                  onTap: () {},
                                  child: Center(
                                    child: SizedBox(
                                      width: 140,
                                      height: 130,
                                      child: OverflowBox(
                                        maxWidth: double.infinity,
                                        maxHeight: double.infinity,
                                        child: Transform.scale(
                                          scale: 15,
                                          child: Image.asset(
                                            'assets/images/tombol_submit.png',
                                            height: 130,
                                            fit: BoxFit.contain,
                                            filterQuality: FilterQuality.high,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    },
    transitionBuilder: (context, animation, secondaryAnimation, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutCubic,
        reverseCurve: Curves.easeInCubic,
      );
      return FadeTransition(
        opacity: curved,
        child: ScaleTransition(
          scale: Tween<double>(begin: 0.92, end: 1).animate(curved),
          child: child,
        ),
      );
    },
  ).then((_) {
    emailController.dispose();
    passwordController.dispose();
  });
}

void showWelcomeRegisterModal(BuildContext context) {
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final phoneController = TextEditingController();
  final passwordController = TextEditingController();
  final passwordConfirmationController = TextEditingController();

  const double assetWidth = 1080.0;
  const double assetHeight = 2400.0;
  const double modalScale = 0.36;
  const double contentScale = 1.05;
  const String kFontPlayfair = 'Playfair Display';

  Widget buildFieldLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text,
        style: GoogleFonts.playfairDisplay(
          color: Colors.black,
          fontSize: 30,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  InputDecoration buildWhiteDecoration({
    required String hint,
    IconData? icon,
  }) {
    return InputDecoration(
      hintText: hint,
      hintStyle: GoogleFonts.playfairDisplay(
        color: Colors.black45,
        fontSize: 26,
      ),
      prefixIcon: icon != null
          ? Icon(
              icon,
              color: const Color(0xFF8C6214),
              size: 38,
            )
          : null,
      contentPadding: const EdgeInsets.symmetric(
        vertical: 20,
        horizontal: 22,
      ),
      filled: true,
      fillColor: Colors.white,
      enabledBorder: const OutlineInputBorder(
        borderSide: BorderSide(
          color: Color(0xFFFFD27A),
          width: 3,
        ),
      ),
      focusedBorder: const OutlineInputBorder(
        borderSide: BorderSide(
          color: Color(0xFFB8862B),
          width: 4,
        ),
      ),
    );
  }

  showGeneralDialog(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'Tutup registrasi',
    barrierColor: Colors.black.withOpacity(0.82),
    transitionDuration: const Duration(milliseconds: 300),
    pageBuilder: (dialogContext, animation, secondaryAnimation) {
      return Center(
        child: Material(
          color: Colors.transparent,
          child: OverflowBox(
            maxWidth: double.infinity,
            maxHeight: double.infinity,
            child: Transform.scale(
              scale: modalScale,
              child: SizedBox(
                width: assetWidth,
                height: assetHeight,
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: Image.asset(
                        'assets/images/bg_registrasi.png',
                        fit: BoxFit.fill,
                      ),
                    ),
                    Positioned.fill(
                      child: Transform.scale(
                        scale: contentScale,
                        alignment: Alignment.center,
                        child: Stack(
                          children: [
                            Positioned(
                              top: 710,
                              right: 145,
                              child: GestureDetector(
                                behavior: HitTestBehavior.opaque,
                                onTap: () {
                                  Navigator.of(dialogContext).pop();
                                  showWelcomeLoginModal(context);
                                },
                                child: SizedBox(
                                  width: 140,
                                  height: 140,
                                  child: OverflowBox(
                                    maxWidth: double.infinity,
                                    maxHeight: double.infinity,
                                    child: Transform.scale(
                                      scale: 6,
                                      child: Image.asset(
                                        'assets/images/tombol_keluar_login.png',
                                        width: 110,
                                        height: 110,
                                        fit: BoxFit.contain,
                                        filterQuality: FilterQuality.high,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            Positioned(
                              top: 600,
                              bottom: 430,
                              left: 145,
                              right: 145,
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  buildFieldLabel('Name :'),
                                  TextField(
                                    controller: nameController,
                                    textInputAction: TextInputAction.next,
                                    style: GoogleFonts.playfairDisplay(
                                      color: Colors.black87,
                                      fontSize: 30,
                                    ),
                                    decoration: buildWhiteDecoration(
                                      hint: 'Masukkan nama lengkap',
                                    ),
                                  ),
                                  const SizedBox(height: 18),
                                  buildFieldLabel('Email :'),
                                  TextField(
                                    controller: emailController,
                                    keyboardType: TextInputType.emailAddress,
                                    textInputAction: TextInputAction.next,
                                    style: GoogleFonts.playfairDisplay(
                                      color: Colors.black87,
                                      fontSize: 30,
                                    ),
                                    decoration: buildWhiteDecoration(
                                      hint: 'Masukkan email',
                                    ),
                                  ),
                                  const SizedBox(height: 18),
                                  buildFieldLabel('Phone :'),
                                  TextField(
                                    controller: phoneController,
                                    keyboardType: TextInputType.phone,
                                    textInputAction: TextInputAction.next,
                                    style: GoogleFonts.playfairDisplay(
                                      color: Colors.black87,
                                      fontSize: 30,
                                    ),
                                    decoration: buildWhiteDecoration(
                                      hint: 'Masukkan nomor telepon',
                                    ),
                                  ),
                                  const SizedBox(height: 18),
                                  buildFieldLabel('Password :'),
                                  TextField(
                                    controller: passwordController,
                                    obscureText: true,
                                    textInputAction: TextInputAction.next,
                                    style: GoogleFonts.playfairDisplay(
                                      color: Colors.black87,
                                      fontSize: 30,
                                    ),
                                    decoration: buildWhiteDecoration(
                                      hint: 'Masukkan password',
                                    ),
                                  ),
                                  const SizedBox(height: 18),
                                  buildFieldLabel('Password Confirmation :'),
                                  TextField(
                                    controller: passwordConfirmationController,
                                    obscureText: true,
                                    textInputAction: TextInputAction.done,
                                    style: GoogleFonts.playfairDisplay(
                                      color: Colors.black87,
                                      fontSize: 30,
                                    ),
                                    decoration: buildWhiteDecoration(
                                      hint: 'Ulangi password',
                                    ),
                                  ),
                                  const SizedBox(height: 30),
                                  InkWell(
                                    onTap: () {
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(
                                        const SnackBar(
                                          content: Text(
                                            'Tombol registrasi akun ditekan.',
                                            style: TextStyle(
                                              fontFamily: kFontPlayfair,
                                            ),
                                          ),
                                        ),
                                      );
                                    },
                                    child: Transform.scale(
                                      scale: 18,
                                      child: Image.asset(
                                        'assets/images/tombol_registrasi.png',
                                        height: 135,
                                        fit: BoxFit.contain,
                                        filterQuality: FilterQuality.high,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    },
    transitionBuilder: (context, animation, secondaryAnimation, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutCubic,
        reverseCurve: Curves.easeInCubic,
      );
      return FadeTransition(
        opacity: curved,
        child: ScaleTransition(
          scale: Tween<double>(begin: 0.92, end: 1).animate(curved),
          child: child,
        ),
      );
    },
  ).then((_) {
    nameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    passwordController.dispose();
    passwordConfirmationController.dispose();
  });
}
