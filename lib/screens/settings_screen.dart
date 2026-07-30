import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/app_provider.dart';
import '../utils/constants.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final s = provider.strings;
    return Scaffold(
      appBar: AppBar(
        title: Text(s.settingsTitle),
      ),
      body: ListView(
        children: [
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Text(
              s.settingsLanguage,
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: kGreen800,
                    fontWeight: FontWeight.bold,
                  ),
            ),
          ),
          RadioListTile<String>(
            title: Text(s.settingsLanguageEnglish),
            value: 'en',
            groupValue: provider.locale,
            activeColor: kGreen800,
            onChanged: (v) => provider.setLocale(v!),
          ),
          RadioListTile<String>(
            title: Text(s.settingsLanguageMarathi),
            value: 'mr',
            groupValue: provider.locale,
            activeColor: kGreen800,
            onChanged: (v) => provider.setLocale(v!),
          ),
          const Divider(),
        ],
      ),
    );
  }
}
