import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

class CardService {
  static const _whatsappChannel = MethodChannel('birthday_reminder/whatsapp');

  Future<ShareResultStatus> captureAndShare({
    required GlobalKey repaintBoundaryKey,
    required String name,
    required String phoneNumber,
  }) async {
    final context = repaintBoundaryKey.currentContext;
    final renderObject = context?.findRenderObject();
    if (renderObject is! RenderRepaintBoundary) {
      throw StateError('The birthday card is not ready to export.');
    }
    final ui.Image image = await renderObject.toImage(pixelRatio: 3);
    try {
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      if (byteData == null) {
        throw StateError('The birthday card image could not be encoded.');
      }
      final bytes = byteData.buffer.asUint8List();
      return await _shareBytes(bytes, name, phoneNumber);
    } finally {
      image.dispose();
    }
  }

  Future<ShareResultStatus> _shareBytes(
    Uint8List bytes,
    String name,
    String phoneNumber,
  ) async {
    final directory = await getTemporaryDirectory();
    final safeName = name
        .trim()
        .replaceAll(RegExp(r'[^A-Za-z0-9_-]+'), '_')
        .replaceAll(RegExp(r'^_+|_+$'), '');
    final file = XFile.fromData(
      bytes,
      mimeType: 'image/png',
      name: 'birthday_${safeName.isEmpty ? 'card' : safeName}.png',
    );
    final caption = 'Happy Birthday $name! 🎂';
    final path = p.join(
      directory.path,
      'birthday_${safeName.isEmpty ? 'card' : safeName}.png',
    );
    await file.saveTo(path);
    final imageFile = XFile(path, mimeType: 'image/png');

    if (phoneNumber.trim().isNotEmpty) {
      for (final packageName in ['com.whatsapp', 'com.whatsapp.w4b']) {
        try {
          final opened = await _whatsappChannel.invokeMethod<bool>(
            'shareImage',
            {
              'path': path,
              'phone': phoneNumber,
              'caption': caption,
              'packageName': packageName,
            },
          );
          if (opened == true) return ShareResultStatus.success;
        } on PlatformException {
          // Continue to the next WhatsApp package or the system share sheet.
        } on MissingPluginException {
          break;
        }
      }
    }
    final result = await SharePlus.instance.share(
      ShareParams(files: [imageFile], text: caption, title: caption),
    );
    return result.status;
  }
}
