import 'package:flutter/material.dart';

import '../core/theme.dart';
import 'widgets.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final state = StateScope.of(context);
    final s = state.s;
    return AuroraBackground(
      accent: Palette.violet,
      child: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 24),
          children: [
            Text(
              s.tabSettings,
              style: const TextStyle(
                fontFamily: 'Plex',
                fontSize: 22,
                fontWeight: FontWeight.w600,
                color: Palette.text,
                height: 1.1,
              ),
            ),
            const SizedBox(height: 18),
            SectionLabel(s.settingsLang),
            GlassCard(
              padding: const EdgeInsets.all(6),
              child: Row(
                children: [
                  _LangOption(
                    label: s.arabic,
                    selected: state.ar,
                    onTap: () => state.setLanguage(arabic: true),
                  ),
                  _LangOption(
                    label: s.english,
                    selected: !state.ar,
                    onTap: () => state.setLanguage(arabic: false),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            GlassCard(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: Row(
                children: [
                  const Icon(Icons.bolt_rounded, size: 19, color: Palette.amber),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      s.settingsAuto,
                      style: const TextStyle(
                        fontFamily: 'Plex',
                        fontSize: 13.5,
                        fontWeight: FontWeight.w500,
                        color: Palette.text,
                      ),
                    ),
                  ),
                  Switch(
                    value: state.autoConnect,
                    onChanged: state.setAutoConnect,
                    activeThumbColor: const Color(0xFF04120E),
                    activeTrackColor: Palette.mint,
                    inactiveThumbColor: Palette.muted,
                    inactiveTrackColor: Colors.white.withValues(alpha: 0.08),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            SectionLabel(s.settingsKill),
            GlassCard(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.gpp_maybe_rounded, size: 19, color: Palette.violet),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      s.settingsKillBody,
                      style: TextStyle(
                        fontFamily: 'Plex',
                        fontSize: 12.5,
                        height: 1.65,
                        color: Palette.muted.withValues(alpha: 0.98),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            SectionLabel(s.about),
            GlassCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    s.aboutBody,
                    style: TextStyle(
                      fontFamily: 'Plex',
                      fontSize: 12.5,
                      height: 1.65,
                      color: Palette.muted.withValues(alpha: 0.98),
                    ),
                  ),
                  const SizedBox(height: 16),
                  _InfoRow(label: s.settingsEngine, value: state.engine.label),
                  const SizedBox(height: 8),
                  _InfoRow(label: s.version, value: '1.0.0 (1)'),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LangOption extends StatelessWidget {
  const _LangOption({required this.label, required this.selected, required this.onTap});

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            gradient: selected
                ? LinearGradient(
                    colors: [
                      Palette.mint.withValues(alpha: 0.22),
                      Palette.violet.withValues(alpha: 0.16),
                    ],
                  )
                : null,
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'Plex',
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: selected ? Palette.text : Palette.muted,
            ),
          ),
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          label,
          style: TextStyle(
            fontFamily: 'Plex',
            fontSize: 12,
            color: Palette.muted.withValues(alpha: 0.95),
          ),
        ),
        const Spacer(),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontFamily: 'Grotesk',
              fontSize: 11.5,
              color: Palette.text.withValues(alpha: 0.9),
            ),
          ),
        ),
      ],
    );
  }
}
