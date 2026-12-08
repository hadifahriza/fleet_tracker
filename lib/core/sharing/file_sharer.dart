import 'dart:convert';
import 'dart:io';
import 'dart:ui' show Rect;

import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

/// Hands files and links to the system share sheet (share_plus): email,
/// chat apps, Drive or "Save to Files" on phones; the Windows share dialog
/// on desktop. Files are written to the app's temporary directory first.
class FileSharer {
  FileSharer({
    Future<Directory> Function() tempDirectory = getTemporaryDirectory,
    SharePlus? share,
  }) : _tempDirectory = tempDirectory,
       _share = share ?? SharePlus.instance;

  final Future<Directory> Function() _tempDirectory;
  final SharePlus _share;

  /// Throws if the file cannot be written or the platform cannot share
  /// files. The user dismissing the sheet returns normally.
  ///
  /// [byteOrderMark] starts the file with a UTF-8 BOM. CSV wants it (Excel
  /// then reads accented names correctly instead of guessing the system
  /// code page); JSON must not have one.
  Future<void> shareText({
    required String fileName,
    required String mimeType,
    required String content,
    bool byteOrderMark = false,
    String? subject,
    Rect? origin,
  }) async {
    final dir = await _tempDirectory();
    final file = File('${dir.path}${Platform.pathSeparator}$fileName');
    await file.writeAsBytes([
      if (byteOrderMark) ...[0xEF, 0xBB, 0xBF],
      ...utf8.encode(content),
    ]);

    final result = await _share.share(
      ShareParams(
        files: [XFile(file.path, mimeType: mimeType)],
        subject: subject,
        sharePositionOrigin: origin,
      ),
    );
    _check(result);
  }

  /// Shares a message, such as a link with a line of context, as text.
  Future<void> shareMessage(
    String text, {
    String? subject,
    Rect? origin,
  }) async {
    final result = await _share.share(
      ShareParams(text: text, subject: subject, sharePositionOrigin: origin),
    );
    _check(result);
  }

  static void _check(ShareResult result) {
    if (result.status == ShareResultStatus.unavailable) {
      throw UnsupportedError('Sharing is not available');
    }
  }
}
