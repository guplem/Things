import "package:flutter/material.dart";
import "package:things/flutter_essentials/library.dart";

class PageLayoutItem {
  final String title;
  final IconData icon;
  final Widget? body;
  final Widget Function(BuildContext context, ScrollController scrollController)? bodyBuilder;
  final Widget? floatingActionButton;
  final bool showFloatingActionButtonIfNoScrollableContent;
  final bool showTitleInAppBar;

  PageLayoutItem({
    required this.title,
    required this.icon,
    this.body,
    this.bodyBuilder,
    this.floatingActionButton,
    this.showFloatingActionButtonIfNoScrollableContent = true,
    this.showTitleInAppBar = true,
  }) : assert(body != null || bodyBuilder != null, "Either widget or bodyBuilder must be provided");
}

// Constants for responsive breakpoints
const double _mediumWidthBreakpoint = 600;
const double _largeWidthBreakpoint = 1200;
const int _transitionLength = 500;

//A multi-tab layout that adapts to different screen sizes
class PageLayout extends StatefulWidget {
  final List<PageLayoutItem> tabs;
  final String pageTitle;
  final List<Widget>? appBarActions;
  final ValueChanged<int>? onTabChanged;
  final int initialTabIndex;

  const PageLayout({
    super.key,
    required this.tabs,
    required this.pageTitle,
    this.appBarActions,
    this.onTabChanged,
    this.initialTabIndex = 0,
  }) : assert(tabs.length > 0, 'At least one tab must be provided');

  @override
  State<PageLayout> createState() => _PageLayoutState();
}

class _PageLayoutState extends State<PageLayout> with SingleTickerProviderStateMixin {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  late final AnimationController _controller;
  late final CurvedAnimation _railAnimation;
  bool _controllerInitialized = false;
  bool _showMediumSizeLayout = false;
  bool _showLargeSizeLayout = false;

  late int _selectedIndex;

  @override
  void initState() {
    super.initState();
    _selectedIndex = widget.initialTabIndex.clamp(0, widget.tabs.length - 1);

    _controller = AnimationController(
      duration: Duration(milliseconds: _transitionLength * 2),
      value: 0,
      vsync: this,
    );

    _railAnimation = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.5, 1.0),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    final double width = MediaQuery.of(context).size.width;
    final AnimationStatus status = _controller.status;

    if (width > _mediumWidthBreakpoint) {
      if (width > _largeWidthBreakpoint) {
        _showMediumSizeLayout = false;
        _showLargeSizeLayout = true;
      } else {
        _showMediumSizeLayout = true;
        _showLargeSizeLayout = false;
      }

      if (status != AnimationStatus.forward && status != AnimationStatus.completed) {
        _controller.forward();
      }
    } else {
      _showMediumSizeLayout = false;
      _showLargeSizeLayout = false;

      if (status != AnimationStatus.reverse && status != AnimationStatus.dismissed) {
        _controller.reverse();
      }
    }

    if (!_controllerInitialized) {
      _controllerInitialized = true;
      _controller.value = width > _mediumWidthBreakpoint ? 1 : 0;
    }
  }

  void _handleTabChanged(int index) {
    if (_selectedIndex != index) {
      setState(() {
        _selectedIndex = index;
      });

      if (widget.onTabChanged != null) {
        widget.onTabChanged!(index);
      }
    }
  }

  Widget _buildCurrentTabContent() {
    final tab = widget.tabs[_selectedIndex];

    if (tab.body != null) {
      return ScaffoldCustom(
        pageTitle: "${widget.pageTitle} - ${tab.title}",
        floatingActionButton: tab.floatingActionButton,
        showFloatingActionButtonIfNoScrollableContent: tab.showFloatingActionButtonIfNoScrollableContent,
        body: tab.body!,
      );
    } else {
      return ScaffoldCustom.scrollable(
        pageTitle: "${widget.pageTitle} - ${tab.title}",
        floatingActionButton: tab.floatingActionButton,
        showFloatingActionButtonIfNoScrollableContent: tab.showFloatingActionButtonIfNoScrollableContent,
        bodyBuilder: tab.bodyBuilder!,
      );
    }
  }

  PreferredSizeWidget _buildMainAppBar() {
    final tab = widget.tabs[_selectedIndex];
    return AppBar(
      title: Text(tab.showTitleInAppBar ? tab.title : widget.pageTitle),
      actions: widget.appBarActions,
    );
  }

  List<NavigationRailDestination> _buildRailDestinations() {
    return widget.tabs
        .map((tab) => NavigationRailDestination(
              icon: Icon(tab.icon),
              selectedIcon: Icon(tab.icon),
              label: Text(tab.title),
            ))
        .toList();
  }

  Widget _buildNavigationRail() {
    return NavigationRail(
      extended: _showLargeSizeLayout,
      destinations: _buildRailDestinations(),
      selectedIndex: _selectedIndex,
      onDestinationSelected: _handleTabChanged,
    );
  }

  List<NavigationDestination> _buildNavigationDestinations() {
    return widget.tabs
        .map((tab) => NavigationDestination(
              icon: Icon(tab.icon),
              selectedIcon: Icon(tab.icon),
              label: tab.title,
            ))
        .toList();
  }

  Widget _buildNavigationBar() {
    return NavigationBar(
      destinations: _buildNavigationDestinations(),
      selectedIndex: _selectedIndex,
      onDestinationSelected: _handleTabChanged,
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Scaffold(
          key: _scaffoldKey,
          appBar: _buildMainAppBar(),
          body: Row(
            children: [
              // Navigation rail for medium/large layouts
              if (_controller.value > 0) _buildNavigationRail(),

              // Main content
              Expanded(child: _buildCurrentTabContent()),
            ],
          ),
          // Bottom navigation for small layout
          bottomNavigationBar: _controller.value == 0 ? _buildNavigationBar() : null,
        );
      },
    );
  }
}
