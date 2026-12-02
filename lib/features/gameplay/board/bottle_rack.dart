import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../application/audio/game_audio.dart';
import '../../../design_system/tokens/colors.dart';
import '../../../design_system/tokens/spacing.dart';
import '../../../design_system/tokens/typography.dart';
import '../../../domain/rules/bottle_round.dart';
import 'bottle_faces.dart';
import 'milk_bottle.dart';
import 'shelf_rack.dart';

/// The shared arrangement. Tapping two bottles, or Move to position, swaps
/// those two. When [allowDragSwap] is true, a drag onto another bottle does
/// the same swap.
class BottleRack extends ConsumerStatefulWidget {
  const BottleRack({
    required this.arrangement,
    required this.opening,
    required this.onSwap,
    this.hint,
    this.allowDragSwap = false,
    this.showPositionLabels = false,
    super.key,
  });

  final List<int> arrangement;
  final List<int> opening;
  final void Function(int from, int to) onSwap;
  final BottleHint? hint;

  /// When false, bottles only swap by tap or Move to position.
  final bool allowDragSwap;

  /// When true, each bottle shows a 1-based position chip below it.
  final bool showPositionLabels;

  @override
  ConsumerState<BottleRack> createState() => _BottleRackState();
}

class _BottleRackState extends ConsumerState<BottleRack> {
  int? _selected;
  var _soundedOnDown = false;

  @override
  void didUpdateWidget(BottleRack oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_same(oldWidget.arrangement, widget.arrangement)) {
      _selected = null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final hint = widget.hint;
    final selected = _selected;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (hint != null) ...[
          Text(
            'Position ${hint.position + 1} is '
            '${_letter(hint.bottle)}.',
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          const SizedBox(height: AppSpacing.sm),
        ],
        Expanded(
          child: ShelfBoard(
            itemCount: widget.arrangement.length,
            itemBuilder: (context, index) => _tile(index),
          ),
        ),
        if (selected != null) ...[
          const SizedBox(height: AppSpacing.xs),
          Text(
            'Move ${_letter(widget.arrangement[selected])} to',
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          const SizedBox(height: AppSpacing.xs),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: [
              for (var index = 0; index < widget.arrangement.length; index++)
                if (index != selected)
                  SizedBox(
                    width: AppTouch.minimum,
                    height: AppTouch.minimum,
                    child: FilledButton(
                      key: Key('move-to-$index'),
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.card,
                        foregroundColor: AppColors.cream,
                        padding: EdgeInsets.zero,
                      ),
                      onPressed: () => widget.onSwap(selected, index),
                      child: Text(
                        '${index + 1}',
                        semanticsLabel: 'Move to position ${index + 1}',
                      ),
                    ),
                  ),
            ],
          ),
        ],
      ],
    );
  }

  Widget _tile(int index) {
    final bottle = widget.arrangement[index];
    final face = bottleFaceFor(bottle);
    final letter = _letter(bottle);
    final selected = _selected == index;
    final label =
        'Position ${index + 1}, $letter'
        '${selected ? ', selected' : ''}';
    MilkBottle tile() {
      return MilkBottle(asset: face.asset, selected: selected);
    }

    final body = Semantics(
      button: true,
      label: label,
      selected: selected,
      child: Listener(
        behavior: HitTestBehavior.opaque,
        onPointerDown: (_) => _soundSecondTap(index),
        child: GestureDetector(
          key: Key('bottle-position-$index'),
          behavior: HitTestBehavior.opaque,
          onTap: () => _tap(index),
          child: SizedBox.expand(child: tile()),
        ),
      ),
    );

    final interactive = !widget.allowDragSwap
        ? body
        : Draggable<int>(
            data: index,
            onDragEnd: (_) {
              final alreadyPlayed = _soundedOnDown;
              _soundedOnDown = false;
              if (!alreadyPlayed) {
                _playMove();
              }
            },
            feedback: Material(
              color: Colors.transparent,
              child: SizedBox(width: 72, height: 108, child: tile()),
            ),
            childWhenDragging: Opacity(opacity: 0.35, child: tile()),
            child: DragTarget<int>(
              onWillAcceptWithDetails: (details) => details.data != index,
              onAcceptWithDetails: (details) =>
                  widget.onSwap(details.data, index),
              builder: (context, candidates, _) => body,
            ),
          );

    if (!widget.showPositionLabels) {
      return interactive;
    }

    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Expanded(child: interactive),
        ExcludeSemantics(child: _RackPositionLabel(position: index + 1)),
      ],
    );
  }

  String _letter(int bottle) => roundBottleLetter(widget.opening, bottle);

  void _tap(int index) {
    final selected = _selected;
    if (selected == null || selected == index) {
      setState(() => _selected = selected == index ? null : index);
      return;
    }
    widget.onSwap(selected, index);
    setState(() => _selected = null);
  }

  void _soundSecondTap(int index) {
    _soundedOnDown = false;
    final selected = _selected;
    if (selected == null || selected == index) {
      return;
    }
    _soundedOnDown = true;
    _playMove();
  }

  void _playMove() {
    unawaited(ref.read(gameAudioProvider.notifier).playBottleMove());
  }
}

const _positionLabelAsset =
    'assets/images/UI/screen/panels/number-container.png';

/// Position index on the rack chip (18×16 asset, as-is).
class _RackPositionLabel extends StatelessWidget {
  const _RackPositionLabel({required this.position});

  final int position;

  static const _style = TextStyle(
    fontFamily: AppFontFamily.display,
    fontSize: 10,
    height: 1,
    fontWeight: FontWeight.w800,
    color: AppColors.cream,
  );

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 18,
      height: 16,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Image.asset(
            _positionLabelAsset,
            width: 18,
            height: 16,
            excludeFromSemantics: true,
          ),
          Text('$position', style: _style),
        ],
      ),
    );
  }
}

bool _same(List<int> left, List<int> right) {
  if (left.length != right.length) {
    return false;
  }
  for (var index = 0; index < left.length; index++) {
    if (left[index] != right[index]) {
      return false;
    }
  }
  return true;
}
