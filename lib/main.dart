import 'package:flutter/material.dart';
import 'package:h5_ccb_cifra/theme/app_theme.dart';
import 'package:h5_ccb_cifra/views/home.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Future.wait([
    ThemeController.instance.load(),
    FontSizeController.instance.load(),
  ]);
  runApp(const H5CcbCifraApp());
}

class H5CcbCifraApp extends StatelessWidget {
  const H5CcbCifraApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: ThemeController.instance,
      builder: (context, themeMode, _) {
        return MaterialApp(
          title: 'H5 CCB Cifra',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: themeMode,
          home: const HomeView(),
        );
      },
    );
  }
}
