import 'package:flutter/material.dart';
import '../config/app_theme.dart';
import '../state/app_state.dart';
import 'assessment_screen.dart';
import 'careers_screen.dart';
import 'dashboard_screen.dart';
import 'home_screen.dart';
import 'mentor_screen.dart';
import 'resources_screen.dart';

class ShellScreen extends StatefulWidget {
  const ShellScreen({super.key});

  @override
  State<ShellScreen> createState() => _ShellScreenState();
}

class _ShellScreenState extends State<ShellScreen> {
  int _lastHandledAdvisorNonce = 0;

  static const List<Widget> _pages = [
    HomeScreen(),
    AssessmentScreen(),
    CareersScreen(),
    ResourcesScreen(),
    DashboardScreen(),
  ];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final state = AppStateScope.of(context);
    if (state.advisorOpenNonce != _lastHandledAdvisorNonce) {
      _lastHandledAdvisorNonce = state.advisorOpenNonce;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _openAdvisorModal();
      });
    }
  }

  void _openAdvisorModal() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const MentorScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);

    return Scaffold(
      body: IndexedStack(
        index: state.activeTabIndex.clamp(0, _pages.length - 1),
        children: _pages,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openAdvisorModal,
        backgroundColor: AppTheme.inkPrimary,
        foregroundColor: Colors.white,
        elevation: 3,
        icon: const Icon(Icons.auto_awesome_rounded, size: 19),
        label: const Text(
          'AI Advisor',
          style: TextStyle(fontWeight: FontWeight.w800, fontSize: 12.5),
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: state.activeTabIndex.clamp(0, _pages.length - 1),
        onDestinationSelected: state.setTab,
        backgroundColor: AppTheme.bgSurface,
        indicatorColor: AppTheme.brandBlueSoft,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded, color: AppTheme.brandBlue),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.tune_outlined),
            selectedIcon: Icon(Icons.tune_rounded, color: AppTheme.brandBlue),
            label: 'Matrix',
          ),
          NavigationDestination(
            icon: Icon(Icons.explore_outlined),
            selectedIcon: Icon(Icons.explore_rounded, color: AppTheme.brandBlue),
            label: 'Careers',
          ),
          NavigationDestination(
            icon: Icon(Icons.video_library_outlined),
            selectedIcon:
                Icon(Icons.video_library_rounded, color: AppTheme.brandBlue),
            label: 'Resources',
          ),
          NavigationDestination(
            icon: Icon(Icons.space_dashboard_outlined),
            selectedIcon:
                Icon(Icons.space_dashboard_rounded, color: AppTheme.brandBlue),
            label: 'Workspace',
          ),
        ],
      ),
    );
  }
}
