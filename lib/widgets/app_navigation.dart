
import '../core/app_export.dart';

// TODO: Replace selectedIndex state management with Riverpod/Bloc for production
class AppNavigation extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onDestinationSelected;

  const AppNavigation({
    super.key,
    required this.currentIndex,
    required this.onDestinationSelected,
  });

  @override
  Widget build(BuildContext context) {
    final isTablet = MediaQuery.of(context).size.width >= 600;
    if (isTablet) {
      return _buildNavigationRail(context);
    }
    return _buildBottomNav(context);
  }

  Widget _buildBottomNav(BuildContext context) {
    final theme = Theme.of(context);
    return NavigationBar(
      selectedIndex: currentIndex,
      onDestinationSelected: onDestinationSelected,
      backgroundColor: theme.colorScheme.surface,
      indicatorColor: AppTheme.primaryContainer,
      elevation: 3,
      shadowColor: Colors.black.withAlpha(20),
      height: 72,
      labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
      animationDuration: const Duration(milliseconds: 200),
      destinations: _buildDestinations(context),
    );
  }

  Widget _buildNavigationRail(BuildContext context) {
    final theme = Theme.of(context);
    return NavigationRail(
      selectedIndex: currentIndex,
      onDestinationSelected: onDestinationSelected,
      backgroundColor: theme.colorScheme.surface,
      indicatorColor: AppTheme.primaryContainer,
      extended: MediaQuery.of(context).size.width >= 840,
      labelType: MediaQuery.of(context).size.width >= 840
          ? NavigationRailLabelType.none
          : NavigationRailLabelType.all,
      selectedIconTheme: const IconThemeData(
        color: AppTheme.primary700,
        size: 22,
      ),
      unselectedIconTheme: const IconThemeData(
        color: AppTheme.mutedColor,
        size: 22,
      ),
      selectedLabelTextStyle: GoogleFonts.plusJakartaSans(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        color: AppTheme.primary700,
      ),
      unselectedLabelTextStyle: GoogleFonts.plusJakartaSans(
        fontSize: 12,
        fontWeight: FontWeight.w400,
        color: AppTheme.mutedColor,
      ),
      destinations: const [
        NavigationRailDestination(
          icon: Icon(Icons.home_outlined),
          selectedIcon: Icon(Icons.home_rounded),
          label: Text('Home'),
        ),
        NavigationRailDestination(
          icon: Icon(Icons.how_to_reg_outlined),
          selectedIcon: Icon(Icons.how_to_reg_rounded),
          label: Text('Attendance'),
        ),
        NavigationRailDestination(
          icon: Icon(Icons.class_outlined),
          selectedIcon: Icon(Icons.class_rounded),
          label: Text('Classes'),
        ),
        NavigationRailDestination(
          icon: Icon(Icons.assignment_outlined),
          selectedIcon: Icon(Icons.assignment_rounded),
          label: Text('Exams'),
        ),
        NavigationRailDestination(
          icon: Icon(Icons.chat_bubble_outline_rounded),
          selectedIcon: Icon(Icons.chat_bubble_rounded),
          label: Text('Messages'),
        ),
      ],
    );
  }

  List<NavigationDestination> _buildDestinations(BuildContext context) {
    return const [
      NavigationDestination(
        icon: Icon(Icons.home_outlined),
        selectedIcon: Icon(Icons.home_rounded),
        label: 'Home',
        tooltip: 'Home',
      ),
      NavigationDestination(
        icon: Icon(Icons.how_to_reg_outlined),
        selectedIcon: Icon(Icons.how_to_reg_rounded),
        label: 'Attendance',
        tooltip: 'Attendance',
      ),
      NavigationDestination(
        icon: Icon(Icons.class_outlined),
        selectedIcon: Icon(Icons.class_rounded),
        label: 'Classes',
        tooltip: 'Classes',
      ),
      NavigationDestination(
        icon: Icon(Icons.assignment_outlined),
        selectedIcon: Icon(Icons.assignment_rounded),
        label: 'Exams',
        tooltip: 'Exams',
      ),
      NavigationDestination(
        icon: Icon(Icons.chat_bubble_outline_rounded),
        selectedIcon: Icon(Icons.chat_bubble_rounded),
        label: 'Messages',
        tooltip: 'Messages',
      ),
    ];
  }
}
