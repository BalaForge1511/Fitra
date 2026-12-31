import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/store.dart';
import 'core/theme.dart';
import 'features/forms.dart';
import 'features/screens.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final store = Store(await SharedPreferences.getInstance());
  runApp(ProviderScope(
    overrides: [storeProvider.overrideWith((ref) => store)],
    child: const FinanceApp(),
  ));
}

const paths = ['/', '/transactions', '/settings'];
const labels = ['Home', 'Transactions', 'Settings'];
const icons = [Icons.home_outlined, Icons.receipt_long_outlined, Icons.settings_outlined];

final router = GoRouter(routes: [
  ShellRoute(
    builder: (context, state, child) {
      final index = paths.indexOf(state.uri.path).clamp(0, 2);
      final wide = MediaQuery.sizeOf(context).width >= 600;
      return Scaffold(
        appBar: AppBar(title: Text(labels[index])),
        body: Row(children: [
          if (wide)
            NavigationRail(
              selectedIndex: index,
              labelType: NavigationRailLabelType.all,
              onDestinationSelected: (i) => context.go(paths[i]),
              destinations: [
                for (var i = 0; i < 3; i++)
                  NavigationRailDestination(
                      icon: Icon(icons[i]), label: Text(labels[i]))
              ],
            ),
          Expanded(child: child),
        ]),
        bottomNavigationBar: wide
            ? null
            : NavigationBar(
                selectedIndex: index,
                onDestinationSelected: (i) => context.go(paths[i]),
                destinations: [
                  for (var i = 0; i < 3; i++)
                    NavigationDestination(icon: Icon(icons[i]), label: labels[i])
                ],
              ),
        floatingActionButton: FloatingActionButton(
          tooltip: 'Add transaction',
          onPressed: () => showDialog<void>(
              context: context, builder: (_) => const TxForm()),
          child: const Icon(Icons.add),
        ),
      );
    },
    routes: [
      GoRoute(path: '/', builder: (_, __) => const HomeScreen()),
      GoRoute(path: '/transactions', builder: (_, __) => const TransactionsScreen()),
      GoRoute(path: '/settings', builder: (_, __) => const SettingsScreen()),
    ],
  ),
]);

class FinanceApp extends ConsumerWidget {
  const FinanceApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => MaterialApp.router(
        title: 'Finance',
        theme: themeFor(palettes[ref.watch(storeProvider).palette]),
        routerConfig: router,
      );
}
