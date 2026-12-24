import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// A file the person chose. [read] is separate, so a file that is too big is never loaded.
class ChosenFile {
  const ChosenFile({required this.name, required this.size, required this.read});
  final String name;
  final int size;
  final Future<Uint8List> Function() read;
  static const _mime = {'pdf': 'application/pdf', 'jpg': 'image/jpeg', 'jpeg': 'image/jpeg', 'png': 'image/png', 'webp': 'image/webp'};

  /// Null when the type is not accepted.
  String? get mime => _mime[name.split('.').last.toLowerCase()];
  bool get isImage => mime?.startsWith('image/') ?? false;
}

/// Tests replace this with a file of their own.
final filePickerProvider = Provider<Future<ChosenFile?> Function()>((_) => () async {
      final f = await FilePicker.pickFile(type: FileType.custom, allowedExtensions: ChosenFile._mime.keys.toList());
      return f == null ? null : ChosenFile(name: f.name, size: await f.length() ?? (await f.readAsBytes()).length, read: f.readAsBytes);
    });
