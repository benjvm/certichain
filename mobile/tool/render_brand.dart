// Run from mobile with flutter test tool/render_brand.dart after npm ci in tool.
import 'dart:convert';
import 'dart:io';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/app/theme/app_colors.dart';
import 'package:mobile/core/widgets/certichain_logo.dart';

void main() {
  test('Render native and Web icons from the Flutter mark', () async {
    const ios = 'ios/Runner/Assets.xcassets';
    final catalog = jsonDecode(
      await File('$ios/AppIcon.appiconset/Contents.json').readAsString(),
    ) as Map<String, dynamic>;
    final targets = <String, int>{
      for (final (dpi, size) in const [
        ('mdpi', 48),
        ('hdpi', 72),
        ('xhdpi', 96),
        ('xxhdpi', 144),
        ('xxxhdpi', 192),
      ])
        'android/app/src/main/res/mipmap-$dpi/ic_launcher.png': size,
      'web/favicon.png': 32,
      for (final size in [192, 512]) ...{
        'web/icons/Icon-$size.png': size,
        'web/icons/Icon-maskable-$size.png': size,
      },
      for (final scale in [1, 2, 3])
        '$ios/LaunchImage.imageset/LaunchImage${scale == 1 ? '' : '@${scale}x'}.png':
            104 * scale,
    };
    for (final icon
        in (catalog['images'] as List<dynamic>).cast<Map<String, dynamic>>()) {
      final points = double.parse((icon['size'] as String).split('x').first);
      final scale = int.parse((icon['scale'] as String).split('x').first);
      targets['$ios/AppIcon.appiconset/${icon['filename']}'] = (points * scale)
          .round();
    }
    for (final entry in targets.entries) {
      final size = entry.value;
      final recorder = PictureRecorder();
      final canvas = Canvas(recorder);
      canvas.drawColor(AppColors.brandPrimaryDark, BlendMode.src);
      canvas.scale(size / 72);
      canvas.translate(13, 12);
      drawMark(canvas, AppColors.mint);
      final picture = recorder.endRecording();
      final image = await picture.toImage(size, size);
      final bytes = await image.toByteData(format: ImageByteFormat.png);
      await File(entry.key).writeAsBytes(bytes!.buffer.asUint8List());
      image.dispose();
      picture.dispose();
    }
    // App Store icons require RGB PNGs without an alpha channel.
    final result = await Process.run('node', [
      '-e',
      r'''
     const fs = require('node:fs');
     const {PNG} = require('pngjs');
     const dir = '../ios/Runner/Assets.xcassets/AppIcon.appiconset/';
     for (const {filename} of JSON.parse(fs.readFileSync(dir + 'Contents.json')).images) {
       const icon = PNG.sync.read(fs.readFileSync(dir + filename));
       fs.writeFileSync(dir + filename, PNG.sync.write(icon, {colorType: 2}));
     }
   ''',
    ], workingDirectory: 'tool');
    expect(result.exitCode, 0, reason: result.stderr.toString());
  });
}
