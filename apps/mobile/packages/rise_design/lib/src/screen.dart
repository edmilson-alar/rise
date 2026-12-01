import 'package:flutter/material.dart';

import 'rise_wordmark.dart';
import 'theme.dart';
import 'tokens.g.dart';

/// The brand moment on the first sign-in screen: ink with the line pattern and the mark.
class RiseBrand {
  const RiseBrand({required this.appName, this.tagline});

  final String appName;
  final String? tagline;
}

/// Screen frame shared by every mobile screen (visual-language §6).
///
/// Phone: title top-left, content scrolls, [actions] pinned at the bottom in thumb reach.
/// Wide (tablet landscape, ≥ 840 dp): a fixed ink panel on the left and the content in a
/// column of at most 560 dp, actions right under the content.
class RiseScreen extends StatelessWidget {
  const RiseScreen({
    super.key,
    required this.title,
    this.subtitle,
    this.top,
    this.banner,
    this.body = const [],
    this.actions = const [],
    this.brand,
    this.brandOnPhone = true,
  });

  final String title;
  final Widget? subtitle;

  /// Above the title, for example a "change number" text button.
  final Widget? top;

  /// Full-width banner at the very top (offline, session ended).
  final Widget? banner;
  final List<Widget> body;
  final List<Widget> actions;
  final RiseBrand? brand;

  /// False keeps the brand panel for wide screens only (steps after the first one).
  final bool brandOnPhone;

  static const double wideBreakpoint = 840;

  @override
  Widget build(BuildContext context) {
    final m = RiseMetrics.of(context);
    return Scaffold(
      body: LayoutBuilder(
        builder: (context, constraints) {
          final wide = constraints.maxWidth >= wideBreakpoint;
          final content = <Widget>[
            ?top,
            if (top != null) const SizedBox(height: RiseSpace.md),
            Semantics(header: true, child: Text(title, style: context.riseTitle)),
            if (subtitle != null) ...[
              const SizedBox(height: RiseSpace.sm),
              DefaultTextStyle(style: context.riseBody, child: subtitle!),
            ],
            const SizedBox(height: RiseSpace.xl),
            ...body,
          ];
          final actionColumn = Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var i = 0; i < actions.length; i++) ...[
                if (i > 0) const SizedBox(height: RiseSpace.xs),
                actions[i],
              ],
            ],
          );

          if (wide) {
            return Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (brand != null)
                  SizedBox(width: constraints.maxWidth * 0.38, child: _BrandPanel(brand: brand!, large: true)),
                Expanded(
                  child: SafeArea(
                    child: Column(
                      children: [
                        ?banner,
                        Expanded(
                          child: Center(
                            child: SingleChildScrollView(
                              padding: EdgeInsets.all(m.screenPadding),
                              child: ConstrainedBox(
                                constraints: const BoxConstraints(maxWidth: 560),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.stretch,
                                  children: [
                                    ...content,
                                    if (actions.isNotEmpty) ...[const SizedBox(height: RiseSpace.xl), actionColumn],
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            );
          }

          return Column(
            children: [
              if (brand != null && brandOnPhone) _BrandPanel(brand: brand!, large: false),
              Expanded(
                child: SafeArea(
                  top: brand == null || !brandOnPhone,
                  child: Column(
                    children: [
                      ?banner,
                      Expanded(
                        child: SingleChildScrollView(
                          padding: EdgeInsets.fromLTRB(m.screenPadding, RiseSpace.xl, m.screenPadding, RiseSpace.lg),
                          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: content),
                        ),
                      ),
                      if (actions.isNotEmpty)
                        Padding(
                          padding: EdgeInsets.fromLTRB(m.screenPadding, RiseSpace.xs, m.screenPadding, RiseSpace.md),
                          child: actionColumn,
                        ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _BrandPanel extends StatelessWidget {
  const _BrandPanel({required this.brand, required this.large});

  final RiseBrand brand;
  final bool large;

  @override
  Widget build(BuildContext context) {
    final padding = MediaQuery.paddingOf(context);
    const nameStyle = TextStyle(
      fontFamily: riseFontFamily,
      package: RiseTheme.fontPackage,
      fontWeight: FontWeight.w600,
      color: RiseColors.neutral0,
      height: 1.2,
    );
    final text = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(brand.appName, style: nameStyle.copyWith(fontSize: large ? RiseFontSize.titleLarge : RiseFontSize.headline)),
        if (brand.tagline != null)
          Text(
            brand.tagline!,
            style: nameStyle.copyWith(
              fontWeight: FontWeight.w400,
              color: RiseColors.neutral200,
              fontSize: large ? RiseFontSize.bodyLarge : RiseFontSize.label,
            ),
          ),
      ],
    );
    final child = large
        ? Padding(
            padding: EdgeInsets.fromLTRB(RiseSpace.xxl, padding.top + RiseSpace.xxl, RiseSpace.xxl, RiseSpace.xxl),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [const RiseMark(size: 88), const Spacer(), text],
            ),
          )
        : Padding(
            padding: EdgeInsets.fromLTRB(RiseSpace.lg, padding.top + RiseSpace.lg, RiseSpace.lg, RiseSpace.lg),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                const RiseMark(size: 56),
                const SizedBox(width: RiseSpace.md),
                Expanded(child: text),
              ],
            ),
          );
    return SizedBox(
      height: large ? null : 148 + padding.top,
      child: RisePattern(child: child),
    );
  }
}

/// Two equal options in one control; the chosen one is ink (never yellow: one accent).
class RiseSegmented<T> extends StatelessWidget {
  const RiseSegmented({super.key, required this.options, required this.value, required this.onChanged});

  final List<(T, String)> options;
  final T value;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    final m = RiseMetrics.of(context);
    return Container(
      height: m.controlHeight,
      decoration: BoxDecoration(
        border: Border.all(color: RiseColors.brandInk, width: 1.5),
        borderRadius: BorderRadius.circular(RiseRadius.md),
      ),
      child: Row(
        children: [
          for (final (v, label) in options)
            Expanded(
              child: Semantics(
                button: true,
                selected: v == value,
                child: InkWell(
                  onTap: () => onChanged(v),
                  borderRadius: BorderRadius.circular(RiseRadius.md - 2),
                  child: Container(
                    alignment: Alignment.center,
                    margin: const EdgeInsets.all(3),
                    decoration: BoxDecoration(
                      color: v == value ? RiseColors.brandInk : null,
                      borderRadius: BorderRadius.circular(RiseRadius.md - 3),
                    ),
                    child: Text(
                      label,
                      style: TextStyle(
                        fontFamily: riseFontFamily,
                        package: RiseTheme.fontPackage,
                        fontSize: m.buttonTextSize,
                        fontWeight: FontWeight.w600,
                        color: v == value ? RiseColors.neutral0 : RiseColors.brandInk,
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
