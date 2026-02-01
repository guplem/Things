import "package:flutter/material.dart";
import "package:things/global/widgets/data_widget.dart";
import "package:things/theme/theme_custom.dart";

class TextFormFieldCustom extends DataWidget<String?, String?> {
  const TextFormFieldCustom({
    super.initialValue,
    required this.label,
    super.key,
    this.enabled = true,
    this.autofocus = false,
    required super.onUpdate,
  });

  final String label;
  final bool enabled, autofocus;

  @override
  State<TextFormFieldCustom> createState() => _TextFormFieldCustomState();
}

class _TextFormFieldCustomState extends State<TextFormFieldCustom> {
  late final TextEditingController controller;
  bool _hasUserEdited = false; // new flag to track user modification
  String? _lastAutoSetValue; // tracks the last programmatically set value

  double topPadding = 0;
  double maxTopPadding = 18;
  bool isFocused = false;

  @override
  void initState() {
    super.initState();
    controller = TextEditingController(text: widget.initialValue);
    _lastAutoSetValue = widget.initialValue;
    topPadding = controller.text.isNotEmpty ? maxTopPadding : 0;
    controller.addListener(_onControllerTextChangedNotifyUpdate);
    controller.addListener(updatePadding);
  }

  void _onControllerTextChangedNotifyUpdate() {
    // Pass trimmed text directly (can be empty string) to allow distinction between
    // "user cleared the field" (empty string) and "field not modified" (null initial state).
    // Consumers can use trimAndSetNullIfEmpty if they need null-coalescing behavior.
    widget.onUpdate(controller.text.trim());
    // Mark as user edited if text differs from last auto-set value
    if (controller.text != _lastAutoSetValue) {
      _hasUserEdited = true;
    }
  }

  @override
  void didUpdateWidget(covariant TextFormFieldCustom oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Only update if initialValue changed and user hasn't edited the text
    if (!_hasUserEdited && oldWidget.initialValue != widget.initialValue) {
      controller.removeListener(_onControllerTextChangedNotifyUpdate);
      controller.text = widget.initialValue ?? "";
      _lastAutoSetValue = widget.initialValue;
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
                      floatingLabelStyle: ThemeCustom.textTheme(
                        context,
                      ).headlineSmall!.copyWith(fontSize: ThemeCustom.textTheme(context).headlineSmall!.fontSize! * 1.35),
                      labelStyle: ThemeCustom.textTheme(context).headlineSmall,
                      border: const OutlineInputBorder(
                        borderSide: BorderSide.none /*transparent border*/,
                        borderRadius: BorderRadius.all(Radius.circular(999999)),
                      ),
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
