import 'package:material_ui/material_ui.dart';

/// One destination of an [AppBottomNavigationBar].
class AppBottomNavItem {
  const AppBottomNavItem({
    required this.label,
    required this.icon,
    this.selectedIcon,
  });

  final String label;
  final IconData icon;
  final IconData? selectedIcon;
}

/// Material 3 bottom navigation bar with role-specific destinations.
class AppBottomNavigationBar extends StatelessWidget {
  const AppBottomNavigationBar({
    super.key,
    required this.items,
    required this.currentIndex,
    required this.onSelected,
  }) : assert(
         items.length >= 2 && items.length <= 5,
         'Bottom navigation supports 2 to 5 items',
       );

  final List<AppBottomNavItem> items;
  final int currentIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    return NavigationBar(
      selectedIndex: currentIndex,
      onDestinationSelected: onSelected,
      destinations: [
        for (final item in items)
          NavigationDestination(
            icon: Icon(item.icon),
            selectedIcon: item.selectedIcon == null
                ? null
                : Icon(item.selectedIcon),
            label: item.label,
          ),
      ],
    );
  }
}
