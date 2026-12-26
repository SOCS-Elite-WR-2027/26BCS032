import 'package:flutter/material.dart';
import '../providers/app_state.dart';
import '../app/theme.dart';
import '../screens/home_shell.dart';

class CarCareDiyApp extends StatefulWidget {
  final AppState appState;
  const CarCareDiyApp({super.key, required this.appState});

  @override
  State<CarCareDiyApp> createState() => _CarCareDiyAppState();
}

class _CarCareDiyAppState extends State<CarCareDiyApp> {
  @override
  void initState() {
    super.initState();
    widget.appState.addListener(_onChanged);
  }

  @override
  void dispose() {
    widget.appState.removeListener(_onChanged);
    super.dispose();
  }

  void _onChanged() => setState(() {});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CarCareDIY',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: widget.appState.themeMode,
      builder: (context, child) {
        final mq = MediaQuery.of(context);
        return MediaQuery(
          data: mq.copyWith(
            textScaler: TextScaler.linear(widget.appState.textScale),
          ),
          child: child ?? const SizedBox.shrink(),
        );
      },
      home: HomeShell(appState: widget.appState),
    );
  }
}
