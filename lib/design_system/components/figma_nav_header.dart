import 'nav_header_backdrop.dart';

/// Christmas header metrics from UI template `643:16425` / gather layout.
///
/// Face and pearl art are [NavHeaderBackdrop] and `NavPearlSweep`
/// (`header.png` / `Pearl sweep.png`).
abstract final class FigmaNavHeader {
  /// Native height of [NavHeaderBackdrop.asset].
  static const tileHeight = NavHeaderBackdrop.tileHeight;

  /// Header controls row: `py=17` inside the template header frame.
  static const controlsPaddingTop = 17.0;
}
