import 'package:flutter/material.dart';
import '../utilities/responsive.dart';

/// Centers page content with responsive horizontal padding and max width on tablets.
class ResponsiveContainer extends StatelessWidget {
  final Widget child;
  final double topPadding;
  final double bottomPadding;

  const ResponsiveContainer({
    super.key,
    required this.child,
    this.topPadding = 16,
    this.bottomPadding = 16,
  });

  @override
  Widget build(BuildContext context) {
    final hPad = Responsive.horizontalPadding(context);
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: Responsive.maxContentWidth),
        child: Padding(
          padding: EdgeInsets.fromLTRB(hPad, topPadding, hPad, bottomPadding),
          child: child,
        ),
      ),
    );
  }
}

/// Simple responsive row-based grid that renders 1 column on phones and 2 on tablets.
class ResponsiveCardGrid extends StatelessWidget {
  final List<Widget> children;
  final double spacing;

  const ResponsiveCardGrid({
    super.key,
    required this.children,
    this.spacing = 12,
  });

  @override
  Widget build(BuildContext context) {
    final columns = Responsive.cardColumns(context);
    if (columns == 1) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (int i = 0; i < children.length; i++) ...[
            children[i],
            if (i < children.length - 1) SizedBox(height: spacing),
          ],
        ],
      );
    }

    final rows = <Widget>[];
    for (int i = 0; i < children.length; i += 2) {
      rows.add(
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: children[i]),
              SizedBox(width: spacing),
              Expanded(
                child: i + 1 < children.length ? children[i + 1] : const SizedBox.shrink(),
              ),
            ],
          ),
        ),
      );
      if (i + 2 < children.length) rows.add(SizedBox(height: spacing));
    }
    return Column(children: rows);
  }
}
