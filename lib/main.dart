import 'package:flutter/material.dart';
import 'package:body_count_detector/screens/home_screen.dart';
import 'package:body_count_detector/screens/journal_screen.dart';
import 'package:body_count_detector/screens/stats_screen.dart';
import 'package:body_count_detector/screens/body_count_detector_screen.dart';
import 'package:body_count_detector/utils/theme.dart';
import 'package:body_count_detector/widgets/animated_page_view.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Body Count Detector',
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.system,
      home: const MainScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;

  final List<Widget> _screens = [
    const HomeScreen(),
    const BodyCountDetectorScreen(),
    const JournalScreen(),
    const StatsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AnimatedPageView(
        child: _screens[_currentIndex],
      ),
      bottomNavigationBar: NavigationBar(
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.radar),
            label: 'Detector',
          ),
          NavigationDestination(
            icon: Icon(Icons.face),
            label: 'Image Detect',
          ),
          NavigationDestination(
            icon: Icon(Icons.book),
            label: 'Journal',
          ),
          NavigationDestination(
            icon: Icon(Icons.bar_chart),
            label: 'Stats',
          ),
        ],
        selectedIndex: _currentIndex,
        onDestinationSelected: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
      ),
    );
  }
}
