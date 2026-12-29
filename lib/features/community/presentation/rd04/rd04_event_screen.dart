import 'package:flutter/material.dart';

import '../../data/rd04_data.dart';
import '../../data/rd25_data.dart';
import '../rd25/rd25_event_screen.dart';

class Rd04EventScreen extends StatefulWidget {
  const Rd04EventScreen({
    super.key,
    required this.event,
    required this.state,
    this.onChanged,
  });

  final Rd04Event event;
  final Rd04State state;
  final VoidCallback? onChanged;

  @override
  State<Rd04EventScreen> createState() => _Rd04EventScreenState();
}

class _Rd04EventScreenState extends State<Rd04EventScreen> {
  @override
  void initState() {
    super.initState();
    if (widget.state.savedEvents.contains(widget.event.name)) {
      Rd25Data.saved.add(widget.event.index);
    }
  }

  void _syncSavedState() {
    if (Rd25Data.isSaved(widget.event)) {
      widget.state.savedEvents.add(widget.event.name);
    } else {
      widget.state.savedEvents.remove(widget.event.name);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Rd25EventScreen(
      event: widget.event,
      onChanged: () {
        _syncSavedState();
        widget.onChanged?.call();
      },
    );
  }
}
