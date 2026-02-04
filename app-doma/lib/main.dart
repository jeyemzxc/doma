import 'package:flutter/material.dart';
import 'screens/scan_screen.dart';
import 'screens/results_screen.dart';
import 'screens/history_screen.dart';
import 'screens/library_screen.dart';
import 'models/history_item.dart';
import 'services/ml_service.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const DomaApp());
}

class DomaApp extends StatelessWidget {
  const DomaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Doma',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF009465)),
        useMaterial3: true,
      ),
      home: const MainScreen(),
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
  PredictionResult? _latestPrediction;
  final List<HistoryItem> _historyItems = [];

  void _onPrediction(PredictionResult prediction) {
    setState(() {
      _latestPrediction = prediction;
      _historyItems.insert(0, HistoryItem(prediction: prediction));
      _currentIndex = 1; // Switch to results tab
    });
  }

  void _onDeleteHistoryItem(int index) {
    setState(() {
      _historyItems.removeAt(index);
    });
  }

  void _onClearAllHistory() {
    setState(() {
      _historyItems.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> screens = [
      ScanScreen(onPrediction: _onPrediction),
      ResultsScreen(prediction: _latestPrediction),
      HistoryScreen(
        items: _historyItems,
        onDeleteAt: _onDeleteHistoryItem,
        onClearAll: _onClearAllHistory,
      ),
      const LibraryScreen(),
    ];

    return Scaffold(
      body: IndexedStack(index: _currentIndex, children: screens),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildNavItem(0, Icons.camera_alt_outlined, 'Scan'),
                _buildNavItem(1, Icons.analytics_outlined, 'Results'),
                _buildNavItem(2, Icons.history_outlined, 'History'),
                _buildNavItem(3, Icons.library_books_outlined, 'Library'),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(int index, IconData icon, String label) {
    final isSelected = _currentIndex == index;
    return InkWell(
      onTap: () {
        setState(() {
          _currentIndex = index;
        });
      },
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected
              ? const Color(0xFF009465).withOpacity(0.1)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              color: isSelected ? const Color(0xFF009465) : Colors.grey[600],
              size: 24,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                color: isSelected ? const Color(0xFF009465) : Colors.grey[600],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
