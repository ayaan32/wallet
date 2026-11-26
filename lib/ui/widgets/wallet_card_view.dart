import 'package:flutter/material.dart';
import 'package:wallet/ui/theme.dart';

/// Visual credit-card used on the home list, detail page and form preview.
class WalletCardView extends StatelessWidget {
  const WalletCardView({
    super.key,
    required this.nickname,
    required this.cardNumber,
    required this.holderName,
    required this.expiry,
    this.masked = true,
  });

  final String nickname;
  final String cardNumber;
  final String holderName;
  final String expiry;
  final bool masked;

  static const _palettes = [
    [Color(0xFF007C95), Color(0xFF0E2A3A)],
    [Color(0xFFFFB347), Color(0xFFE0671F)],
    [Color(0xFF2E4A5C), Color(0xFF0A1822)],
    [Color(0xFF00A38C), Color(0xFF005B75)],
  ];

  /// Stable gradient per card so the same card looks identical on every page.
  static List<Color> paletteFor(String seed) {
    final sum = seed.codeUnits.fold<int>(0, (a, b) => a + b);
    return _palettes[sum % _palettes.length];
  }

  String get _formattedNumber {
    final digits = cardNumber.replaceAll(RegExp(r'\D'), '');
    final chars = List.generate(16, (i) {
      if (i >= digits.length || (masked && i < 12)) return '•';
      return digits[i];
    });
    return [for (var i = 0; i < 16; i += 4) chars.sublist(i, i + 4).join()].join('  ');
  }

  @override
  Widget build(BuildContext context) {
    final colors = paletteFor(nickname);

    return AspectRatio(
      aspectRatio: 1.586,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: colors,
          ),
          boxShadow: [
            BoxShadow(
              color: colors.last.withValues(alpha: 0.18),
              blurRadius: 16,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(22),
          child: Material(
            type: MaterialType.transparency,
            child: Stack(
              children: [
                Positioned(right: -60, top: -80, child: _glow(220)),
                Positioned(left: -40, bottom: -110, child: _glow(240)),
                Padding(
                  padding: const EdgeInsets.all(22),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              nickname.isEmpty ? 'CARD NICKNAME' : nickname.toUpperCase(),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 1.4,
                              ),
                            ),
                          ),
                          const Icon(Icons.contactless_outlined, color: Colors.white70, size: 26),
                        ],
                      ),
                      const SizedBox(height: 14),
                      _chip(),
                      const Spacer(),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          _formattedNumber,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 21,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 1.5,
                            fontFeatures: [FontFeature.tabularFigures()],
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Expanded(
                            child: _labelled(
                              'CARD HOLDER',
                              holderName.isEmpty ? 'YOUR NAME' : holderName.toUpperCase(),
                            ),
                          ),
                          const SizedBox(width: 16),
                          _labelled('EXPIRES', expiry.isEmpty ? 'MM/YY' : expiry),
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
    );
  }

  Widget _glow(double size) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.white.withValues(alpha: 0.07),
        ),
      );

  Widget _chip() => Container(
        width: 40,
        height: 30,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(7),
          gradient: const LinearGradient(
            colors: [Color(0xFFFFD58A), AppColors.amber],
          ),
        ),
      );

  Widget _labelled(String label, String value) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.65),
              fontSize: 10,
              fontWeight: FontWeight.w600,
              letterSpacing: 1.2,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 15,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.6,
            ),
          ),
        ],
      );
}
