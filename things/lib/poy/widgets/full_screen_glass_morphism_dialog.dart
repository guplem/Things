import 'package:flutter/material.dart';

import 'blur_effect.dart';

class FullScreenGlassMorphismDialog extends ModalRoute<void> {

  FullScreenGlassMorphismDialog({required this.child});
  var child;

  @override
  Duration get transitionDuration => kThemeAnimationDuration * 0.5;

  @override
  bool get opaque => false;

  @override
  bool get barrierDismissible => false;

  @override
  Color get barrierColor => Colors.black.withOpacity(0);

  @override
  String? get barrierLabel => null;

  @override
  bool get maintainState => true;

  @override
  Widget buildPage(
      BuildContext context,
      Animation<double> animation,
      Animation<double> secondaryAnimation,
      ) {
    // This makes sure that text and other content follows the material style
    return Material(
      type: MaterialType.transparency,
      // make sure that the overlay content is not cut off
      child: Column(
        children: [
          Expanded(
            child: BlurEffectWithDecorations(
              opacity: 0.3,
              color: Theme.of(context).colorScheme.surfaceVariant,
              borderOpacity: 0,
              borderRadius: 0,
              child: SafeArea(
                child: _buildOverlayContent(context),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOverlayContent(BuildContext context) {
    return Center(
      child: child,
    );
  }

  @override
  Widget buildTransitions(
      BuildContext context, Animation<double> animation, Animation<double> secondaryAnimation, Widget child) {
    // You can add your own animations for the overlay content
    return FadeTransition(
      opacity: animation,
      child: ScaleTransition(
        scale: animation,
        child: child,
      ),
    );
  }

}

/*
// Example application:
void main() => runApp(MyApp());

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Playground',
      home: TestPage(),
    );
  }
}

class TestPage extends StatelessWidget {
  void _showOverlay(BuildContext context) {
    Navigator.of(context).push(FullScreenGlassMorphismDialog());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Test')),
      body: Padding(
        padding: EdgeInsets.all(CustomTheme.spaceSquared*1.35),
        child: Center(
          child: RaisedButton(
            onPressed: () => _showOverlay(context),
            child: Text('Show Overlay'),
          ),
        ),
      ),
    );
  }
}*/