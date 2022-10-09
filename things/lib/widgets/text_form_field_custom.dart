import 'package:flutter/material.dart';
import 'package:things/theme/custom_theme.dart';

class TextFormFieldCustom extends StatefulWidget {
  TextFormFieldCustom({Key? key, required this.controller, required this.label, this.note}) : super(key: key);

  final TextEditingController controller;
  final String label;
  final String? note;

  @override
  State<TextFormFieldCustom> createState() => _TextFormFieldCustomState();
}

class _TextFormFieldCustomState extends State<TextFormFieldCustom> {
  double topPadding = 0;
  double maxTopPadding = 18;

  @override
  void initState() {
    topPadding = widget.controller.text.isNotEmpty ? maxTopPadding : 0;
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return FocusScope(
      child: Column(
        children: [
          Card(
            elevation: 0, // https://api.flutter.dev/flutter/material/Card-class.html#:~:text=elevated%2C%20filled%20and%20outlined%20types%2C%20as%20described%20in%3A%20https%3A//m3.material.io/components/cards/overview
            clipBehavior: Clip.antiAlias,
            color: Theme.of(context).colorScheme.surfaceVariant,
            child: Padding(
              padding: CustomTheme.cardInnerPadding.copyWith(left: 0, right: 0),
              child: AnimatedPadding(
                curve: Curves.easeInOut,
                duration: kThemeAnimationDuration,
                padding: EdgeInsets.only(top: topPadding),
                child: Focus(
                  onFocusChange: (newFocus) => setState(() {
                    topPadding = newFocus || widget.controller.text.isNotEmpty ? maxTopPadding : 0;
                  }),
                  child: TextFormField(
                    // focusNode: _focus,
                    controller: widget.controller,
                    style: Theme.of(context).textTheme.bodyText1,
                    decoration: InputDecoration(
                      filled: true,
                      labelText: widget.label,
                      fillColor: Colors.transparent,
                      floatingLabelStyle:
                          Theme.of(context).textTheme.headline5!.copyWith(fontSize: Theme.of(context).textTheme.headline5!.fontSize! * 1.35),
                      labelStyle: Theme.of(context).textTheme.headline5,
                      contentPadding: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
                      border: const OutlineInputBorder(borderSide: BorderSide.none /*transparent border*/, borderRadius: BorderRadius.all(Radius.circular(999999))),
                    ),
                    maxLines: null,
                  ),
                ),
              ),
            ),
            //padding: const EdgeInsets.only(left: 13, right: 13, top: 20),
          ),
          // widget.note != null
          //     ? Padding(
          //         padding: CustomTheme.standardHorizontalPadding,
          //         child: Padding(
          //             padding: CustomTheme.standardHorizontalPadding.copyWith(top: CustomTheme.standardSeparation * 0.25), // CustomTheme.standardSeparation = 15
          //             child: Text(widget.note!, style: Theme.of(context).textTheme.subtitle1)),
          //       )
          //     : const SizedBox.shrink(),
        ],
      ),
    );
  }
}
