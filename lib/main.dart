import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:provider/provider.dart';

import 'providers/app_provider.dart';
import 'screens/crops_screen.dart';
import 'screens/expenses_screen.dart';
import 'screens/harvest_screen.dart';
import 'screens/analysis_screen.dart';
import 'screens/settings_screen.dart';
import 'utils/constants.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();
  await Hive.openBox('crops');
  await Hive.openBox('expenses');
  await Hive.openBox('harvest_events');
  await Hive.openBox('sales');
  await Hive.openBox('settings');
  runApp(
    ChangeNotifierProvider(
      create: (_) => AppProvider(),
      child: const KhetBookApp(),
    ),
  );
}

class KhetBookApp extends StatelessWidget {
  const KhetBookApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'KhetBook',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: kGreen800,
          brightness: Brightness.light,
        ),
        useMaterial3: true,
        appBarTheme: const AppBarTheme(
          backgroundColor: kGreen800,
          foregroundColor: Colors.white,
          elevation: 0,
        ),
        floatingActionButtonTheme: const FloatingActionButtonThemeData(
          backgroundColor: kGreen800,
          foregroundColor: Colors.white,
        ),
        chipTheme: ChipThemeData(
          selectedColor: kGreen800.withOpacity(0.15),
        ),
      ),
      home: const _HomeScreen(),
    );
  }
}

class _HomeScreen extends StatefulWidget {
  const _HomeScreen();

  @override
  State<_HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<_HomeScreen> {
  int _index = 0;

  static const _screens = [
    CropsScreen(),
    ExpensesScreen(),
    HarvestScreen(),
    AnalysisScreen(),
    SettingsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Consumer<AppProvider>(
      builder: (context, provider, _) {
        final s = provider.strings;
        return Scaffold(
          body: _screens[_index],
          bottomNavigationBar: NavigationBar(
            selectedIndex: _index,
            onDestinationSelected: (i) => setState(() => _index = i),
            destinations: [
              NavigationDestination(
                icon: const Icon(Icons.grass_outlined),
                selectedIcon: const Icon(Icons.grass),
                label: s.navCrops,
              ),
              NavigationDestination(
                icon: const Icon(Icons.receipt_long_outlined),
                selectedIcon: const Icon(Icons.receipt_long),
                label: s.navExpenses,
              ),
              NavigationDestination(
                icon: const Icon(Icons.agriculture_outlined),
                selectedIcon: const Icon(Icons.agriculture),
                label: s.navHarvest,
              ),
              NavigationDestination(
                icon: const Icon(Icons.bar_chart_outlined),
                selectedIcon: const Icon(Icons.bar_chart),
                label: s.navAnalysis,
              ),
              NavigationDestination(
                icon: const Icon(Icons.settings_outlined),
                selectedIcon: const Icon(Icons.settings),
                label: s.navSettings,
              ),
            ],
          ),
        );
      },
    );
  }
}
