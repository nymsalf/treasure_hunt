import 'package:flutter/material.dart';
import '../services/audio_service.dart';
import '../services/storage_service.dart';
import '../theme/app_theme.dart';
import 'onboarding_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _sfx = AudioService.sfxOn;
  bool _music = AudioService.musicOn;

  Future<void> _reset() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Reset semua progres?'),
        content: const Text('Koin, bintang, item, dan pencapaian akan dihapus.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Batal')),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.red, foregroundColor: Colors.white),
            child: const Text('Reset'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    await StorageService.resetAllProgress();
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
        fadeRoute(const OnboardingScreen()), (_) => false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('PENGATURAN')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SwitchListTile(
            value: _sfx,
            activeThumbColor: AppColors.orange,
            title: const Text('Efek suara & getar'),
            onChanged: (v) async {
              setState(() => _sfx = v);
              await AudioService.setSfx(v);
            },
          ),
          SwitchListTile(
            value: _music,
            activeThumbColor: AppColors.orange,
            title: const Text('Musik latar'),
            onChanged: (v) async {
              setState(() => _music = v);
              await AudioService.setMusic(v);
            },
          ),
          const Divider(height: 32),
          ListTile(
            leading: const Icon(Icons.delete_forever, color: AppColors.red),
            title: const Text('Reset progres'),
            subtitle: const Text('Mulai petualangan dari awal.'),
            onTap: _reset,
          ),
          const Padding(
            padding: EdgeInsets.only(top: 24),
            child: Text(
              'Font: Cinzel (SIL Open Font License). Efek suara & ikon dibuat khusus untuk proyek ini.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 11.5, color: AppColors.brown),
            ),
          ),
        ],
      ),
    );
  }
}
