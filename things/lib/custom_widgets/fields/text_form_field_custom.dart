import "package:flutter/material.dart";
import "package:things/custom_widgets/data_widget.dart";
import "package:things/flutter_essentials/library.dart";
import "package:things/theme/theme_custom.dart";

class TextFormFieldCustom extends DataWidget {

  const TextFormFieldCustom({
    String? initialValue,
    required this.label,
    Key? key,
    this.enabled = true,
    this.autofocus = false,
    required Function(String? text) onUpdate,
  }) : super(
          key: key,
          onUpdate: onUpdate,
          initialValue: initialValue,
        );

  final String label;
  final bool enabled, autofocus;

  @override
  State<TextFormFieldCustom> createState() => _TextFormFieldCustomState();
}

class _TextFormFieldCustomState extends State<TextFormFieldCustom> {
  late final TextEditingController controller;

  double topPadding = 0;
  double maxTopPadding = 18;
  bool isFocused = false;

  @override
  void initState() {
    controller = TextEditingController(text: widget.initialValue);
    topPadding = controller.text.isNotEmpty ? maxTopPadding : 0;
    controller.addListener(_onControllerTextChangedNotifyUpdate);
    controller.addListener(updatePadding);
    super.initState();
  }

  void _onControllerTextChangedNotifyUpdate() {
    widget.onUpdate(controller.text.trimAndSetNullIfEmpty());
  }

  @override
  void didUpdateWidget(covariant TextFormFieldCustom oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.initialValue != widget.initialValue && controller.text != widget.initialValue) {
      controller.removeListener(_onControllerTextChangedNotifyUpdate);
      controller.text = widget.initialValue ?? "";
      controller.addListener(_onControllerTextChangedNotifyUpdate);
    }
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FocusScope(
      child: Column(
        children: [
          Card(
            elevation: 0,
            // https://api.flutter.dev/flutter/material/Card-class.html#:~:text=elevated%2C%20filled%20and%20outlined%20types%2C%20as%20described%20in%3A%20https%3A//m3.material.io/components/cards/overview
            clipBehavior: Clip.antiAlias,
            color: ThemeCustom.colorScheme(context).surface,
            child: Padding(
              padding: ThemeCustom.paddingInnerCard.copyWith(left: 4, right: 4),
              child: AnimatedPadding(
                curve: Curves.easeInOut,
                duration: kThemeAnimationDuration,
                padding: EdgeInsets.only(top: topPadding),
                child: Focus(
                  onFocusChange: (newFocus) => updatePadding(isNowFocused: newFocus),
                  child: TextFormField(
                    // focusNode: _focus,
                    autofocus: widget.autofocus,
                    enabled: widget.enabled,
                    controller: controller,
                    style: ThemeCustom.textTheme(context).bodyLarge,
                    decoration: InputDecoration(
                      filled: true,
                      labelText: widget.label,
                      fillColor: Colors.transparent,
                      floatingLabelStyle: ThemeCustom.textTheme(context).headlineSmall!.copyWith(fontSize: ThemeCustom.textTheme(context).headlineSmall!.fontSize! * 1.35),
                      labelStyle: ThemeCustom.textTheme(context).headlineSmall,
                      border: const OutlineInputBorder(borderSide: BorderSide.none /*transparent border*/, borderRadius: BorderRadius.all(Radius.circular(999999))),
                    ),
                    maxLines: null,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void updatePadding({bool? isNowFocused}) {
    bool newFocus = isNowFocused ?? isFocused;
    double newPadding = (newFocus || controller.text.isNotEmpty) ? maxTopPadding : 0;
    if (newPadding != topPadding || isNowFocused != isFocused) {
      setState(() {
        topPadding = newPadding;
        isFocused = newFocus;
      });
    }
  }
}
