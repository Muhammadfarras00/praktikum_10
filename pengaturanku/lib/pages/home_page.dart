import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/settings_provider.dart';
import 'settings_page.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  String _themeLabel(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.light:
        return 'Terang';
      case ThemeMode.dark:
        return 'Gelap';
      case ThemeMode.system:
        return 'Ikuti sistem';
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();
    // Semua warna diambil dari colorScheme, bukan ditulis langsung
    // (Colors.white dan sejenisnya), sehingga otomatis cocok di mode gelap.
    final colors = Theme.of(context).colorScheme;
    final name = settings.userName.isEmpty ? 'Tamu' : settings.userName;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Pengaturanku'),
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
        child: SingleChildScrollView(
          child: Card(
            margin: const EdgeInsets.all(24),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.waving_hand, size: 56, color: colors.primary),
                  const SizedBox(height: 16),
                  Text('Halo, $name!',
                      style: Theme.of(context).textTheme.headlineSmall),
                  const SizedBox(height: 8),
                  Text('Tema saat ini: ${_themeLabel(settings.themeMode)}',
                      style: TextStyle(color: colors.onSurfaceVariant)),
                  Text('Warna: ${settings.colorName}',
                      style: TextStyle(color: colors.onSurfaceVariant)),
                  Text('Ukuran huruf: ${settings.fontSizeLabel}',
                      style: TextStyle(color: colors.onSurfaceVariant)),
                  const SizedBox(height: 20),
                  // Pratinjau warna tema (ikut berubah saat tema diganti)
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _swatch('Primer', colors.primary, colors.onPrimary),
                      _swatch('Sekunder', colors.secondaryContainer,
                          colors.onSecondaryContainer),
                      _swatch('Tersier', colors.tertiaryContainer,
                          colors.onTertiaryContainer),
                      _swatch('Permukaan', colors.surfaceContainerHighest,
                          colors.onSurface),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _swatch(String label, Color background, Color foreground) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(label, style: TextStyle(color: foreground, fontSize: 12)),
    );
  }
}
