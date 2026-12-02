import 'dart:convert';
import 'dart:io';
import 'dart:ui' show Rect;

import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

/// Writes a file to the app's temporary directory and hands it to the
/// system share sheet (share_plus): email, chat apps, Drive or "Save to
/// Files" on phones; the Windows share dialog on desktop.
class ReportFileSharer {
  ReportFileSharer({
    Future<Directory> Function() tempDirectory = getTemporaryDirectory,
    SharePlus? share,
  }) : _tempDirectory = tempDirectory,
       _share = share ?? SharePlus.instance;

  final Future<Directory> Function() _tempDirectory;
  final SharePlus _share;

  /// Throws if the file cannot be written or the platform cannot share
  /// files. The user dismissing the sheet returns normally.
  Future<void> shareText({
    required String fileName,
    required String mimeType,
    required String content,
    String? subject,
    Rect? origin,
  }) async {
    final dir = await _tempDirectory();
    final file = File('${dir.path}${Platform.pathSeparator}$fileName');
    // A UTF-8 byte order mark makes Excel read accented names correctly
    // instead of guessing the system code page; other spreadsheets skip it.
    await file.writeAsBytes([0xEF, 0xBB, 0xBF, ...utf8.encode(content)]);

    final result = await _share.share(
      ShareParams(
        files: [XFile(file.path, mimeType: mimeType)],
        subject: subject,
        sharePositionOrigin: origin,
      ),
    );
    if (result.status == ShareResultStatus.unavailable) {
      throw UnsupportedError('File sharing is not available');
    }
  }
}
