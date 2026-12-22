import 'package:material_ui/material_ui.dart';

import '../app_info.dart';
import '../app_navigator.dart';
import '../state/app_scope.dart';
import '../theme/app_theme.dart';
import 'about_screen.dart';
import 'add_task_screen.dart';
import 'home_screen.dart';
import 'settings_screen.dart';
import 'tasks_screen.dart';

/// Holds the three tabs and the shared "Add task" button.
///
/// [initialTab] lets the web build open straight into Tasks or Settings, which
/// is also how the design screenshots are captured.
class RootShell extends StatefulWidget {
  const RootShell({super.key, this.initialTab = 0});

  final int initialTab;

  @override
  State<RootShell> createState() => _RootShellState();
}

class _RootShellState extends State<RootShell> {
  late int _index = widget.initialTab;

  void _selectTab(int index) {
    if (index == _index) return;
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    setState(() => _index = index);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: [
          HomeScreen(onViewAllTasks: () => _selectTab(1)),
          const TasksScreen(),
          const SettingsScreen(),
        ],
      ),
      floatingActionButton: _index == 2
          ? null
          : FloatingActionButton.extended(
              onPressed: () => Navigator.of(context).pushNamed('/add'),
              icon: const Icon(Icons.add_rounded),
              label: const Text('Add task'),
            ),
      bottomNavigationBar: _NavigationBar(
        selectedIndex: _index,
        onSelect: _selectTab,
      ),
    );
  }
}

class _NavigationBar extends StatelessWidget {
  const _NavigationBar({required this.selectedIndex, required this.onSelect});

  final int selectedIndex;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Container(
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: palette.border)),
        color: palette.surface,
      ),
      child: NavigationBar(
        selectedIndex: selectedIndex,
        onDestinationSelected: onSelect,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.checklist_outlined),
            selectedIcon: Icon(Icons.checklist_rounded),
            label: 'Tasks',
          ),
          NavigationDestination(
            icon: Icon(Icons.settings_outlined),
            selectedIcon: Icon(Icons.settings_rounded),
            label: 'Settings',
          ),
        ],
      ),
    );
  }
}

/// The single place where routes are named, so a link like `#/tasks` on the
/// web opens the same screen the bottom bar does.
abstract final class Routes {
  static const home = '/';
  static const tasks = '/tasks';
  static const settings = '/settings';
  static const add = '/add';
  static const about = '/about';

  static Map<String, WidgetBuilder> get table => {
    home: (_) => const RootShell(),
    tasks: (_) => const RootShell(initialTab: 1),
    settings: (_) => const RootShell(initialTab: 2),
    add: (_) => const AddTaskScreen(),
    about: (_) => const AboutScreen(),
  };
}

/// The app itself: themes come from Settings and are applied immediately.
class DailyMateApp extends StatelessWidget {
  const DailyMateApp({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = AppScope.of(context).settings;
    return MaterialApp(
      title: AppInfo.name,
      navigatorKey: appNavigatorKey,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: settings.theme.mode,
      routes: Routes.table,
      builder: (context, child) => child ?? const SizedBox.shrink(),
    );
  }
}
