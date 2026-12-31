import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/session/session_restarter.dart';
import 'app.dart';

class SessionHost extends StatefulWidget {
  const SessionHost({super.key, required this.restarter, required this.overrides});

  final SessionRestarter restarter;
  final List<Override> overrides;

  @override
  State<SessionHost> createState() => _SessionHostState();
}

class _SessionHostState extends State<SessionHost> {
  @override
  void initState() {
    super.initState();
    widget.restarter.addListener(_rebuild);
  }

  @override
  void dispose() {
    widget.restarter.removeListener(_rebuild);
    super.dispose();
  }

  void _rebuild() => setState(() {});

  @override
  Widget build(BuildContext context) {
    return ProviderScope(
      key: ValueKey<int>(widget.restarter.generation),
      overrides: widget.overrides,
      child: CustomerApp(showsSplash: widget.restarter.generation == 0),
    );
  }
}
