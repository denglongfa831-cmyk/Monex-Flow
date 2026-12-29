import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';

String _androidAttribute(String source, String element, String attribute) {
  final elementTag = RegExp('<$element\\b[^>]*>').firstMatch(source)!.group(0)!;
  return RegExp(
    'android:$attribute="([^"]+)"',
  ).firstMatch(elementTag)!.group(1)!;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('TV launcher icons meet density-specific minimum sizes', () async {
    const expectedSizes = {
      'mdpi': 80,
      'hdpi': 120,
      'xhdpi': 160,
      'xxhdpi': 240,
      'xxxhdpi': 320,
    };

    for (final MapEntry(key: density, value: size) in expectedSizes.entries) {
      final file = File(
        'android/app/src/main/res/'
        'mipmap-television-$density/ic_launcher.webp',
      );
      expect(file.existsSync(), isTrue, reason: 'missing ${file.path}');

      final codec = await ui.instantiateImageCodec(await file.readAsBytes());
      final frame = await codec.getNextFrame();
      expect(
        (frame.image.width, frame.image.height),
        (size, size),
        reason: file.path,
      );
      frame.image.dispose();
      codec.dispose();
    }
  });

  test('TV adaptive launcher icon stays centered in the safe zone', () async {
    final adaptiveIcon = File(
      'android/app/src/main/res/'
      'mipmap-television-anydpi-v26/ic_launcher.xml',
    ).readAsStringSync();
    expect(
      _androidAttribute(adaptiveIcon, 'foreground', 'drawable'),
      '@drawable/monex_flow_foreground',
    );
    expect(
      _androidAttribute(adaptiveIcon, 'background', 'drawable'),
      '@drawable/monex_flow_background',
    );

    final foreground = File(
      'android/app/src/main/res/drawable-nodpi/'
      'monex_flow_foreground.png',
    );
    final codec = await ui.instantiateImageCodec(
      await foreground.readAsBytes(),
    );
    final frame = await codec.getNextFrame();
    final image = frame.image;
    final data = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
    var left = image.width;
    var top = image.height;
    var right = 0;
    var bottom = 0;
    for (var y = 0; y < image.height; y++) {
      for (var x = 0; x < image.width; x++) {
        if (data!.getUint8((y * image.width + x) * 4 + 3) == 0) continue;
        if (x < left) left = x;
        if (y < top) top = y;
        if (x + 1 > right) right = x + 1;
        if (y + 1 > bottom) bottom = y + 1;
      }
    }
    final bounds = ui.Rect.fromLTRB(
      left / image.width * 108,
      top / image.height * 108,
      right / image.width * 108,
      bottom / image.height * 108,
    );
    const safeZone = ui.Rect.fromLTWH(18, 18, 72, 72);

    expect(bounds.left, greaterThanOrEqualTo(safeZone.left));
    expect(bounds.top, greaterThanOrEqualTo(safeZone.top));
    expect(bounds.right, lessThanOrEqualTo(safeZone.right));
    expect(bounds.bottom, lessThanOrEqualTo(safeZone.bottom));
    expect(bounds.center.dx, closeTo(safeZone.center.dx, 1));
    expect(bounds.center.dy, closeTo(safeZone.center.dy, 1));

    image.dispose();
    codec.dispose();
  });
}
