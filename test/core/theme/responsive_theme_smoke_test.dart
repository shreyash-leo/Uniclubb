import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:uniclub/core/theme/app_theme.dart';

void main() {
  for (final width in [320.0, 360.0, 375.0, 390.0, 414.0, 430.0]) {
    testWidgets('design primitives fit a ${width.toInt()}px mobile viewport',
        (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = Size(width, 844);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: DefaultTabController(
            length: 3,
            child: Scaffold(
              appBar: AppBar(
                title: const Text('UniClub'),
                actions: [
                  IconButton(
                    onPressed: () {},
                    icon: const Icon(Icons.notifications_outlined),
                  ),
                ],
                bottom: const TabBar(
                  tabs: [
                    Tab(height: 44, text: 'Discover'),
                    Tab(height: 44, text: 'My clubs'),
                    Tab(height: 44, text: 'Leaderboard'),
                  ],
                ),
              ),
              body: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  const TextField(
                    decoration: InputDecoration(
                      hintText: 'Search clubs and events',
                      prefixIcon: Icon(Icons.search),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Campus event',
                              style: AppTheme.light.textTheme.titleMedium),
                          const SizedBox(height: 4),
                          const Text('Workshop · Thu, 20 Aug · 11:24 AM'),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                child: OutlinedButton(
                                  onPressed: () {},
                                  child: const Text('Details'),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: FilledButton(
                                  onPressed: () {},
                                  child: const Text('Register'),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              bottomNavigationBar: NavigationBar(
                selectedIndex: 0,
                destinations: const [
                  NavigationDestination(
                      icon: Icon(Icons.home_outlined), label: 'Home'),
                  NavigationDestination(
                      icon: Icon(Icons.groups_outlined), label: 'Clubs'),
                  NavigationDestination(
                      icon: Icon(Icons.forum_outlined), label: 'Work'),
                  NavigationDestination(
                      icon: Icon(Icons.event_outlined), label: 'Events'),
                  NavigationDestination(
                      icon: Icon(Icons.person_outline), label: 'Profile'),
                ],
              ),
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  }
}
