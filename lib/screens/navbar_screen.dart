import 'dart:ui';

import 'package:flutter/material.dart';
import 'job_search_screen.dart';
import 'home_screen.dart';
import 'journal_goals_screen.dart';

enum NavTab {
  home('Home'),
  search('Search / Risk'),
  info('Information'),
  journal('Journal'),
  arcade('Arcade'),
  profile('Profile');

  const NavTab(this.label);

  final String label;
}

class NavbarScreen extends StatefulWidget {
  const NavbarScreen({
    super.key,
    required this.displayName,
    required this.profile,
  });

  final String displayName;
  final Widget profile;

  @override
  State<NavbarScreen> createState() => _NavbarScreenState();
}

class _NavbarScreenState extends State<NavbarScreen> {
  final _scaffoldKey = GlobalKey<ScaffoldState>();

  late final FixedExtentScrollController _wheelController;

  NavTab _selectedTab = NavTab.home;
  bool _drawerOpen = false;

  @override
  void initState() {
    super.initState();
    _wheelController = FixedExtentScrollController(
      initialItem: _selectedTab.index,
    );
  }

  @override
  void dispose() {
    _wheelController.dispose();
    super.dispose();
  }

  void _openMenu() {
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() => _drawerOpen = true);
    _scaffoldKey.currentState?.openEndDrawer();
  }

  void _closeMenu() {
    _scaffoldKey.currentState?.closeEndDrawer();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      appBar: AppBar(
        title: Text(_selectedTab.label),
        actions: [
          IconButton(
            tooltip: 'Open navigation',
            icon: const Icon(Icons.menu),
            onPressed: _openMenu,
          ),
        ],
      ),
      drawerScrimColor: const Color(0x22000000),
      onEndDrawerChanged: (isOpen) {
        setState(() => _drawerOpen = isOpen);
      },
      body: ClipRect(
        child: ImageFiltered(
          enabled: _drawerOpen,
          imageFilter: ImageFilter.blur(sigmaX: 3, sigmaY: 3),
          child: IndexedStack(
            index: _selectedTab.index,
            sizing: StackFit.expand,
            children: [
              for (final tab in NavTab.values)
                if (tab == NavTab.home)
                  HomeScreen(displayName: widget.displayName)
                else if (tab == NavTab.profile)
                  widget.profile
                else if (tab == NavTab.journal)
                  const JournalGoalsScreen()
                else if (tab == NavTab.search)
                  const JobSearchScreen()
                else
                  Center(child: Text('${tab.label} page')),
            ],
          ),
        ),
      ),
      endDrawer: Drawer(
        child: DecoratedBox(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFFEDE9FE), Color(0xFFF8FAFC)],
            ),
          ),
          child: SafeArea(
            child: Column(
              children: [
                Align(
                  alignment: Alignment.topRight,
                  child: Padding(
                    padding: const EdgeInsets.all(8),
                    child: IconButton(
                      tooltip: 'Close navigation',
                      icon: const Icon(Icons.close),
                      onPressed: _closeMenu,
                    ),
                  ),
                ),
                Expanded(
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      const IgnorePointer(
                        child: Padding(
                          padding: EdgeInsets.symmetric(horizontal: 24),
                          child: SizedBox(
                            height: 64,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  '—',
                                  style: TextStyle(
                                    fontSize: 24,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF312E81),
                                  ),
                                ),
                                Text(
                                  '—',
                                  style: TextStyle(
                                    fontSize: 24,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF312E81),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      ListWheelScrollView(
                        controller: _wheelController,
                        itemExtent: 64,
                        physics: const FixedExtentScrollPhysics(),
                        diameterRatio: 1.8,
                        perspective: 0.003,
                        useMagnifier: true,
                        magnification: 1.12,
                        overAndUnderCenterOpacity: 0.35,
                        changeReportingBehavior:
                            ChangeReportingBehavior.onScrollEnd,
                        onSelectedItemChanged: (index) {
                          setState(() {
                            _selectedTab = NavTab.values[index];
                          });
                        },
                        children: [
                          for (final tab in NavTab.values)
                            Center(
                              child: Text(
                                tab.label,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF312E81),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.all(24),
                  child: Text(
                    'Scroll to choose a page',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Color(0xFF6B7280)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
