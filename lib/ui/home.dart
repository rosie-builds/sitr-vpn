import 'package:flutter/material.dart';

import '../app_state.dart';
import '../core/format.dart';
import '../core/theme.dart';
import '../models.dart';
import 'widgets.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key, required this.onOpenSettings, required this.onOpenServers});

  final VoidCallback onOpenSettings;
  final VoidCallback onOpenServers;

  @override
  Widget build(BuildContext context) {
    final state = StateScope.of(context);
    final s = state.s;
    final color = stateColor(state.state);
    final profile = state.active;

    final String orbLabel;
    final String orbHint;
    switch (state.state) {
      case TunnelState.up:
        orbLabel = s.disconnect;
        orbHint = s.tapToDisconnect;
      case TunnelState.connecting:
        orbLabel = s.statusConnecting;
        orbHint = profile == null ? s.tapToConnect : '${s.connectingTo} ${profile.name}';
      case TunnelState.disconnecting:
        orbLabel = s.statusDisconnecting;
        orbHint = s.tapToConnect;
      case TunnelState.error:
        orbLabel = s.retry;
        orbHint = s.statusError;
      case TunnelState.down:
        orbLabel = s.connect;
        orbHint = s.tapToConnect;
    }

    return AuroraBackground(
      accent: color,
      child: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 6, 20, 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _Header(onOpenSettings: onOpenSettings),
              const SizedBox(height: 14),
              _StatusRow(color: color, label: _statusText(state)),
              const SizedBox(height: 4),
              Center(
                child: ConnectOrb(
                  state: state.state,
                  label: orbLabel,
                  hint: orbHint,
                  onTap: () {
                    if (state.state == TunnelState.error) {
                      state.clearError();
                    } else {
                      state.toggle();
                    }
                  },
                ),
              ),
              const SizedBox(height: 6),
              if (state.errorDetail != null) ...[
                _ErrorBanner(message: state.errorDetail!),
                const SizedBox(height: 14),
              ],
              Row(
                children: [
                  Expanded(
                    child: _StatCard(
                      label: s.download,
                      icon: Icons.south_rounded,
                      color: Palette.mint,
                      value: fmtRate(state.rxRate),
                      total: fmtBytes(state.rx),
                      values: state.rxHistory,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _StatCard(
                      label: s.upload,
                      icon: Icons.north_rounded,
                      color: Palette.violet,
                      value: fmtRate(state.txRate),
                      total: fmtBytes(state.tx),
                      values: state.txHistory,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              SectionLabel(s.server),
              GlassCard(
                onTap: onOpenServers,
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                child: Row(
                  children: [
                    Monogram(
                      label: profile?.name ?? '—',
                      color: profile == null ? Palette.muted : Palette.violet,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            profile?.name ?? s.noServer,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontFamily: 'Plex',
                              fontSize: 14.5,
                              fontWeight: FontWeight.w600,
                              color: Palette.text,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            profile?.endpoint ?? s.serversSub,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontFamily: 'Grotesk',
                              fontSize: 11.5,
                              color: Palette.muted.withValues(alpha: 0.95),
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (profile?.latencyMs != null)
                      Pill(
                        label: '${profile!.latencyMs} ${s.ms}',
                        color: Palette.mint,
                      ),
                    const SizedBox(width: 6),
                    Text(
                      s.changeServer,
                      style: const TextStyle(
                        fontFamily: 'Plex',
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Palette.mint,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _statusText(AppState state) {
    final s = state.s;
    switch (state.state) {
      case TunnelState.up:
        return s.statusConnected;
      case TunnelState.connecting:
        return s.statusConnecting;
      case TunnelState.disconnecting:
        return s.statusDisconnecting;
      case TunnelState.error:
        return s.statusError;
      case TunnelState.down:
        return s.statusIdle;
    }
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.onOpenSettings});

  final VoidCallback onOpenSettings;

  @override
  Widget build(BuildContext context) {
    final state = StateScope.of(context);
    final s = state.s;
    return Row(
      children: [
        Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            gradient: Palette.aurora,
            boxShadow: [
              BoxShadow(
                color: Palette.mint.withValues(alpha: 0.28),
                blurRadius: 18,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: const Icon(Icons.shield_rounded, color: Color(0xFF04120E), size: 22),
        ),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              s.appName,
              style: const TextStyle(
                fontFamily: 'Plex',
                fontSize: 19,
                fontWeight: FontWeight.w600,
                color: Palette.text,
                height: 1.1,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              s.tagline,
              style: TextStyle(
                fontFamily: 'Plex',
                fontSize: 11.5,
                color: Palette.muted.withValues(alpha: 0.95),
              ),
            ),
          ],
        ),
        const Spacer(),
        if (state.isPreview)
          Padding(
            padding: const EdgeInsetsDirectional.only(end: 8),
            child: Pill(label: s.previewNotice, color: Palette.amber),
          ),
        IconButton(
          onPressed: onOpenSettings,
          style: IconButton.styleFrom(
            backgroundColor: Colors.white.withValues(alpha: 0.05),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
              side: const BorderSide(color: Palette.line),
            ),
          ),
          icon: const Icon(Icons.tune_rounded, size: 20, color: Palette.text),
        ),
      ],
    );
  }
}

class _StatusRow extends StatelessWidget {
  const _StatusRow({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    final state = StateScope.of(context);
    return Center(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 7,
            height: 7,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: color,
              boxShadow: [
                BoxShadow(color: color.withValues(alpha: 0.8), blurRadius: 10),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            label,
            style: TextStyle(
              fontFamily: 'Plex',
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
          if (state.connected) ...[
            const SizedBox(width: 10),
            Text('·', style: TextStyle(color: Palette.muted.withValues(alpha: 0.6))),
            const SizedBox(width: 10),
            Directionality(
              textDirection: TextDirection.ltr,
              child: Text(
                fmtDuration(state.session),
                style: numberStyle(size: 12.5, color: Palette.muted, weight: FontWeight.w500),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.label,
    required this.icon,
    required this.color,
    required this.value,
    required this.total,
    required this.values,
  });

  final String label;
  final IconData icon;
  final Color color;
  final String value;
  final String total;
  final List<double> values;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 14, color: color),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  fontFamily: 'Plex',
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: Palette.muted,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Directionality(
            textDirection: TextDirection.ltr,
            child: Text(value, style: numberStyle(size: 17, color: Palette.text)),
          ),
          const SizedBox(height: 2),
          Directionality(
            textDirection: TextDirection.ltr,
            child: Text(
              total,
              style: numberStyle(
                size: 11,
                color: Palette.muted.withValues(alpha: 0.9),
                weight: FontWeight.w500,
              ),
            ),
          ),
          const SizedBox(height: 6),
          Sparkline(values: values, color: color),
        ],
      ),
    );
  }
}

class _ErrorBanner extends StatelessWidget {
  const _ErrorBanner({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Palette.rose.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Palette.rose.withValues(alpha: 0.38)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.error_outline_rounded, size: 18, color: Palette.rose),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(
                fontFamily: 'Plex',
                fontSize: 12.5,
                height: 1.5,
                color: Palette.text,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
