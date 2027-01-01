import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../application/controllers/settings_controller.dart';
import '../../../design_system/components/buttons/primary_button.dart';
import '../../../design_system/components/game_page.dart';
import '../../../design_system/components/section_card.dart';
import '../../../design_system/tokens/colors.dart';
import '../../../design_system/tokens/radii.dart';
import '../../../design_system/tokens/spacing.dart';
import '../../../design_system/tokens/typography.dart';
import '../../../domain/models/background_theme.dart';
import '../../../domain/rules/match_constraints.dart';
import 'player_faces.dart';

/// Result returned when the player taps Save Changes.
class EditPlayerResult {
  const EditPlayerResult({required this.name, required this.avatarIndex});

  final String name;
  final int avatarIndex;
}

/// Name and mascot editor for one roster seat.
class EditPlayerScreen extends ConsumerStatefulWidget {
  const EditPlayerScreen({
    required this.index,
    required this.name,
    required this.avatarIndex,
    required this.usedAvatars,
    super.key,
  });

  final int index;
  final String name;
  final int avatarIndex;
  final Set<int> usedAvatars;

  @override
  ConsumerState<EditPlayerScreen> createState() => _EditPlayerScreenState();
}

class _EditPlayerScreenState extends ConsumerState<EditPlayerScreen> {
  late final TextEditingController _name;
  late int _avatarIndex;

  static const _figmaNameFieldAsset = 'assets/images/figma/name-field.png';

  /// `name-field.png` is 378×135 with blur bleed around a 342×104 face.
  static const _figmaNameFieldImageWidth = 378.0;
  static const _figmaNameFieldImageHeight = 135.0;
  static const _figmaNameFieldFaceWidth = 342.0;
  static const _figmaNameFieldBleedX =
      (_figmaNameFieldImageWidth - _figmaNameFieldFaceWidth) / 2;
  static const _figmaNameFieldBleedTop = 4.0;
  static const _figmaPreviewSize = 104.0;
  static const _figmaCellAvatarSize = 42.0;
  static const _figmaContentGap = 12.0;
  static const _figmaActionsGap = 4.0;
  static const _figmaInputFill = Color(0xFF190A38);
  static const _figmaCellStroke = Color(0xFF8E2BEE);

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(text: widget.name);
    _avatarIndex = widget.avatarIndex;
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = ref.watch(
      settingsControllerProvider.select(
        (settings) => settings.maybeWhen(
          data: (value) => value.backgroundTheme,
          orElse: () => BackgroundTheme.christmas,
        ),
      ),
    );
    final holidayChrome = theme == BackgroundTheme.christmas;
    final seat = widget.index + 1;
    final face = playerFaceFor(_avatarIndex);

    return GamePage(
      title: 'PLAYER $seat',
      showBack: true,
      onBack: () => Navigator.of(context).pop(),
      footer: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Align(
            child: PrimaryButton(
              key: const Key('save-player'),
              label: 'Save Changes',
              onPressed: _save,
            ),
          ),
          SizedBox(height: holidayChrome ? _figmaActionsGap : AppSpacing.sm),
          TextButton(
            key: const Key('cancel-player'),
            onPressed: () => Navigator.of(context).pop(),
            child: Text(
              'Cancel',
              style: holidayChrome
                  ? AppTypography.crewPlayerName.copyWith(color: Colors.white)
                  : AppTypography.emphasis.copyWith(color: AppColors.cream),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: holidayChrome ? _buildFigmaBody(face) : _buildDefaultBody(face),
      ),
    );
  }

  Widget _buildDefaultBody(PlayerFace face) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('PLAYER NAME', style: AppTypography.label),
              const SizedBox(height: AppSpacing.xs),
              TextField(
                key: const Key('edit-player-name'),
                controller: _name,
                maxLength: MatchConstraints.maxNameLength,
                textCapitalization: TextCapitalization.words,
                style: AppTypography.emphasis,
                cursorColor: AppColors.cream,
                inputFormatters: [
                  LengthLimitingTextInputFormatter(
                    MatchConstraints.maxNameLength,
                  ),
                ],
                decoration: InputDecoration(
                  counterText: '',
                  filled: true,
                  fillColor: AppColors.ink.withValues(alpha: 0.35),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm,
                    vertical: AppSpacing.sm,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppRadii.sm),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        Center(
          child: Hero(
            tag: 'player-avatar-${widget.index}',
            child: _PreviewAvatar(face: face),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        Center(child: Text('CHOOSE A MASCOT', style: AppTypography.label)),
        const SizedBox(height: AppSpacing.sm),
        _MascotGrid(
          avatarIndex: _avatarIndex,
          usedAvatars: widget.usedAvatars,
          figma: false,
          onSelect: (index) => setState(() => _avatarIndex = index),
        ),
      ],
    );
  }

  Widget _buildFigmaBody(PlayerFace face) {
    return Center(
      child: Column(
        children: [
          _FigmaNameField(controller: _name),
          const SizedBox(height: _figmaContentGap),
          SizedBox(
            width: _figmaNameFieldFaceWidth,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  height: _figmaPreviewSize,
                  child: Center(
                    child: Hero(
                      tag: 'player-avatar-${widget.index}',
                      child: ClipOval(
                        child: PlayerFaceImage(
                          face: face,
                          size: _figmaPreviewSize,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: _figmaContentGap),
                Text(
                  'CHOOSE A MASCOT',
                  textAlign: TextAlign.center,
                  style: AppTypography.headline.copyWith(
                    fontFamily: AppFontFamily.display,
                    height: 28 / 22,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: _figmaContentGap),
                _MascotGrid(
                  avatarIndex: _avatarIndex,
                  usedAvatars: widget.usedAvatars,
                  figma: true,
                  onSelect: (index) => setState(() => _avatarIndex = index),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _save() {
    Navigator.of(
      context,
    ).pop(EditPlayerResult(name: _name.text, avatarIndex: _avatarIndex));
  }
}

class _FigmaNameField extends StatelessWidget {
  const _FigmaNameField({required this.controller});

  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    const bleedX = _EditPlayerScreenState._figmaNameFieldBleedX;
    const bleedTop = _EditPlayerScreenState._figmaNameFieldBleedTop;
    // 342 layout width; 378 image + blur paints into page gutters.
    return SizedBox(
      width: _EditPlayerScreenState._figmaNameFieldFaceWidth,
      height: _EditPlayerScreenState._figmaNameFieldImageHeight,
      child: OverflowBox(
        alignment: Alignment.center,
        minWidth: _EditPlayerScreenState._figmaNameFieldImageWidth,
        maxWidth: _EditPlayerScreenState._figmaNameFieldImageWidth,
        child: SizedBox(
          width: _EditPlayerScreenState._figmaNameFieldImageWidth,
          height: _EditPlayerScreenState._figmaNameFieldImageHeight,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              IgnorePointer(
                child: Image.asset(
                  _EditPlayerScreenState._figmaNameFieldAsset,
                  width: _EditPlayerScreenState._figmaNameFieldImageWidth,
                  height: _EditPlayerScreenState._figmaNameFieldImageHeight,
                  filterQuality: FilterQuality.high,
                  excludeFromSemantics: true,
                ),
              ),
              Positioned(
                left: bleedX + 24,
                top: bleedTop + 16,
                right: bleedX + 24,
                child: Text(
                  'PLAYER NAME',
                  style: AppTypography.crewPlayerSeat.copyWith(
                    color: AppColors.figmaCaption,
                  ),
                ),
              ),
              Positioned(
                left: bleedX + 24,
                top: bleedTop + 42,
                right: bleedX + 24,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: _EditPlayerScreenState._figmaInputFill,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: TextField(
                    key: const Key('edit-player-name'),
                    controller: controller,
                    maxLength: MatchConstraints.maxNameLength,
                    textCapitalization: TextCapitalization.words,
                    style: AppTypography.crewPlayerName,
                    cursorColor: Colors.white,
                    inputFormatters: [
                      LengthLimitingTextInputFormatter(
                        MatchConstraints.maxNameLength,
                      ),
                    ],
                    decoration: const InputDecoration(
                      counterText: '',
                      isDense: true,
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      border: InputBorder.none,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MascotGrid extends StatelessWidget {
  const _MascotGrid({
    required this.avatarIndex,
    required this.usedAvatars,
    required this.figma,
    required this.onSelect,
  });

  final int avatarIndex;
  final Set<int> usedAvatars;
  final bool figma;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      key: const Key('edit-mascot-grid'),
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: playerFaces.length,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 5,
        mainAxisSpacing: figma ? 28 : 10,
        crossAxisSpacing: figma ? 5.5 : 10,
        childAspectRatio: 1,
      ),
      itemBuilder: (context, index) {
        final taken = usedAvatars.contains(index) && index != avatarIndex;
        final selected = index == avatarIndex;
        return _MascotCell(
          key: Key('edit-mascot-$index'),
          face: playerFaces[index],
          selected: selected,
          taken: taken,
          figma: figma,
          onTap: taken ? null : () => onSelect(index),
        );
      },
    );
  }
}

class _PreviewAvatar extends StatelessWidget {
  const _PreviewAvatar({required this.face});

  final PlayerFace face;

  static const diameter = 96.0;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: AppColors.cream.withValues(alpha: 0.55),
          width: 2,
        ),
      ),
      child: ClipOval(
        child: PlayerFaceImage(face: face, size: diameter),
      ),
    );
  }
}

class _MascotCell extends StatelessWidget {
  const _MascotCell({
    required this.face,
    required this.selected,
    required this.taken,
    required this.figma,
    required this.onTap,
    super.key,
  });

  final PlayerFace face;
  final bool selected;
  final bool taken;
  final bool figma;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    if (figma) {
      return Opacity(
        opacity: taken ? 0.3 : 1,
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(AppRadii.sm),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: _EditPlayerScreenState._figmaInputFill,
                borderRadius: BorderRadius.circular(AppRadii.sm),
                border: Border.all(
                  color: selected
                      ? AppColors.figmaCount
                      : _EditPlayerScreenState._figmaCellStroke,
                  width: selected ? 2 : 1,
                ),
              ),
              child: Center(
                child: PlayerFaceImage(
                  face: face,
                  size: _EditPlayerScreenState._figmaCellAvatarSize,
                ),
              ),
            ),
          ),
        ),
      );
    }

    return Opacity(
      opacity: taken ? 0.3 : 1,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onTap,
          customBorder: const CircleBorder(),
          child: DecoratedBox(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: selected
                  ? Border.all(color: AppColors.yellow, width: 2.5)
                  : null,
            ),
            child: Padding(
              padding: const EdgeInsets.all(2),
              child: ClipOval(child: PlayerFaceImage(face: face, size: 48)),
            ),
          ),
        ),
      ),
    );
  }
}
