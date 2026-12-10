import 'package:flutter/material.dart';
import 'package:metro_mobile/design_system/design_system.dart';
import 'package:metro_mobile/features/network/presentation/widgets/route/route_search_body.dart';
import 'package:metro_mobile/l10n/l10n.dart';

/// P25/P26. Tra cứu lộ trình giữa hai ga, mở từ ga hoặc trợ lý.
class RouteSearchScreen extends StatelessWidget {
  const RouteSearchScreen({this.from, this.to, super.key});

  final String? from;
  final String? to;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.routeSearchTitle)),
      body: ListView(
        padding: const EdgeInsets.all(MetroSpacing.md),
        children: [RouteSearchBody(from: from, to: to)],
      ),
    );
  }
}
