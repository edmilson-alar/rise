import 'package:flutter/material.dart';

import 'tokens.g.dart';

/// The Rise app mark: yellow rounded square with the wordmark.
/// Provisional until the official logo artwork is exported (contracts/tokens/logo).
class RiseMark extends StatelessWidget {
  const RiseMark({super.key, this.size = 96, this.label = 'Rise'});

  final double size;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Rise',
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: RiseColors.brandPrimary,
          borderRadius: BorderRadius.circular(size * 0.14),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontFamily: riseFontFamily,
            package: 'rise_design',
            fontWeight: FontWeight.w700,
            fontSize: size * 0.3,
            color: RiseColors.brandInk,
          ),
        ),
      ),
    );
  }
}
