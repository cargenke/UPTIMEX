import 'dart:io';

import 'package:path_provider/path_provider.dart';

/// Where customer conversation files are written so the phone's viewer can open them.
Future<Directory> customerFilesDir() async =>
    Directory('${(await getTemporaryDirectory()).path}${Platform.pathSeparator}customer_files');

/// Deletes every downloaded customer file (on sign-out / session end). Best effort.
Future<void> deleteCustomerFiles() async {
  try {
    final dir = await customerFilesDir();
    if (dir.existsSync()) await dir.delete(recursive: true);
  } on Object {
    // No plugin (tests) or the OS already cleared it.
  }
}
