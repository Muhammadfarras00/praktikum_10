import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/settings_provider.dart';

/// Tugas 2: halaman sambutan (hanya saat pertama kali aplikasi dibuka).
class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key});

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  final _nameController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _start() {
    context.read<SettingsProvider>().completeOnboarding(_nameController.text);
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(32),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 400),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Icon(Icons.waving_hand, size: 88, color: colors.primary),
                  const SizedBox(height: 24),
                  Text('Selamat datang!',
                      textAlign: TextAlign.center,
                      style: textTheme.headlineMedium),
                  const SizedBox(height: 8),
                  Text(
                    'Aplikasi ini menyimpan pengaturanmu, seperti tema dan '
                    'nama, agar tetap ada walaupun aplikasi ditutup.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: colors.onSurfaceVariant),
                  ),
                  const SizedBox(height: 32),
                  TextField(
                    controller: _nameController,
                    textInputAction: TextInputAction.done,
                    onSubmitted: (_) => _start(),
                    decoration: const InputDecoration(
                      labelText: 'Siapa namamu?',
                      hintText: 'Tulis namamu',
                      prefixIcon: Icon(Icons.person),
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 16),
                  FilledButton.icon(
                    onPressed: _start,
                    icon: const Icon(Icons.arrow_forward),
                    label: const Text('Mulai'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
