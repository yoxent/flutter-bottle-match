import 'package:flutter/material.dart';

import '../../domain/models/app_settings.dart';
import '../tokens/colors.dart';
import '../tokens/typography.dart';
import 'buttons/circle_icon_button.dart';

/// Two-row volume control: label, then minus / drag slider / plus.
class VolumeSlider extends StatefulWidget {
  const VolumeSlider({
    required this.id,
    required this.label,
    required this.percent,
    required this.onChanged,
    super.key,
  });

  final String id;
  final String label;
  final int percent;
  final ValueChanged<int> onChanged;

  /// Matches the slider thumb diameter (`enabledThumbRadius` 12).
  static const stepButtonSize = 24.0;
  static const stepButtonScale = stepButtonSize / CircleIconButton.chromeSize;
  static const controlRowHeight = 32.0;

  @override
  State<VolumeSlider> createState() => _VolumeSliderState();
}

class _VolumeSliderState extends State<VolumeSlider> {
  late int _value;
  var _dragging = false;

  @override
  void initState() {
    super.initState();
    _value = AppSettings.snapVolume(widget.percent);
  }

  @override
  void didUpdateWidget(VolumeSlider oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_dragging) {
      return;
    }
    final next = AppSettings.snapVolume(widget.percent);
    if (next != _value) {
      _value = next;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                widget.label,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.settingsRow,
              ),
            ),
            Text('$_value%', style: AppTypography.settingsRow),
          ],
        ),
        SizedBox(
          height: VolumeSlider.controlRowHeight,
          child: Row(
            children: [
              CircleIconButton(
                key: Key('${widget.id}-volume-decrease'),
                tooltip: 'Decrease ${widget.label}',
                iconAsset: CircleIconButton.subtractAsset,
                size: VolumeSlider.stepButtonSize,
                scale: VolumeSlider.stepButtonScale,
                enforceMinHit: false,
                onPressed: _value <= 0
                    ? null
                    : () => _commit(_value - AppSettings.volumeStep),
              ),
              Expanded(
                child: SliderTheme(
                  data: SliderThemeData(
                    activeTrackColor: AppColors.yellow,
                    inactiveTrackColor: AppColors.creamMuted,
                    thumbColor: AppColors.ink,
                    overlayColor: AppColors.yellow.withValues(alpha: 0.24),
                    trackHeight: 8,
                    tickMarkShape: SliderTickMarkShape.noTickMark,
                    thumbShape: const RoundSliderThumbShape(
                      enabledThumbRadius: 12,
                    ),
                    overlayShape: const RoundSliderOverlayShape(
                      overlayRadius: 12,
                    ),
                  ),
                  child: Slider(
                    key: Key('${widget.id}-volume-slider'),
                    value: _value.toDouble(),
                    min: 0,
                    max: 100,
                    divisions: 100 ~/ AppSettings.volumeStep,
                    semanticFormatterCallback: (value) =>
                        '${AppSettings.snapVolume(value.round())}%',
                    onChangeStart: (_) => _dragging = true,
                    onChanged: (value) =>
                        _commit(AppSettings.snapVolume(value.round())),
                    onChangeEnd: (_) => _dragging = false,
                  ),
                ),
              ),
              CircleIconButton(
                key: Key('${widget.id}-volume-increase'),
                tooltip: 'Increase ${widget.label}',
                iconAsset: CircleIconButton.addAsset,
                size: VolumeSlider.stepButtonSize,
                scale: VolumeSlider.stepButtonScale,
                enforceMinHit: false,
                onPressed: _value >= 100
                    ? null
                    : () => _commit(_value + AppSettings.volumeStep),
              ),
            ],
          ),
        ),
      ],
    );
  }

  void _commit(int next) {
    final snapped = AppSettings.snapVolume(next);
    if (snapped == _value) {
      return;
    }
    setState(() => _value = snapped);
    widget.onChanged(snapped);
  }
}
