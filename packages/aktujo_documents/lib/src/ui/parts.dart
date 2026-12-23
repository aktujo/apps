// SPDX-License-Identifier: MIT
import 'package:kernoid_ui/ui.dart';

/// A quiet line: a hint, a state, what was done.
class Muted extends StatelessWidget {
  const Muted(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Text(text, style: KText.small(context.k));
}

/// What went wrong.
class Problem extends StatelessWidget {
  const Problem(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Text(text, style: KText.small(context.k).copyWith(color: context.k.error)),
    ),
  );
}

/// The content of a page that scrolls, no wider than reads well.
class PageList extends StatelessWidget {
  const PageList({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    padding: EdgeInsets.fromLTRB(16, 16, 16, 24 + MediaQuery.paddingOf(context).bottom),
    child: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 760),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: children),
      ),
    ),
  );
}

/// Chooses a share between 0 and [max] in steps of one percent: dragged, tapped, or by a screen reader.
class ShareSlider extends StatelessWidget {
  const ShareSlider({
    super.key,
    required this.label,
    required this.value,
    required this.max,
    required this.onChanged,
    required this.onChangeEnd,
  });

  final String label;
  final double value;
  final double max;
  final ValueChanged<double> onChanged;
  final VoidCallback onChangeEnd;

  static const _handle = 20.0;

  double _step(double value) => ((value * 100).round() / 100).clamp(0.0, max);

  String _percent(double value) => '${(_step(value) * 100).round()} %';

  void _set(double value) {
    onChanged(_step(value));
    onChangeEnd();
  }

  @override
  Widget build(BuildContext context) {
    final k = context.k;
    return Semantics(
      slider: true,
      label: label,
      value: _percent(value),
      increasedValue: _percent(value + 0.01),
      decreasedValue: _percent(value - 0.01),
      onIncrease: () => _set(value + 0.01),
      onDecrease: () => _set(value - 0.01),
      child: LayoutBuilder(
        builder: (context, room) {
          final width = room.maxWidth - _handle;
          double at(Offset position) => _step((position.dx - _handle / 2) / width * max);
          final left = value / max * width;
          return GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTapUp: (tap) => _set(at(tap.localPosition)),
            onHorizontalDragUpdate: (drag) => onChanged(at(drag.localPosition)),
            onHorizontalDragEnd: (_) => onChangeEnd(),
            child: SizedBox(
              height: 36,
              child: Stack(
                alignment: Alignment.centerLeft,
                children: [
                  Container(height: 4, color: k.lineStrong),
                  Container(height: 4, width: left + _handle / 2, color: k.accent),
                  Positioned(
                    left: left,
                    child: Container(
                      width: _handle,
                      height: _handle,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: KColor.white,
                        border: Border.all(color: k.accent, width: 3),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
