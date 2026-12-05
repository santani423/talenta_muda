import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'app.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  // Font Poppins sudah dibundel di assets/fonts, jadi tidak perlu internet.
  GoogleFonts.config.allowRuntimeFetching = false;
  LucideIcons.forceCompileTimeTreeShaking();

  // Aplikasi ujian dirancang untuk orientasi potret.
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);

  runApp(const PsikoTestApp());
}
