import 'package:flutter/material.dart';

import 'screens/splash_router.dart';
import 'theme/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const JumanjiTreasureApp());
}

class JumanjiTreasureApp extends StatelessWidget {
  const JumanjiTreasureApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Jumanji: Treasure Hunt',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      builder: (context, child) {
        final mq = MediaQuery.of(context);
        return MediaQuery(
          // Ukuran teks sistem dihormati, tapi dibatasi agar tata letak tidak pecah.
          data: mq.copyWith(
            textScaler: mq.textScaler.clamp(
              minScaleFactor: 0.9,
              maxScaleFactor: 1.4,
            ),
          ),
          // Tablet/layar lebar: konten dibatasi lebarnya dan dipusatkan.
          child: ColoredBox(
            color: AppColors.darkBrown,
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 900),
                child: child,
              ),
            ),
          ),
        );
      },
      home: const SplashRouter(),
    );
  }
}
