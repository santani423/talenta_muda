import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'core/constants/app_strings.dart';
import 'core/network/api_client.dart';
import 'core/state/app_state.dart';
import 'core/theme/app_theme.dart';
import 'data/repositories/auth_repository.dart';
import 'data/repositories/exam_repository.dart';
import 'data/repositories/registration_repository.dart';
import 'data/storage/session_storage.dart';
import 'navigation/app_router.dart';
import 'navigation/app_routes.dart';

class PsikoTestApp extends StatefulWidget {
  const PsikoTestApp({super.key, this.state});

  /// Dapat diisi saat pengujian. Default: seluruh data dari API Laravel.
  final AppState? state;

  @override
  State<PsikoTestApp> createState() => _PsikoTestAppState();
}

class _PsikoTestAppState extends State<PsikoTestApp> {
  late final AppState _state = widget.state ?? _createState();

  static AppState _createState() {
    final client = ApiClient();
    final storage = SharedPrefsSessionStorage();
    return AppState(
      authRepository: ApiAuthRepository(client: client, storage: storage),
      examRepository: ApiExamRepository(client: client),
      registrationRepository: ApiRegistrationRepository(),
      storage: storage,
    );
  }

  @override
  void dispose() {
    if (widget.state == null) _state.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppScope(
      state: _state,
      child: MaterialApp(
        title: AppStrings.appName,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        locale: const Locale('id', 'ID'),
        supportedLocales: const [Locale('id', 'ID')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        initialRoute: AppRoutes.splash,
        onGenerateRoute: AppRouter.onGenerateRoute,
        builder: (context, child) {
          // Batasi skala teks agar layout tetap rapi pada pengaturan font besar.
          final mediaQuery = MediaQuery.of(context);
          return MediaQuery(
            data: mediaQuery.copyWith(
              textScaler: mediaQuery.textScaler.clamp(
                minScaleFactor: 0.9,
                maxScaleFactor: 1.3,
              ),
            ),
            child: child!,
          );
        },
      ),
    );
  }
}
