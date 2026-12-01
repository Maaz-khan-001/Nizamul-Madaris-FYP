import 'package:flutter/material.dart';

class HideOnScrollHeader extends StatefulWidget {
  const HideOnScrollHeader({
    super.key,
    required this.header,
    required this.child,
    this.onNearEnd,
    this.nearEndExtent = 320,
    this.maxHeaderFraction = 0.6,
    this.threshold = 12,
  });

  final Widget header;
  final Widget child;
  final VoidCallback? onNearEnd;
  final double nearEndExtent;

  final double maxHeaderFraction;

  final double threshold;

  @override
  State<HideOnScrollHeader> createState() => _HideOnScrollHeaderState();
}

class _HideOnScrollHeaderState extends State<HideOnScrollHeader> {
  bool _visible = true;
  double _accumulated = 0;

  void _setVisible(bool value) {
    _accumulated = 0;
    if (_visible != value) setState(() => _visible = value);
  }

  bool _onNotification(Notification notification) {
    if (notification is ScrollMetricsNotification) {
      if (notification.metrics.maxScrollExtent <= 0) _setVisible(true);
      return false;
    }
    if (notification is! ScrollNotification ||
        notification.metrics.axis != Axis.vertical ||
        notification.depth != 0) {
      return false;
    }
    final metrics = notification.metrics;
    if (notification is ScrollUpdateNotification) {
      final delta = notification.scrollDelta ?? 0;
      if (metrics.pixels <= 0) {
        _setVisible(true);
      } else if (delta != 0 && notification.dragDetails != null) {
        if ((delta > 0) != (_accumulated > 0)) _accumulated = 0;
        _accumulated += delta;
        if (_accumulated > widget.threshold && metrics.maxScrollExtent > 160) {
          _setVisible(false);
        } else if (_accumulated < -widget.threshold) {
          _setVisible(true);
        }
      }
    }
    final onNearEnd = widget.onNearEnd;
    if (onNearEnd != null &&
        metrics.extentAfter < widget.nearEndExtent &&
        notification is! ScrollStartNotification) {
      onNearEnd();
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final maxHeader =
        MediaQuery.sizeOf(context).height * widget.maxHeaderFraction;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ClipRect(
          child: AnimatedAlign(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOut,
            alignment: Alignment.topCenter,
            heightFactor: _visible ? 1 : 0,
            child: ConstrainedBox(
              constraints: BoxConstraints(maxHeight: maxHeader),
              child: SingleChildScrollView(child: widget.header),
            ),
          ),
        ),
        Expanded(
          child: NotificationListener<Notification>(
            onNotification: _onNotification,
            child: widget.child,
          ),
        ),
      ],
    );
  }
}
