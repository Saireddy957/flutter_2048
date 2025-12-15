import 'package:flutter/material.dart';

import '../managers/settings.dart';
import '../models/difficulty.dart';
import '../const/colors.dart';
import 'button.dart';
import 'themed_background.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen>
    with SingleTickerProviderStateMixin {

  Difficulty _difficulty = Difficulty.normal;
  bool _mascot = true;
  bool _sound = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final d = await SettingsService.getDifficulty();
    final m = await SettingsService.getMascotEnabled();
    final s = await SettingsService.getSoundEnabled();

    setState(() {
      _difficulty = d;
      _mascot = m;
      _sound = s;
    });
  }

  Future<void> _saveAndClose() async {
    await SettingsService.setDifficulty(_difficulty);
    await SettingsService.setMascotEnabled(_mascot);
    await SettingsService.setSoundEnabled(_sound);

    if (mounted) Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        backgroundColor: boardColor,
        title: const Text('Settings'),
      ),
      body: ThemedBackground(
        child: Padding(
          padding: const EdgeInsets.all(16.0),

          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              // difficulty selection title
              const Text(
                'Default Difficulty',
                style: TextStyle(color: textColor),
              ),
              const SizedBox(height: 8),

              // difficulty options
              Row(
                children: Difficulty.values.map((d) {
                  return Padding(
                    padding: const EdgeInsets.only(right: 8.0),
                    child: ChoiceChip(
                      label: Text(
                        d.name[0].toUpperCase() + d.name.substring(1),
                      ),
                      selected: _difficulty == d,
                      onSelected: (_) {
                        setState(() => _difficulty = d);
                      },
                    ),
                  );
                }).toList(),
              ),

              const SizedBox(height: 16),

              // mascot animation toggle
              SwitchListTile(
                value: _mascot,
                title: const Text(
                  'Mascot animation',
                  style: TextStyle(color: textColor),
                ),
                onChanged: (v) => setState(() => _mascot = v),
              ),

              // sound effects toggle
              SwitchListTile(
                value: _sound,
                title: const Text(
                  'Sound effects',
                  style: TextStyle(color: textColor),
                ),
                onChanged: (v) => setState(() => _sound = v),
              ),

              const Spacer(),

              // save button
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ButtonWidget(
                  text: 'Save',
                  backgroundColor: Colors.orangeAccent,
                  textColor: Colors.white,
                  onPressed: _saveAndClose,
                ),
              )
            ],
          ),
        ),
      ),
    );
  }
}
