import 'package:flutter/material.dart';
import 'dart:io';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'screens/hike_list_screen.dart';
import 'screens/search_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  if (Platform.isWindows || Platform.isLinux) {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  }
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'M-Hike',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
        appBarTheme: AppBarTheme(
          backgroundColor: ColorScheme.fromSeed(seedColor: Colors.teal).primary,
          foregroundColor: ColorScheme.fromSeed(seedColor: Colors.teal).onPrimary,
          centerTitle: true,
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: ColorScheme.fromSeed(seedColor: Colors.teal).primary,
            foregroundColor: ColorScheme.fromSeed(seedColor: Colors.teal).onPrimary,
            minimumSize: const Size(double.infinity, 44),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          filled: true,
          fillColor: ColorScheme.fromSeed(seedColor: Colors.teal).surface,
          isDense: false,
          contentPadding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
        ),
        navigationBarTheme: NavigationBarThemeData(
          backgroundColor: ColorScheme.fromSeed(seedColor: Colors.teal).surface,
          indicatorColor: ColorScheme.fromSeed(seedColor: Colors.teal).secondaryContainer,
        ),
      ),
      home: const HomeScreen(),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int index = 0;

  @override
  Widget build(BuildContext context) {
    final pages = [const HikeListScreen(), const SearchScreen()];
    return Scaffold(
      appBar: AppBar(title: const Text('M-Hike')),
      body: pages[index],
      bottomNavigationBar: NavigationBar(
        selectedIndex: index,
        destinations: const [
          NavigationDestination(icon: Icon(Icons.list), label: 'Chuyến đi'),
          NavigationDestination(icon: Icon(Icons.search), label: 'Tìm kiếm'),
        ],
        onDestinationSelected: (i) => setState(() => index = i),
      ),
    );
  }
}
