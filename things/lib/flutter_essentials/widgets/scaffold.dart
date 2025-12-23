import "package:flutter/foundation.dart";
import "package:flutter/material.dart";
import "package:flutter/rendering.dart";
import "package:flutter/scheduler.dart";
import "package:flutter/services.dart";
import "package:things/flutter_essentials/library.dart";
import "package:things/theme/theme_custom.dart";
import "package:visibility_detector/visibility_detector.dart";

//A wrap of the AppBar widget that exposes all parameters
class ScaffoldCustom extends StatefulWidget {
  final PreferredSizeWidget? appBar;

  /// Ignored if the app is running in debug mode
  final bool showAppBarInWeb;
  final Widget? body, floatingActionButton;

  /// The scaffold will build a scrollable body if true.
  /// If not true it is advised to add additional padding/sized box at the bottom of the body in order to avoid the bottom (native) navigation bar.
  /// The amount of space will Deprecated, probably be: this: MediaQuery.of(context).viewPadding.bottom
  final bool showFloatingActionButtonIfNoScrollableContent, isInBottomSheet;
  final String pageTitle;
  final Widget Function(BuildContext context, ScrollController scrollController)? bodyBuilder;

  /// Whether the body should be resized when the keyboard is shown.
  /// Defaults to false to prevent the "squish" effect when the keyboard opens.
  final bool resizeToAvoidBottomInset;

  const ScaffoldCustom({
    required this.pageTitle,
    this.body,
    this.appBar,
    this.showAppBarInWeb = true,
    super.key,
    this.isInBottomSheet = false,
    this.floatingActionButton,
    this.showFloatingActionButtonIfNoScrollableContent = true,
    this.resizeToAvoidBottomInset = true,
  }) : bodyBuilder = null,
       assert(body != null);

  const ScaffoldCustom.scrollable({
    required this.pageTitle,
    this.appBar,
    this.showAppBarInWeb = true,
    super.key,
    this.isInBottomSheet = false,
    this.floatingActionButton,
    this.showFloatingActionButtonIfNoScrollableContent = true,
    required this.bodyBuilder,
    this.resizeToAvoidBottomInset = false,
  }) : body = null,
       assert(bodyBuilder != null);

  @override
  State<ScaffoldCustom> createState() => _ScaffoldCustomState();
}

class _ScaffoldCustomState extends State<ScaffoldCustom> with WidgetsBindingObserver {
  final _key = UniqueKey();
  late bool _showFloatingActionButton;
  Duration floatingActionButtonAnimationDuration = kThemeAnimationDuration;
  late ScrollController _scrollController;
  bool isScrollable = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _showFloatingActionButton = widget.showFloatingActionButtonIfNoScrollableContent && widget.floatingActionButton != null;
    _scrollController = ScrollController();
    SchedulerBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        setState(() {
          _showFloatingActionButton =
              widget.floatingActionButton != null &&
              ((_scrollController.position.maxScrollExtent > 0) ||
                  (_scrollController.position.maxScrollExtent <= 0 && widget.showFloatingActionButtonIfNoScrollableContent));
        });
      }
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
    _scrollController.dispose();
  }

  @override
  void didChangeMetrics() {
    super.didChangeMetrics();
    // Force widget rebuild when metrics change (e.g., keyboard open/close)
    if (mounted) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        setState(() {});
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return VisibilityDetector(
      key: _key,
      onVisibilityChanged: (info) {
        if (info.visibleFraction > 0.0) {
          Debug.logUpdate(
            'New visible screen: "${widget.pageTitle}". Setting application switcher description.',
            maxStackTraceRows: 0,
            signature: "👀 ",
          );
          SystemChrome.setApplicationSwitcherDescription(
            ApplicationSwitcherDescription(label: widget.pageTitle, primaryColor: ThemeCustom.colorScheme(context).primary.toARGB32()),
          );
        }
      },
      child: Builder(
        builder: (context) {
          if (!widget.isInBottomSheet) {
            return Scaffold(
              // If issues with the "back button" are detected, maybe this is necessary:
              // https://github.com/Milad-Akarie/auto_route_library#autoleadingbutton-backbutton
              // https://stackoverflow.com/a/72134444/7927429
              resizeToAvoidBottomInset: widget.resizeToAvoidBottomInset,
              appBar: (kIsWeb && !kDebugMode && !widget.showAppBarInWeb) ? null : widget.appBar,
              floatingActionButton: FloatingButtonVisibility(
                duration: floatingActionButtonAnimationDuration,
                visible: _showFloatingActionButton,
                child: widget.floatingActionButton,
              ),
              body: NotificationListener<UserScrollNotification>(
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
                    } else if (!_showFloatingActionButton || (_showFloatingActionButton && !widget.showFloatingActionButtonIfNoScrollableContent)) {
                      // The floating button is not visible but there is no need for hiding it, so show it
                      setState(() => _showFloatingActionButton = widget.showFloatingActionButtonIfNoScrollableContent);
                    }
                  }

                  return true;
                },
                child: getBody(context),
              ),
            );
          } else {
            return getBody(context);
          }
        },
      ),
    );
  }

  Widget getBody(BuildContext context) {
    return SafeArea(maintainBottomViewPadding: true, bottom: false, child: widget.body ?? widget.bodyBuilder!(context, _scrollController));
  }
}
