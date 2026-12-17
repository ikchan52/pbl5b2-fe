import 'package:flutter/material.dart';

class WelcomeTopBar extends StatelessWidget {
  final VoidCallback onLoginTap;

  const WelcomeTopBar({
    super.key,
    required this.onLoginTap,
  });

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      child: Container(
        color: Colors.black.withOpacity(0.55),
        child: SafeArea(
          bottom: false,
          child: SizedBox(
            height: 76,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Transform.translate(
                        offset: const Offset(40, 20),
                        child: Transform.scale(
                          scale: 10,
                          alignment: const Alignment(0, -0.35),
                          child: Image.asset(
                            'assets/images/nama_aplikasi.png',
                            height: 52,
                            fit: BoxFit.contain,
                            filterQuality: FilterQuality.high,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  InkWell(
                    onTap: onLoginTap,
                    child: Transform.translate(
                      offset: const Offset(540, 0),
                      child: Transform.scale(
                        scale: 10,
                        alignment: Alignment.centerRight,
                        child: Image.asset(
                          'assets/images/tombol_login_appbar.png',
                          height: 46,
                          width: 120,
                          fit: BoxFit.contain,
                          filterQuality: FilterQuality.high,
                        ),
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
  }
}
