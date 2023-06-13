import "package:flutter/material.dart";
import "package:things/feature/auth/logged_user_provider.dart";
import "package:things/feature/hub/active_thing.dart";
import "package:things/feature/hub/global_stats.dart";
import "package:things/flutter_essentials/library.dart";
import "package:things/l10n/wrapper.dart";
import "package:things/theme/theme_custom.dart";

class SmartPanel extends StatefulWidget {
  final void Function(int value) onTabUpdate;
  final Function() onActiveThingUpdate;

  const SmartPanel({Key? key, required this.onTabUpdate, required this.onActiveThingUpdate}) : super(key: key);

  @override
  State<SmartPanel> createState() => _SmartPanelState();
}

class _SmartPanelState extends State<SmartPanel> with TickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return CustomCard(
      elevation: 0,
      color: ThemeCustom.colorScheme(context).primaryContainer,
      textColor: ThemeCustom.colorScheme(context).onPrimaryContainer,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TabBar(
            controller: _tabController,
            onTap: (value) => setState(() {
              _tabController.index = value;
              widget.onTabUpdate(value);
            }),
            tabs: <Widget>[
              Tab(
                // icon: Badge(isLabelVisible: getProvider<LoggedUserProvider>(context, listen: true).user.activeThing == null, child: const Icon(Icons.task_alt_rounded)), // Icons.auto_awesome_rounded
                icon: Badge(isLabelVisible: getProvider<LoggedUserProvider>(context, listen: true).user.activeThing == null, child: const Icon(Icons.schedule_rounded)), // Icons.auto_awesome_rounded
                text: localizedText(context).session,
                iconMargin: const EdgeInsets.only(bottom: 0.0),
              ),
              Tab(
                //icon: const Icon(Icons.bar_chart_rounded),
                icon: const Icon(Icons.sticky_note_2_rounded),
                text: localizedText(context).thing(2),
                iconMargin: const EdgeInsets.only(bottom: 0.0),
              ),
            ],
          ),
          const Gap.vertical(),
          AnimatedSwitcher(
              duration: kThemeAnimationDuration,
              child: _tabController.index == 0
                  ? ActiveThing(onActiveThingUpdate: widget.onActiveThingUpdate)
                  : const GlobalStats()),
        ],
      ),
    );
  }
}
