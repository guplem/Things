import "package:flutter/material.dart";
import "package:flutter/rendering.dart";
import "package:flutter/scheduler.dart";
import "package:flutter/services.dart";
import "package:things/flutter_essentials/library.dart";
import "package:things/theme/theme_custom.dart";
import "package:visibility_detector/visibility_detector.dart";

class PageLayoutItem {
  final String title;
  final IconData icon;
  final Widget Function(BuildContext context, ScrollController scrollController)? bodyBuilder;
  final Widget? floatingActionButton;
  final bool showFloatingActionButtonIfNoScrollableContent;
  final bool showTitleInAppBar;

  PageLayoutItem({
    required this.title,
    required this.icon,
    required this.bodyBuilder,
    this.floatingActionButton,
    this.showFloatingActionButtonIfNoScrollableContent = true,
    this.showTitleInAppBar = true,
  });
}

class NavigationItem {
  final IconData icon;
  final String label;
  final VoidCallback? onPressed;

  NavigationItem({
    required this.icon,
    required this.label,
    this.onPressed,
  });
}

// Constants for responsive breakpoints
const double _mediumWidthBreakpoint = 600;
const double _largeWidthBreakpoint = 1200;

//A multi-tab layout that adapts to different screen sizes
class PageLayout extends StatefulWidget {
  final List<PageLayoutItem> tabs;
  final String pageTitle;
  final List<Widget>? appBarActions;
  final ValueChanged<int>? onTabChanged;
  final int initialTabIndex;
  final Widget? appBarContents;
  final List<NavigationItem>? navigationButtons;

  const PageLayout({
    super.key,
    required this.tabs,
    required this.pageTitle,
    this.appBarActions,
    this.onTabChanged,
    this.initialTabIndex = 0,
    this.appBarContents,
    this.navigationButtons,
  }) : assert(tabs.length > 0, "At least one tab must be provided");

  @override
  State<PageLayout> createState() => _PageLayoutState();
}

class _PageLayoutState extends State<PageLayout> with SingleTickerProviderStateMixin {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final _visibilityKey = UniqueKey();
  late final AnimationController _aimationController;
  bool _controllerInitialized = false;
  bool _showLargeSizeLayout = false;

  // For FAB visibility handling
  late bool _showFloatingActionButton;
  Duration floatingActionButtonAnimationDuration = kThemeAnimationDuration;
  late ScrollController _scrollController;

  late int _selectedIndex;

  @override
  void initState() {
    super.initState();
    _selectedIndex = widget.initialTabIndex.clamp(0, widget.tabs.length - 1);

    // Initialize scroll controller
    _scrollController = ScrollController();

    // Initialize FAB visibility
    _showFloatingActionButton = widget.tabs[_selectedIndex].showFloatingActionButtonIfNoScrollableContent && widget.tabs[_selectedIndex].floatingActionButton != null;

    _aimationController = AnimationController(
      duration: kThemeAnimationDuration * 4,
      value: 0,
      vsync: this,
    );

    // Check scroll extent after the first build
    SchedulerBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        setState(() {
          PageLayoutItem tab = widget.tabs[_selectedIndex];
          _showFloatingActionButton = tab.floatingActionButton != null && ((_scrollController.position.maxScrollExtent > 0) || (_scrollController.position.maxScrollExtent <= 0 && tab.showFloatingActionButtonIfNoScrollableContent));
        });
      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _aimationController.dispose();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    final double width = MediaQuery.of(context).size.width;
    final AnimationStatus status = _aimationController.status;

    if (width > _mediumWidthBreakpoint) {
      if (width > _largeWidthBreakpoint) {
        _showLargeSizeLayout = true;
      } else {
        _showLargeSizeLayout = false;
      }

      if (status != AnimationStatus.forward && status != AnimationStatus.completed) {
        _aimationController.forward();
      }
    } else {
      _showLargeSizeLayout = false;

      if (status != AnimationStatus.reverse && status != AnimationStatus.dismissed) {
        _aimationController.reverse();
      }
    }

    if (!_controllerInitialized) {
      _controllerInitialized = true;
      _aimationController.value = width > _mediumWidthBreakpoint ? 1 : 0;
    }
  }

  void _handleTabChanged(int index) {
    if (_selectedIndex != index) {
      setState(() {
        _selectedIndex = index;

        // Reset FAB visibility when tab changes
        _showFloatingActionButton = widget.tabs[index].showFloatingActionButtonIfNoScrollableContent && widget.tabs[index].floatingActionButton != null;
      });

      if (widget.onTabChanged != null) {
        widget.onTabChanged!(index);
      }
    }
  }

  Widget _currentTab() {
    final tab = widget.tabs[_selectedIndex];

    return NotificationListener<UserScrollNotification>(
      onNotification: (UserScrollNotification notification) {
        if (notification.metrics.axis == Axis.vertical) {
          if (notification.metrics.extentAfter > 0 || notification.metrics.extentBefore > 0) {
            // There is content hidden that requires (vertical) scroll to be visible
            final ScrollDirection direction = notification.direction;
            setState(() {
              if (direction == ScrollDirection.reverse) {
                _showFloatingActionButton = false;
              } else if (direction == ScrollDirection.forward) {
                _showFloatingActionButton = true;
              }
            });
          } else if (!_showFloatingActionButton || (_showFloatingActionButton && !tab.showFloatingActionButtonIfNoScrollableContent)) {
            // The floating button is not visible but there is no need for hiding it, so show it
            setState(() => _showFloatingActionButton = tab.showFloatingActionButtonIfNoScrollableContent);
          }
        }
        return true;
      },
      child: SafeArea(
        maintainBottomViewPadding: true,
        bottom: false,
        child: tab.bodyBuilder!(context, _scrollController),
      ),
    );
  }

  PreferredSizeWidget _appBar() {
    final tab = widget.tabs[_selectedIndex];

    final List<Widget> actions = [];
    // Add navigation buttons if the screen is small
    if (_aimationController.value <= 0 && widget.navigationButtons != null) {
      for (var button in widget.navigationButtons!) {
        actions.add(IconButton(
          icon: Icon(button.icon),
          onPressed: button.onPressed,
          tooltip: button.label,
        ));
      }
    }
    // Add custom actions
    if (widget.appBarActions != null) actions.addAll(widget.appBarActions!);

    // Add gaps between actions
    for (int i = 0; i < actions.length - 1; i++) {
      if (2 * i + 1 < actions.length) {
        actions.insert(2 * i + 1, const Gap.horizontal());
      }
    }
    // Add a gap at the end
    if (actions.isNotEmpty) {
      actions.add(const Gap.horizontal());
    }

    return AppBar(
      title: widget.appBarContents ?? Text(tab.showTitleInAppBar ? tab.title : widget.pageTitle),
      actions: actions,
    );
  }

  Widget _navigationRail() {
    if (widget.tabs.length == 1) {
      return SizedBox.shrink();
    }
    return NavigationRail(
      extended: _showLargeSizeLayout,
      destinations: widget.tabs.map((tab) {
        return NavigationRailDestination(
          // WaitingForUpdate: Remove the tooltips once this is implemented: https://github.com/flutter/flutter/issues/113103
          icon: Tooltip(message: _showLargeSizeLayout ? "" : tab.title, child: Icon(tab.icon)),
          selectedIcon: Tooltip(message: _showLargeSizeLayout ? "" : tab.title, child: Icon(tab.icon)),
          label: Text(tab.title),
        );
      }).toList(),
      selectedIndex: _selectedIndex,
      onDestinationSelected: _handleTabChanged,
      trailing: widget.navigationButtons == null
          ? null
          : Expanded(
              child: Container(
                constraints: _showLargeSizeLayout ? BoxConstraints.tightFor(width: 250) : null,
                child: Padding(
                  padding: ThemeCustom.paddingStandard,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    crossAxisAlignment: _showLargeSizeLayout ? CrossAxisAlignment.stretch : CrossAxisAlignment.start,
                    children: widget.navigationButtons!.map((button) {
                      return _showLargeSizeLayout
                          ? TextButton.icon(
                              icon: Icon(button.icon),
                              label: Text(button.label),
                              onPressed: button.onPressed,
                            )
                          : IconButton(
                              onPressed: button.onPressed,
                              tooltip: button.label,
                              icon: Icon(
                                button.icon,
                              ));
                    }).toList(),
                  ),
                ),
              ),
            ),
    );
  }

  Widget _navigationBar() {
    if (widget.tabs.length == 1) {
      return SizedBox.shrink();
    }
    return NavigationBar(
      destinations: widget.tabs
          .map((tab) => NavigationDestination(
                icon: Icon(tab.icon),
                selectedIcon: Icon(tab.icon),
                label: tab.title,
              ))
          .toList(),
      selectedIndex: _selectedIndex,
      onDestinationSelected: _handleTabChanged,
    );
  }

  @override
  Widget build(BuildContext context) {
    final currentTab = widget.tabs[_selectedIndex];
    final combinedTitle = "${widget.pageTitle} - ${currentTab.title}";

    return VisibilityDetector(
      key: _visibilityKey,
      onVisibilityChanged: (info) {
        if (info.visibleFraction > 0.0) {
          Debug.logUpdate('New visible screen: "$combinedTitle". Setting application switcher description.', maxStackTraceRows: 0, signature: "👀 ");
          SystemChrome.setApplicationSwitcherDescription(
            ApplicationSwitcherDescription(
              label: combinedTitle,
              primaryColor: ThemeCustom.colorScheme(context).primary.toARGB32(),
            ),
          );
        }
      },
      child: AnimatedBuilder(
        animation: _aimationController,
        builder: (context, child) {
          return Scaffold(
            key: _scaffoldKey,
            appBar: _appBar(),
            floatingActionButton: currentTab.floatingActionButton != null
                ? FloatingButtonVisibility(
                    duration: floatingActionButtonAnimationDuration,
                    visible: _showFloatingActionButton,
                    child: currentTab.floatingActionButton,
                  )
                : null,
            body: Row(
              children: [
                // Navigation rail for medium/large layouts
                if (_aimationController.value > 0) _navigationRail(),

                // Main content
                Expanded(
                  child: Builder(builder: (context) {
                    return Container(
                      color: _aimationController.value > 0 ? ThemeCustom.colorScheme(context).surface : null,
                      child: Material(
                        borderRadius: _aimationController.value > 0 && widget.tabs.length > 1 ? BorderRadius.only(topLeft: ThemeCustom.borderRadiusStandard.topLeft) : null,
                        clipBehavior: Clip.antiAlias,
                        child: Center(child: _currentTab()),
                      ),
                    );
                  }),
                ),
              ],
            ),
            // Bottom navigation for small layout
            bottomNavigationBar: _aimationController.value == 0 ? _navigationBar() : null,
          );
        },
      ),
    );
  }
}
