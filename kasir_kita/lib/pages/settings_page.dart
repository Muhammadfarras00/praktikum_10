import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/settings_provider.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();
    final colors = Theme.of(context).colorScheme;
    final titleStyle = Theme.of(context).textTheme.titleMedium;

    return Scaffold(
      appBar: AppBar(title: const Text('Pengaturan')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('Tema', style: titleStyle),
          const SizedBox(height: 8),
          SegmentedButton<ThemeMode>(
            segments: const [
              ButtonSegment(
                  value: ThemeMode.light,
                  icon: Icon(Icons.light_mode),
                  label: Text('Terang')),
              ButtonSegment(
                  value: ThemeMode.dark,
                  icon: Icon(Icons.dark_mode),
                  label: Text('Gelap')),
              ButtonSegment(
                  value: ThemeMode.system,
                  icon: Icon(Icons.phone_android),
                  label: Text('Sistem')),
            ],
            selected: {settings.themeMode},
            onSelectionChanged: (selection) =>
                settings.setThemeMode(selection.first),
          ),
          const SizedBox(height: 24),
          Text('Warna utama', style: titleStyle),
          const SizedBox(height: 8),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              for (int i = 0; i < SettingsProvider.colorOptions.length; i++)
                Tooltip(
                  message: SettingsProvider.colorOptions[i].name,
                  child: GestureDetector(
                    onTap: () => settings.setColorIndex(i),
                    child: Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: SettingsProvider.colorOptions[i].color,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: settings.colorIndex == i
                              ? colors.onSurface
                              : Colors.transparent,
                          width: 3,
                        ),
                      ),
                      child: settings.colorIndex == i
                          ? Icon(
                              Icons.check,
                              color: ThemeData.estimateBrightnessForColor(
                                          SettingsProvider
                                              .colorOptions[i].color) ==
                                      Brightness.dark
                                  ? Colors.white
                                  : Colors.black,
                            )
                          : null,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 32),
          OutlinedButton.icon(
            onPressed: () => context.read<SettingsProvider>().resetAll(),
            style: OutlinedButton.styleFrom(foregroundColor: colors.error),
            icon: const Icon(Icons.restart_alt),
            label: const Text('Reset pengaturan'),
          ),
        ],
      ),
    );
  }
}
