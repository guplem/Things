import 'package:auto_route/auto_route.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:things/feature/user/logged_user_provider.dart';
import 'package:things/router/app_router.gr.dart';
import 'package:things/widgets/center_column_dynamic_padding.dart';
import 'package:things/utils/debug.dart';
import 'package:things/theme/theme.dart';
import 'package:visibility_detector/visibility_detector.dart';

//A wrap of the AppBar widget that exposes all parameters
class ScaffoldCustom extends StatefulWidget {
  final PreferredSizeWidget? appBar;
  /// Ignored if the app is running in debug mode
  final bool showAppBarInWeb, forceLoginRedirect;
  final Widget? body, floatingActionButton;

  /// The scaffold will build a scrollable body if true.
  /// If not true it is advised to add additional padding/sized box at the bottom of the body in order to avoid the bottom (native) navigation bar.
  /// The amount of space will Deprecated, probably be: this: MediaQuery.of(context).viewPadding.bottom
  final bool scrollable, contentFillFullWidth, surroundingPadding, isInBottomSheet, exitWithoutSavingWarningPopup, showFloatingActionButtonIfNoScrollableContent;
  final String pageTitle;

  const ScaffoldCustom({
    required this.pageTitle,
    this.body,
    this.appBar,
    this.showAppBarInWeb = true,
    this.scrollable = true,
    this.contentFillFullWidth = false,
    Key? key,
    this.surroundingPadding = true,
    this.isInBottomSheet = false,
    this.floatingActionButton,
    this.exitWithoutSavingWarningPopup = false,
    this.showFloatingActionButtonIfNoScrollableContent = true,
    this.forceLoginRedirect = true,
  }) : super(key: key);

  @override
  State<ScaffoldCustom> createState() => _ScaffoldCustomState();
}

class _ScaffoldCustomState extends State<ScaffoldCustom> {
  final _key = UniqueKey();
  late bool _showFloatingActionButton;
  Duration floatingActionButtonAnimationDuration = kThemeAnimationDuration;
  late ScrollController _scrollController;
  bool isScrollable = false;

  @override
  void initState() {
    if (widget.forceLoginRedirect) {
      if (!Provider.of<LoggedUserProvider>(context, listen: false).userIsLogged) {
        Debug.log('User is not logged in. Redirecting to login screen.', maxStackTraceRows: 4);
        context.replaceRoute(AuthRoute(nextScreenRouteData: context.router.topRoute));
      }
    }

    _showFloatingActionButton = widget.showFloatingActionButtonIfNoScrollableContent && widget.floatingActionButton != null;
    _scrollController = ScrollController();
    SchedulerBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        setState(() {
          _showFloatingActionButton = widget.floatingActionButton != null &&
              ((_scrollController.position.maxScrollExtent > 0) || (_scrollController.position.maxScrollExtent <= 0 && widget.showFloatingActionButtonIfNoScrollableContent));
        });
      }
    });
    super.initState();
  }

  @override
  void dispose() {
    super.dispose();
    _scrollController.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return VisibilityDetector(
      key: _key,
      onVisibilityChanged: (info) {
        if (info.visibleFraction > 0.0) {
          Debug.logUpdate('New visible screen: "${widget.pageTitle}". Setting application switcher description.', maxStackTraceRows: 0);
          SystemChrome.setApplicationSwitcherDescription(
            ApplicationSwitcherDescription(
              label: widget.pageTitle,
              primaryColor: ThemeCustom.colorScheme(context).primary.value,
            ),
          );
        }
      },
      child: WillPopScope(
        onWillPop: () async {
          if (widget.exitWithoutSavingWarningPopup) {
            return await showDialog(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: const Text("Are you sure you want to exit?"/*localizedText(context).exitWithoutSavingWarningTitle*/),
                    content: const Text("All unsaved changes will be lost."/*localizedText(context).exitWithoutSavingWarningMessage*/),
                    actions: [
                      FilledButton(
                        onPressed: () => Navigator.of(context).pop(false),
                        child: const Text("No"/*localizedText(context).no*/),
                      ),
                      TextButton(
                        onPressed: () => Navigator.of(context).pop(true),
                        child: const Text("Yes"/*localizedText(context).yes*/),
                      ),
                    ],
                  ),
                ) ??
                false;
          } else {
            return true;
          }
        },
        child: Builder(builder: (context) {
          if (!widget.isInBottomSheet) {
            return Scaffold(
              // If issues with the "back button" are detected, maybe this is necessary:
              // https://github.com/Milad-Akarie/auto_route_library#autoleadingbutton-backbutton
              // https://stackoverflow.com/a/72134444/7927429
              appBar: (kIsWeb && !kDebugMode && !widget.showAppBarInWeb) ? null : widget.appBar,
              floatingActionButton: AnimatedSlide(
                duration: floatingActionButtonAnimationDuration,
                offset: _showFloatingActionButton ? Offset.zero : const Offset(0, 2),
                child: AnimatedOpacity(
                  duration: floatingActionButtonAnimationDuration,
                  opacity: _showFloatingActionButton ? 1 : 0,
                  child: widget.floatingActionButton,
                ),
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
                  child: getBody(context)),
            );
          } else {
            return getBody(context);
          }
        }),
      ),
    );
  }

  Widget getBody(BuildContext context) {
    return SafeArea(
      maintainBottomViewPadding: true,
      bottom: false,
      child: (widget.scrollable && !widget.isInBottomSheet) // BottomSheet handles scroll on its own
          ? CustomScrollView(
        controller: _scrollController,
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverFillRemaining(
            hasScrollBody: false,
            child: Padding(
              padding:
              getVerticalPadding().copyWith(bottom: MediaQuery.of(context).viewPadding.bottom), // Added so the contents of the page are not hidden behind bottom (native) navigation bar
              child: widget.contentFillFullWidth
                  ? Padding(
                padding: getHorizontalPadding(),
                child: widget.body,
              )
                  : CenterColumnDynamicPadding(padding: widget.surroundingPadding, child: widget.body),
            ),
          ),
        ],
      )
          : Padding(
        padding: getVerticalPadding().copyWith(bottom: 0), // Removed to avoid a "white area/bar" appearing at the bottom
        child: widget.contentFillFullWidth
            ? Padding(
          padding: getHorizontalPadding(),
          child: widget.body,
        )
            : CenterColumnDynamicPadding(padding: widget.surroundingPadding, child: widget.body),
      ),
    );
  }

  EdgeInsets getVerticalPadding() {
    // return EdgeInsets.symmetric(vertical: 0);
    return EdgeInsets.symmetric(vertical: getVerticalPaddingValue());
    // return EdgeInsets.only(top: getVerticalPaddingValue());
  }

  EdgeInsets getHorizontalPadding() {
    // return EdgeInsets.symmetric(horizontal: 0);
    return EdgeInsets.symmetric(horizontal: getHorizontalPaddingValue());
  }

  double getVerticalPaddingValue() {
    return widget.surroundingPadding ? ThemeCustom.paddingFullPage.vertical / 2 : 0; //  divided by 2 because .vertical is the TOTAL displacement (top+bottom)
  }

  double getHorizontalPaddingValue() {
    return widget.surroundingPadding ? ThemeCustom.paddingFullPage.horizontal / 2 : 0; //  divided by 2 because .horizontal is the TOTAL displacement (left+right)
  }
}
