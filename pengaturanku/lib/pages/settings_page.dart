import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/settings_provider.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  late final TextEditingController _nameController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(
      text: context.read<SettingsProvider>().userName,
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  // Nilai tambahan: reset semua pengaturan dengan konfirmasi.
  Future<void> _confirmReset() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Reset pengaturan?'),
        content: const Text(
            'Semua pengaturan dihapus dan halaman sambutan tampil lagi.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Reset'),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    await context.read<SettingsProvider>().resetAll();
    if (!mounted) return;
    // Kembali ke halaman paling awal agar onboarding terlihat.
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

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

          // Tugas 1: pilihan warna utama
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
                              // putih di warna gelap, hitam di warna terang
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
          const SizedBox(height: 24),

          // Nilai tambahan: ukuran huruf
          Text('Ukuran huruf', style: titleStyle),
          const SizedBox(height: 8),
          SegmentedButton<int>(
            segments: [
              for (int i = 0; i < SettingsProvider.fontSizeLabels.length; i++)
                ButtonSegment(
                  value: i,
                  label: Text(SettingsProvider.fontSizeLabels[i]),
                ),
            ],
            selected: {settings.fontSizeIndex},
            onSelectionChanged: (selection) =>
                settings.setFontSizeIndex(selection.first),
          ),
          const SizedBox(height: 24),

          Text('Nama tampilan', style: titleStyle),
          const SizedBox(height: 8),
          TextField(
            controller: _nameController,
            decoration: const InputDecoration(
              border: OutlineInputBorder(),
              hintText: 'Tulis namamu',
            ),
          ),
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: () async {
              await settings.setUserName(_nameController.text);
              if (!context.mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Nama disimpan')),
              );
            },
            icon: const Icon(Icons.save),
            label: const Text('Simpan nama'),
          ),
          const SizedBox(height: 32),

          OutlinedButton.icon(
            onPressed: _confirmReset,
            style: OutlinedButton.styleFrom(foregroundColor: colors.error),
            icon: const Icon(Icons.restart_alt),
            label: const Text('Reset pengaturan'),
          ),
        ],
      ),
    );
  }
}
