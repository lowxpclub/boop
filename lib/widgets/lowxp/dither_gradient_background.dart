import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../theme/lowxp_palette.dart';

const _bayer = [
  [0, 8, 2, 10],
  [12, 4, 14, 6],
  [3, 11, 1, 9],
  [15, 7, 13, 5],
];

/// Rasterises the twilight sky as RGBA pixels: a 4×4 Bayer-ordered dither
/// from [LowxpPalette.skyTop] through [LowxpPalette.skyMid] to
/// [LowxpPalette.skyLow], weighted toward the bottom like a setting sun, with
/// a faint deterministic film grain keyed by [seed].
Uint8List renderDitherSky({
  required int width,
  required int height,
  required LowxpPalette palette,
  int seed = 7,
  int grain = 4,
}) {
  final out = Uint8List(width * height * 4);
  final stops = [palette.skyTop, palette.skyMid, palette.skyLow];
  List<int> rgb(Color c) => [
    (c.r * 255).round(),
    (c.g * 255).round(),
    (c.b * 255).round(),
  ];
  final rgbStops = stops.map(rgb).toList();
  const split = .55;

  for (var y = 0; y < height; y++) {
    final t = height <= 1 ? 1.0 : math.pow(y / (height - 1), 1.55).toDouble();
    final lower = t < split;
    final local = lower ? t / split : (t - split) / (1 - split);
    final from = rgbStops[lower ? 0 : 1];
    final to = rgbStops[lower ? 1 : 2];
    for (var x = 0; x < width; x++) {
      final threshold = (_bayer[y % 4][x % 4] + .5) / 16;
      final c = local > threshold ? to : from;
      final n = _noise(x, y, seed) % (grain * 2 + 1) - grain;
      final i = (y * width + x) * 4;
      out[i] = (c[0] + n).clamp(0, 255);
      out[i + 1] = (c[1] + n).clamp(0, 255);
      out[i + 2] = (c[2] + n).clamp(0, 255);
      out[i + 3] = 255;
    }
  }
  return out;
}

int _noise(int x, int y, int seed) {
  var h = x * 374761393 + y * 668265263 + seed * 2147483647;
  h = (h ^ (h >> 13)) * 1274126177;
  return (h ^ (h >> 16)) & 0x7fffffff;
}

/// Grid positions (on a 130×280 field) of the splash's pixel stars. Every
/// third star is a 4-point sparkle.
const _stars = [
  (22, 34),
  (98, 28),
  (45, 72),
  (112, 88),
  (18, 110),
  (82, 54),
  (64, 24),
  (105, 132),
];

/// Full-bleed dithered twilight with faint pixel stars. The sky is rendered
/// once per size at [columns] cells across and upscaled with nearest-neighbour
/// sampling so every dither cell stays crisp.
class DitherGradientBackground extends StatefulWidget {
  const DitherGradientBackground({
    super.key,
    this.child,
    this.columns = 130,
    this.stars = true,
    this.seed = 7,
  });

  final Widget? child;
  final int columns;
  final bool stars;
  final int seed;

  @override
  State<DitherGradientBackground> createState() =>
      _DitherGradientBackgroundState();
}

class _DitherGradientBackgroundState extends State<DitherGradientBackground> {
  ui.Image? _image;
  Object? _key;
  int _generation = 0;

  @override
  void dispose() {
    _image?.dispose();
    super.dispose();
  }

  void _ensure(Size size, LowxpPalette palette) {
    if (size.isEmpty) return;
    final w = widget.columns;
    final h = (w * size.height / size.width).round().clamp(1, 4096);
    final key = Object.hash(w, h, palette, widget.seed);
    if (key == _key) return;
    _key = key;
    final generation = ++_generation;
    final pixels = renderDitherSky(
      width: w,
      height: h,
      palette: palette,
      seed: widget.seed,
    );
    ui.decodeImageFromPixels(pixels, w, h, ui.PixelFormat.rgba8888, (image) {
      if (!mounted || generation != _generation) {
        image.dispose();
        return;
      }
      setState(() {
        _image?.dispose();
        _image = image;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final palette = LowxpPalette.of(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = constraints.biggest;
        _ensure(size, palette);
        return Stack(
          fit: StackFit.expand,
          children: [
            RepaintBoundary(
              child: CustomPaint(
                size: size,
                painter: _SkyPainter(
                  image: _image,
                  palette: palette,
                  stars: widget.stars,
                ),
              ),
            ),
            ?widget.child,
          ],
        );
      },
    );
  }
}

class _SkyPainter extends CustomPainter {
  const _SkyPainter({
    required this.image,
    required this.palette,
    required this.stars,
  });

  final ui.Image? image;
  final LowxpPalette palette;
  final bool stars;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final img = image;
    if (img == null) {
      canvas.drawRect(rect, Paint()..color = palette.skyTop);
    } else {
      canvas.drawImageRect(
        img,
        Rect.fromLTWH(0, 0, img.width.toDouble(), img.height.toDouble()),
        rect,
        Paint()..filterQuality = FilterQuality.none,
      );
    }
    if (!stars) return;
    final cell = Size(size.width / 130, size.height / 280);
    for (var i = 0; i < _stars.length; i++) {
      final (gx, gy) = _stars[i];
      final paint = Paint()
        ..color = i.isEven ? palette.highlight : palette.accent;
      void dot(int dx, int dy) => canvas.drawRect(
        Offset((gx + dx) * cell.width, (gy + dy) * cell.height) & cell,
        paint,
      );
      dot(0, 0);
      if (i % 3 == 0) {
        dot(-1, 0);
        dot(1, 0);
        dot(0, -1);
        dot(0, 1);
      }
    }
  }

  @override
  bool shouldRepaint(_SkyPainter old) =>
      old.image != image || old.palette != palette || old.stars != stars;
}
