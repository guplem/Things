import "package:flutter/material.dart";
import "package:flutter_markdown_plus/flutter_markdown_plus.dart";
import "package:things/theme/theme_custom.dart";
import "package:url_launcher/url_launcher.dart";

/// A customizable Markdown body widget that renders Markdown text with optional styling.
///
/// This widget wraps [MarkdownBody] from flutter_markdown_plus package and applies the app's
/// theme styling while providing consistent link handling behavior.
///
/// Use [MarkdownBodyCustom] when you need to render Markdown content inline within
/// other widgets (e.g., in cards, list items). For scrollable Markdown content,
/// consider wrapping it in a [SingleChildScrollView].
class MarkdownBodyCustom extends StatelessWidget {
  const MarkdownBodyCustom({
    super.key,
    required this.data,
    this.styleSheet,
    this.selectable = false,
    this.shrinkWrap = true,
    this.maxLines,
    this.overflow,
    this.softLineBreak = false,
    this.baseTextStyle,
  });

  /// The Markdown text to render.
  final String data;

  /// Custom stylesheet for the Markdown content. If null, a default stylesheet
  /// based on the current theme will be used.
  final MarkdownStyleSheet? styleSheet;

  /// Whether the rendered Markdown text is selectable.
  final bool selectable;

  /// Whether the Markdown content should shrink-wrap its contents.
  final bool shrinkWrap;

  /// The maximum number of lines to display. Only works when [overflow] is set
  /// to [TextOverflow.ellipsis].
  ///
  /// Note: Markdown block elements (like lists, code blocks) may not respect this limit.
  final int? maxLines;

  /// How visual overflow should be handled.
  final TextOverflow? overflow;

  /// Whether to treat soft line breaks as line breaks in the output.
  /// When false, soft line breaks will be treated as spaces (default Markdown behavior).
  final bool softLineBreak;

  /// The base text style to use for the Markdown body text.
  /// If null, the theme's [TextTheme.bodyMedium] will be used.
  final TextStyle? baseTextStyle;

  /// Builds the default [MarkdownStyleSheet] based on the current theme.
  ///
  /// This ensures consistent styling with the app's theme while customizing
  /// specific Markdown elements. Uses [ThemeCustom] helpers for consistency.
  MarkdownStyleSheet _buildDefaultStyleSheet(BuildContext context) {
    final ThemeData theme = ThemeCustom.of(context);
    final TextTheme textTheme = ThemeCustom.textTheme(context);
    final ColorScheme colorScheme = ThemeCustom.colorScheme(context);

    // Use the provided base style or fall back to bodyMedium
    final TextStyle effectiveBaseStyle = baseTextStyle ?? textTheme.bodyMedium ?? const TextStyle();

    return MarkdownStyleSheet.fromTheme(theme).copyWith(
      // Paragraph text style
      p: effectiveBaseStyle,

      // Headings use the app's text theme for consistency
      h1: textTheme.headlineLarge,
      h2: textTheme.headlineMedium,
      h3: textTheme.headlineSmall,
      h4: textTheme.titleLarge,
      h5: textTheme.titleMedium,
      h6: textTheme.titleSmall,

      // Strong (bold) inherits base style with bold weight
      strong: effectiveBaseStyle.copyWith(fontWeight: FontWeight.bold),

      // Emphasis (italic) inherits base style with italic
      em: effectiveBaseStyle.copyWith(fontStyle: FontStyle.italic),

      // Links are styled with the tertiary color (consistent with Linkify usage in the codebase)
      a: effectiveBaseStyle.copyWith(color: colorScheme.tertiary),

      // Inline code styling
      code: effectiveBaseStyle.copyWith(
        backgroundColor: colorScheme.surfaceContainerHighest,
        fontFamily: "monospace",
        fontSize: effectiveBaseStyle.fontSize != null ? effectiveBaseStyle.fontSize! * 0.9 : null,
      ),

      // Code block styling
      codeblockDecoration: BoxDecoration(color: colorScheme.surfaceContainerHighest, borderRadius: ThemeCustom.borderRadiusStandard),

      // Blockquote styling
      blockquote: effectiveBaseStyle.copyWith(color: colorScheme.onSurfaceVariant, fontStyle: FontStyle.italic),
      blockquoteDecoration: BoxDecoration(
        border: Border(left: BorderSide(color: colorScheme.primary, width: 4)),
      ),

      // List styling
      listBullet: effectiveBaseStyle,

      // Reduce default padding for more compact display
      pPadding: EdgeInsets.zero,
      h1Padding: const EdgeInsets.only(top: ThemeCustom.spaceVertical),
      h2Padding: const EdgeInsets.only(top: ThemeCustom.spaceVertical),
      h3Padding: const EdgeInsets.only(top: ThemeCustom.spaceVertical),
      h4Padding: const EdgeInsets.only(top: ThemeCustom.spaceVertical / 2),
      h5Padding: const EdgeInsets.only(top: ThemeCustom.spaceVertical / 2),
      h6Padding: const EdgeInsets.only(top: ThemeCustom.spaceVertical / 2),
      blockquotePadding: const EdgeInsets.only(left: ThemeCustom.spaceHorizontal, top: 4, bottom: 4),
    );
  }

  /// Handles tap events on links in the Markdown content.
  Future<void> _onTapLink(String text, String? href, String title) async {
    if (href == null || href.isEmpty) return;

    final Uri uri = Uri.parse(href);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }

  @override
  Widget build(BuildContext context) {
    final MarkdownStyleSheet effectiveStyleSheet = styleSheet ?? _buildDefaultStyleSheet(context);

    return MarkdownBody(
      data: data,
      styleSheet: effectiveStyleSheet,
      selectable: selectable,
      shrinkWrap: shrinkWrap,
      softLineBreak: softLineBreak,
      onTapLink: _onTapLink,
    );
  }
}
