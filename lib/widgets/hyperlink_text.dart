import 'package:flutter/material.dart';
import 'package:flutter_linkify/flutter_linkify.dart';
import 'package:linkify/linkify.dart';
import 'package:flutter/gestures.dart';
import '../constants/theme.dart';
import '../utils/utilities.dart';

/// A reusable text widget that automatically detects URLs, email addresses,
/// and phone numbers and makes them tappable.
///
/// You can customize styling for normal text and link text. Falls back to
/// regular Text if content is empty.
class HyperlinkText extends StatelessWidget {
  final String text;
  final TextStyle? style;
  final TextStyle? linkStyle;
  final int? maxLines;
  final TextOverflow overflow;
  final bool softWrap;
  final bool enablePhone;
  final bool enableEmail;
  final bool enableUrl;

  const HyperlinkText(
    this.text, {
    super.key,
    this.style,
    this.linkStyle,
    this.maxLines,
    this.overflow = TextOverflow.visible,
    this.softWrap = true,
    this.enablePhone = true,
    this.enableEmail = true,
    this.enableUrl = true,
  });

  // Removed previous helper; phone detection handled inline.

  @override
  Widget build(BuildContext context) {
    if (text.isEmpty) {
      return const SizedBox.shrink();
    }

    final baseStyle = style ?? AppTextStyles.body;
    final effectiveLinkStyle = linkStyle ??
        baseStyle.copyWith(
          color: AppColors.linkColor,
          decoration: TextDecoration.underline,
          fontWeight: FontWeight.w500,
        );

    // First parse URLs & emails using flutter_linkify
    final parsed = linkify(text, options: const LinkifyOptions());
    final phoneRegex = RegExp(r'(?:\+91|91|0)?[6-9][0-9]{9}');
    final spans = <InlineSpan>[];

    void addPhoneSegments(String rawText) {
      if (!enablePhone) {
        spans.add(TextSpan(text: rawText));
        return;
      }
      int cursor = 0;
      final matches = phoneRegex.allMatches(rawText);
      for (final m in matches) {
        if (m.start > cursor) {
          spans.add(TextSpan(text: rawText.substring(cursor, m.start)));
        }
        final phoneText = rawText.substring(m.start, m.end);
        spans.add(TextSpan(
          text: phoneText,
          style: effectiveLinkStyle,
          recognizer: TapGestureRecognizer()
            ..onTap = () {
              Utilities.dialPhone(context, phoneText);
            },
        ));
        cursor = m.end;
      }
      if (cursor < rawText.length) {
        spans.add(TextSpan(text: rawText.substring(cursor)));
      }
    }

    for (final element in parsed) {
      if (element is TextElement) {
        // Further split for phone numbers
        addPhoneSegments(element.text);
      } else if (element is UrlElement && enableUrl) {
        spans.add(TextSpan(
          text: element.url,
          style: effectiveLinkStyle,
          recognizer: TapGestureRecognizer()
            ..onTap = () => Utilities.openUrl(context, element.url),
        ));
      } else if (element is EmailElement && enableEmail) {
        spans.add(TextSpan(
          text: element.text,
          style: effectiveLinkStyle,
          recognizer: TapGestureRecognizer()
            ..onTap = () => Utilities.openMail(context, element.text),
        ));
      } else {
        spans.add(TextSpan(text: element.text));
      }
    }

    return Text.rich(
      TextSpan(children: spans, style: baseStyle),
      maxLines: maxLines,
      overflow: overflow,
      softWrap: softWrap,
    );
  }
}
