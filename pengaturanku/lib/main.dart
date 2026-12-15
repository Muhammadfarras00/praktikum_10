import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'pages/home_page.dart';
import 'pages/onboarding_page.dart';
import 'providers/settings_provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Pengaturan dibaca SEBELUM runApp agar langsung tampil dengan tema yang
  // benar, tanpa "berkedip".
  final settings = SettingsProvider();
  await settings.load();

  runApp(
    ChangeNotifierProvider.value(
      value: settings,
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();
    final seed = settings.seedColor; // Tugas 1: warna pilihan pengguna

    return MaterialApp(
      title: 'Pengaturanku',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: seed,
        brightness: Brightness.light,
      ),
      darkTheme: ThemeData(
        colorSchemeSeed: seed,
        brightness: Brightness.dark,
      ),
      themeMode: settings.themeMode, // terang / gelap / ikuti sistem
      // Nilai tambahan: ukuran huruf. Dikalikan dengan ukuran huruf sistem
      // agar pengaturan aksesibilitas HP tetap dihormati.
      builder: (context, child) {
        final mq = MediaQuery.of(context);
        return MediaQuery(
          data: mq.copyWith(
            textScaler:
                TextScaler.linear(mq.textScaler.scale(1.0) * settings.fontScale),
          ),
          child: child!,
        );
      },
      home: const AppGate(),
    );
  }
}

/// Tugas 2: halaman onboarding hanya tampil saat pertama kali dibuka.
class AppGate extends StatelessWidget {
  const AppGate({super.key});

  @override
  Widget build(BuildContext context) {
    final done = context.watch<SettingsProvider>().onboardingDone;
    return done ? const HomePage() : const OnboardingPage();
  }
}
