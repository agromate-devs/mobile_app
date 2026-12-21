import 'package:flutter/material.dart';

/// Uppercase title of a section, same style as the Plant Editor sections.
/// [trailing] is shown on the right (e.g. a counter).
class SectionTitle extends StatelessWidget {
  final String title;
  final String? trailing;

  const SectionTitle(this.title, {super.key, this.trailing});

  static const _style = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.bold,
    color: Colors.blueGrey,
    letterSpacing: 1.2,
  );

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 20, bottom: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title.toUpperCase(), style: _style),
          if (trailing != null) Text(trailing!, style: _style),
        ],
      ),
    );
  }
}
