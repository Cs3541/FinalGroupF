import 'dart:ui';

import 'package:finalgroupf/widgets/journal/journal_section.dart';
import 'package:flutter/material.dart';
import 'city_comparison_screen.dart';
import 'job_search_screen.dart';
import 'home_screen.dart';
import 'journal_goals_screen.dart';
import 'blackJack_screen.dart';

enum NavTab {
  home('Home'),
  search('Search / Risk'),
  info('Information'),
  journal('Journal'),
  arcade('Arcade'),
  profile('Profile'),
  cities('City Comparison');

  const NavTab(this.label);

  final String label;
}

class NavbarScreen extends StatefulWidget {
  const NavbarScreen({
    super.key,
    required this.displayName,
    required this.profile,
    required this.journal,
    required this.search,
  });

  final String displayName;
  final Widget profile;
  final Widget journal;
  final Widget search;

  @override
  State<NavbarScreen> createState() => _NavbarScreenState();
}

class _NavbarScreenState extends State<NavbarScreen> {
  final _scaffoldKey = GlobalKey<ScaffoldState>();

  NavTab _selectedTab = NavTab.home;
  bool _drawerOpen = false;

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
                  widget.journal
                else if (tab == NavTab.search)
                  widget.search
                else if (tab == NavTab.arcade)
                  const BlackjackScreen()
                else if (tab == NavTab.cities)
                  const CityComparisonScreen()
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
                      _NavigationWheel(
                        selectedTab: _selectedTab,
                        onChanged: (tab) {
                          setState(() {
                            _selectedTab = tab;
                          });
                        },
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

class _NavigationWheel extends StatefulWidget {
  const _NavigationWheel({required this.selectedTab, required this.onChanged});

  final NavTab selectedTab;
  final ValueChanged<NavTab> onChanged;

  @override
  State<_NavigationWheel> createState() => _NavigationWheelState();
}

class _NavigationWheelState extends State<_NavigationWheel> {
  late final FixedExtentScrollController _wheelController;

  @override
  void initState() {
    super.initState();
    _wheelController = FixedExtentScrollController(
      initialItem: widget.selectedTab.index,
      keepScrollOffset: false,
    );
  }

  @override
  void dispose() {
    _wheelController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListWheelScrollView(
      controller: _wheelController,
      itemExtent: 64,
      physics: const FixedExtentScrollPhysics(),
      diameterRatio: 1.8,
      perspective: 0.003,
      useMagnifier: true,
      magnification: 1.12,
      overAndUnderCenterOpacity: 0.35,
      changeReportingBehavior: ChangeReportingBehavior.onScrollEnd,
      onSelectedItemChanged: (index) {
        widget.onChanged(NavTab.values[index]);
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
    );
  }
}
