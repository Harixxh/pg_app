import 'package:flutter/material.dart';

class PgFinderLogo extends StatelessWidget {
  final double size;
  final bool showTitle;

  const PgFinderLogo({
    super.key,
    this.size = 56,
    this.showTitle = true,
  });

  @override
  Widget build(BuildContext context) {
    const darkText = Color(0xFF0F172A);
    const forestGreen = Color(0xFF0E4D2D);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(size * 0.28),
            border: Border.all(
              color: const Color(0xFFE2EBE6),
              width: 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Center(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      'PG',
                      style: TextStyle(
                        color: darkText,
                        fontWeight: FontWeight.w900,
                        fontSize: size * 0.27,
                        height: 0.95,
                        letterSpacing: -0.5,
                      ),
                    ),
                    Text(
                      'HOSTEL',
                      style: TextStyle(
                        color: darkText,
                        fontWeight: FontWeight.w700,
                        fontSize: size * 0.13,
                        height: 1.0,
                      ),
                    ),
                  ],
                ),
                SizedBox(width: size * 0.05),
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: size * 0.05,
                    vertical: size * 0.08,
                  ),
                  decoration: BoxDecoration(
                    color: forestGreen,
                    borderRadius: BorderRadius.circular(size * 0.06),
                  ),
                  child: RotatedBox(
                    quarterTurns: 3,
                    child: Text(
                      'FINDER',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                        fontSize: size * 0.13,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        if (showTitle) ...[
          SizedBox(width: size * 0.24),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'PG',
                style: TextStyle(
                  color: isDark ? Colors.white : darkText,
                  fontSize: size * 0.36,
                  fontWeight: FontWeight.w800,
                  height: 1.0,
                ),
              ),
              Text(
                'Finder',
                style: TextStyle(
                  color: isDark ? const Color(0xFF22C55E) : forestGreen,
                  fontSize: size * 0.36,
                  fontWeight: FontWeight.w800,
                  height: 1.05,
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}
