import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'pages/catalog_page.dart';
import 'pages/pos_page.dart';
import 'pages/settings_page.dart';
import 'providers/settings_provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final settings = SettingsProvider();
  await settings.load(); // baca pengaturan sebelum runApp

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

    return MaterialApp(
      title: 'KasirKita',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: settings.seedColor,
        brightness: Brightness.light,
      ),
      darkTheme: ThemeData(
        colorSchemeSeed: settings.seedColor,
        brightness: Brightness.dark,
      ),
      themeMode: settings.themeMode,
      home: const MainMenu(),
    );
  }
}

class MainMenu extends StatelessWidget {
  const MainMenu({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Sistem Kasir'),
        actions: [
          IconButton(
            tooltip: 'Pengaturan',
            icon: const Icon(Icons.settings),
            onPressed: () => Navigator.push(context,
                MaterialPageRoute(builder: (context) => const SettingsPage())),
          ),
        ],
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            FilledButton.icon(
              onPressed: () => Navigator.push(context,
                  MaterialPageRoute(builder: (context) => const POSPage())),
              icon: const Icon(Icons.point_of_sale),
              label: const Text('Masuk ke Mesin Kasir'),
            ),
            const SizedBox(height: 20),
            OutlinedButton.icon(
              onPressed: () => Navigator.push(context,
                  MaterialPageRoute(builder: (context) => const CatalogPage())),
              icon: const Icon(Icons.qr_code),
              label: const Text('Lihat Katalog (Sumber QR)'),
            ),
          ],
        ),
      ),
    );
  }
}
