import 'package:flutter/material.dart';
import 'package:forui/forui.dart';

import '../../../design_system/components/buttons/game_button.dart';
import '../../../design_system/tokens/colors.dart';
import '../../../design_system/tokens/radii.dart';
import '../../../design_system/tokens/spacing.dart';
import 'player_faces.dart';

/// Opens the icon panel. A tap outside returns null and keeps the current icon.
Future<int?> showPlayerIconPicker(
  BuildContext context, {
  required int? selected,
  required Set<int> used,
}) {
  return showFDialog<int>(
    context: context,
    builder: (context, style, animation) {
      return _PlayerIconPanel(selected: selected, used: used);
    },
  );
}

class _PlayerIconPanel extends StatefulWidget {
  const _PlayerIconPanel({required this.selected, required this.used});

  final int? selected;
  final Set<int> used;

  @override
  State<_PlayerIconPanel> createState() => _PlayerIconPanelState();
}

class _PlayerIconPanelState extends State<_PlayerIconPanel> {
  late int? _selected = widget.selected;
  final ScrollController _icons = ScrollController();

  @override
  void dispose() {
    _icons.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final body = media.size.height - media.padding.vertical;
    final dialogWidth = _dialogWidth(media.size.width);
    final inner = dialogWidth - AppSpacing.lg * 2;
    final widthCell =
        (inner - _scrollbarGutter - _gap * (_columns - 1)) / _columns;
    final cell = _cellThatFits(widthCell, body);
    final panelHeight = _panelHeight(cell);
    final topSpace = body > panelHeight ? (body - panelHeight) / 2 : 0.0;
    final gridWidth = _columns * cell + (_columns - 1) * _gap;
    return Stack(
      children: [
        Positioned.fill(
          child: GestureDetector(
            onTap: () => Navigator.of(context).pop(),
            behavior: HitTestBehavior.opaque,
          ),
        ),
        Positioned(
          top: media.padding.top + topSpace,
          left: 40,
          right: 40,
          height: panelHeight,
          child: FDialog(
            style: .delta(insetPadding: .value(EdgeInsets.zero)),
            semanticsLabel: 'Choose an icon',
            builder: (context, style) {
              return Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Align(
                  alignment: Alignment.topCenter,
                  child: SizedBox(
                    width: gridWidth + _scrollbarGutter,
                    child: _iconColumn(cell, gridWidth),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _iconColumn(double cell, double gridWidth) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: gridWidth + _scrollbarGutter,
          height: _gridHeight(cell),
          child: Scrollbar(
            controller: _icons,
            thumbVisibility: true,
            child: GridView.builder(
              key: const Key('icon-grid'),
              controller: _icons,
              primary: false,
              padding: const EdgeInsets.only(right: _scrollbarGutter),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: _columns,
                crossAxisSpacing: _gap,
                mainAxisSpacing: _gap,
                mainAxisExtent: cell,
              ),
              itemCount: playerFaces.length,
              itemBuilder: (context, index) {
                final face = playerFaces[index];
                final taken = widget.used.contains(index);
                final selected = _selected == index;
                return Semantics(
                  button: true,
                  enabled: !taken,
                  selected: selected,
                  label: taken ? '${face.label}, in use' : face.label,
                  excludeSemantics: true,
                  child: Material(
                    color: selected ? AppColors.yellow : AppColors.card,
                    borderRadius: BorderRadius.circular(AppRadii.sm),
                    child: InkWell(
                      key: Key('icon-choice-$index'),
                      enableFeedback: false,
                      onTap: taken
                          ? null
                          : () => setState(() => _selected = index),
                      borderRadius: BorderRadius.circular(AppRadii.sm),
                      child: CustomPaint(
                        key: taken ? Key('icon-unavailable-$index') : null,
                        foregroundPainter: taken
                            ? const _UnavailableSlashPainter()
                            : null,
                        child: Padding(
                          padding: const EdgeInsets.all(AppSpacing.xxs),
                          child: PlayerFaceImage(face: face, dimmed: taken),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        SizedBox(
          width: gridWidth,
          child: GameButton(
            key: const Key('apply-player-icon'),
            label: 'Apply',
            backgroundColor: AppColors.hotPink,
            onPressed: _selected == null
                ? null
                : () => Navigator.of(context).pop(_selected),
          ),
        ),
      ],
    );
  }
}

const _applyButtonHeight = 56.0;

const _columns = 5;

const _visibleIconRows = 3;

const _gap = AppSpacing.xs;

const _scrollbarGutter = AppSpacing.sm;

double _gridHeight(double cell) =>
    _visibleIconRows * cell + (_visibleIconRows - 1) * _gap;

double _panelHeight(double cell) =>
    AppSpacing.lg * 2 + _gridHeight(cell) + AppSpacing.md + _applyButtonHeight;

double _dialogWidth(double screenWidth) {
  final stretched = screenWidth - 80;
  if (stretched < 280) return stretched;
  if (stretched > 560) return 560;
  return stretched;
}

double _cellThatFits(double widthCell, double bodyHeight) {
  if (widthCell < 1) return 1;
  if (_panelHeight(widthCell) <= bodyHeight) return widthCell;
  final available = bodyHeight - _panelHeight(0);
  if (available <= 0) return 1;
  final fitted = available / _visibleIconRows;
  return fitted < widthCell ? fitted : widthCell;
}

class _UnavailableSlashPainter extends CustomPainter {
  const _UnavailableSlashPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final inset = size.shortestSide * 0.16;
    final slash = Paint()
      ..color = AppColors.danger
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      Offset(inset, inset),
      Offset(size.width - inset, size.height - inset),
      slash,
    );
  }

  @override
  bool shouldRepaint(covariant _UnavailableSlashPainter oldDelegate) => false;
}
