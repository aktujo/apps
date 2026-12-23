// SPDX-License-Identifier: MIT
import 'package:kernoid_ui/ui.dart';

/// aktujo's look, with the colours and the font of aktujo/brand: sealing-wax red as the accent, near-black or a clear
/// light ground, the word mark and small headings in Space Mono.
///
/// On dark the red is for areas, not for small text. OPEN: the kit also draws icons and the label of a focused field in
/// the accent; it has no token of its own for those.
final aktujoBrand = KBrand(
  title: (_) => 'aktujo',
  light: KTokens.lightTokens.copyWith(
    bg: const Color(0xFFF7F8FA),
    panel: const Color(0xFFF7F8FA),
    line: const Color(0xFFDDE2E8),
    text: const Color(0xFF14202B),
    muted: const Color(0xFF4A5563),
    accent: const Color(0xFF9E1F24),
    accentSoft: const Color(0x1A9E1F24),
    accentText: KColor.white,
    violet: const Color(0xFF9E1F24),
    mono: _mono,
  ),
  dark: KTokens.darkTokens.copyWith(
    bg: const Color(0xFF0D1117),
    panel: const Color(0xFF0D1117),
    surface: const Color(0xFF12171E),
    line: const Color(0xFF1C232B),
    text: const Color(0xFFE6EDF3),
    muted: const Color(0xFF8B949E),
    accent: const Color(0xFFB3262B),
    accentSoft: const Color(0x40B3262B),
    accentText: KColor.white,
    violet: const Color(0xFFB3262B),
    error: const Color(0xFFF0857F),
    errorSoft: const Color(0x1FF0857F),
    mono: _mono,
  ),
  wordmark: (context, size) => _Wordmark(size: size),
);

const _mono = 'Space Mono';

/// `aktujo` with a block cursor in the accent, as the brand's word mark has it.
class _Wordmark extends StatelessWidget {
  const _Wordmark({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    final k = context.k;
    return Semantics(
      label: 'aktujo',
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'aktujo',
            style: TextStyle(fontFamily: _mono, fontWeight: FontWeight.w700, fontSize: size, color: k.text),
          ),
          SizedBox(width: size * 0.15),
          Container(width: size * 0.5, height: size, color: k.accent),
        ],
      ),
    );
  }
}
