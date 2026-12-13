import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'app_state.dart';
import 'core/theme.dart';
import 'ui/home.dart';
import 'ui/import_sheet.dart';
import 'ui/servers.dart';
import 'ui/settings.dart';
import 'ui/widgets.dart';

class SitrApp extends StatelessWidget {
  const SitrApp({super.key, required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: state,
      builder: (context, _) {
        final ar = state.ar;
        return StateScope(
          state: state,
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            title: 'Sitr',
            theme: buildTheme(ar: ar),
            locale: Locale(ar ? 'ar' : 'en'),
            supportedLocales: const [Locale('ar'), Locale('en')],
            localizationsDelegates: const [
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            home: const RootShell(),
          ),
        );
      },
    );
  }
}

class RootShell extends StatefulWidget {
  const RootShell({super.key});

  @override
  State<RootShell> createState() => _RootShellState();
}

class _RootShellState extends State<RootShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final state = StateScope.of(context);
    final s = state.s;

    if (!state.ready) {
      return const _Splash();
    }

    return Scaffold(
      backgroundColor: Palette.ink,
      body: Column(
        children: [
          Expanded(
            child: IndexedStack(
              index: _index,
              children: [
                HomePage(
                  onOpenSettings: () => setState(() => _index = 2),
                  onOpenServers: () => setState(() => _index = 1),
                ),
                ServersPage(onAdd: () => showImportSheet(context)),
                const SettingsPage(),
              ],
            ),
          ),
          NavBar(
            index: _index,
            onSelect: (i) => setState(() => _index = i),
            items: [
              (icon: Icons.power_settings_new_rounded, label: s.tabHome),
              (icon: Icons.public_rounded, label: s.tabServers),
              (icon: Icons.tune_rounded, label: s.tabSettings),
            ],
          ),
        ],
      ),
    );
  }
}

class _Splash extends StatelessWidget {
  const _Splash();

  @override
  Widget build(BuildContext context) {
    return const AuroraBackground(
      child: Center(
        child: SizedBox(
          width: 64,
          height: 64,
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: Palette.aurora,
              borderRadius: BorderRadius.all(Radius.circular(20)),
            ),
            child: Icon(Icons.shield_rounded, color: Color(0xFF04120E), size: 30),
          ),
        ),
      ),
    );
  }
}
