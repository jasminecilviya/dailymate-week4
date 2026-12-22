import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// Widget tests draw with a placeholder font unless the app's own fonts are
/// registered, and the golden screenshots of the usability sessions have to
/// look like the real thing. This loads Inter and the Material icon font into
/// the test binary.
Future<void> loadAppFonts() async {
  // Material widgets that draw outside the theme text (snack bars, the
  // floating button label) fall back to the default family, so Inter is
  // registered under that name as well.
  for (final family in ['Inter', 'Roboto', 'Ahem']) {
    final loader = FontLoader(family);
    for (final weight in ['Regular', 'Medium', 'SemiBold', 'Bold']) {
      final bytes = await File('assets/fonts/Inter-$weight.ttf').readAsBytes();
      loader.addFont(
        Future.value(ByteData.view(Uint8List.fromList(bytes).buffer)),
      );
    }
    await loader.load();
  }

  final icons = FontLoader('MaterialIcons');
  icons.addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'));
  await icons.load();
}
