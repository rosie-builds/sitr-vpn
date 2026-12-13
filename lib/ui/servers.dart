import 'package:flutter/material.dart';

import '../core/theme.dart';
import '../models.dart';
import 'widgets.dart';

class ServersPage extends StatefulWidget {
  const ServersPage({super.key, required this.onAdd});

  final VoidCallback onAdd;

  @override
  State<ServersPage> createState() => _ServersPageState();
}

class _ServersPageState extends State<ServersPage> {
  final _search = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = StateScope.of(context);
    final s = state.s;
    final profiles = state.profiles.where((p) {
      if (_query.trim().isEmpty) return true;
      final q = _query.trim().toLowerCase();
      return p.name.toLowerCase().contains(q) || p.endpoint.toLowerCase().contains(q);
    }).toList();

    return AuroraBackground(
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        s.tabServers,
                        style: const TextStyle(
                          fontFamily: 'Plex',
                          fontSize: 22,
                          fontWeight: FontWeight.w600,
                          color: Palette.text,
                          height: 1.1,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        s.serversSub,
                        style: TextStyle(
                          fontFamily: 'Plex',
                          fontSize: 12,
                          color: Palette.muted.withValues(alpha: 0.95),
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),
                  IconButton(
                    tooltip: s.ping,
                    onPressed: state.refreshLatency,
                    style: IconButton.styleFrom(
                      backgroundColor: Colors.white.withValues(alpha: 0.05),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                        side: const BorderSide(color: Palette.line),
                      ),
                    ),
                    icon: const Icon(Icons.speed_rounded, size: 19, color: Palette.text),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    tooltip: s.addServer,
                    onPressed: widget.onAdd,
                    style: IconButton.styleFrom(
                      backgroundColor: Palette.mint.withValues(alpha: 0.16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                        side: BorderSide(color: Palette.mint.withValues(alpha: 0.35)),
                      ),
                    ),
                    icon: const Icon(Icons.add_rounded, size: 20, color: Palette.mint),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              if (state.profiles.length > 3)
                TextField(
                  controller: _search,
                  onChanged: (v) => setState(() => _query = v),
                  style: const TextStyle(fontFamily: 'Plex', fontSize: 13.5, color: Palette.text),
                  cursorColor: Palette.mint,
                  decoration: InputDecoration(
                    hintText: s.searchServers,
                    hintStyle: TextStyle(
                      fontFamily: 'Plex',
                      fontSize: 13,
                      color: Palette.muted.withValues(alpha: 0.8),
                    ),
                    prefixIcon: Icon(Icons.search_rounded, size: 19, color: Palette.muted.withValues(alpha: 0.9)),
                    filled: true,
                    fillColor: Colors.white.withValues(alpha: 0.045),
                    contentPadding: const EdgeInsets.symmetric(vertical: 14),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: const BorderSide(color: Palette.line),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: const BorderSide(color: Palette.line),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide(color: Palette.mint.withValues(alpha: 0.6)),
                    ),
                  ),
                ),
              if (state.profiles.length > 3) const SizedBox(height: 14),
              Expanded(
                child: profiles.isEmpty
                    ? _EmptyState(onAdd: widget.onAdd)
                    : ListView.separated(
                        padding: const EdgeInsets.only(bottom: 18),
                        itemCount: profiles.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 10),
                        itemBuilder: (context, i) {
                          final profile = profiles[i];
                          final selected = state.active?.id == profile.id;
                          return ServerTile(
                            profile: profile,
                            selected: selected,
                            pingLabel: profile.latencyMs == null ? null : '${profile.latencyMs} ${s.ms}',
                            onTap: () => state.selectProfile(profile.id),
                            trailing: PopupMenuButton<String>(
                              icon: Icon(
                                Icons.more_horiz_rounded,
                                size: 18,
                                color: Palette.muted.withValues(alpha: 0.9),
                              ),
                              color: Palette.surfaceHi,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                              onSelected: (value) {
                                if (value == 'delete') {
                                  state.deleteProfile(profile.id);
                                  ScaffoldMessenger.of(context)
                                    ..hideCurrentSnackBar()
                                    ..showSnackBar(SnackBar(content: Text(s.deleted)));
                                }
                              },
                              itemBuilder: (context) => [
                                PopupMenuItem(
                                  value: 'delete',
                                  child: Row(
                                    children: [
                                      const Icon(Icons.delete_outline_rounded, size: 18, color: Palette.rose),
                                      const SizedBox(width: 8),
                                      Text(
                                        s.deleteServer,
                                        style: const TextStyle(
                                          fontFamily: 'Plex',
                                          fontSize: 13,
                                          color: Palette.text,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.onAdd});

  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final s = StateScope.of(context).s;
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 92,
            height: 92,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [Palette.violet.withValues(alpha: 0.28), Palette.violet.withValues(alpha: 0.02)],
              ),
              border: Border.all(color: Palette.violet.withValues(alpha: 0.28)),
            ),
            child: const Icon(Icons.dns_rounded, size: 34, color: Palette.violet),
          ),
          const SizedBox(height: 20),
          Text(
            s.emptyServersTitle,
            style: const TextStyle(
              fontFamily: 'Plex',
              fontSize: 17,
              fontWeight: FontWeight.w600,
              color: Palette.text,
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: 280,
            child: Text(
              s.emptyServersBody,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Plex',
                fontSize: 12.5,
                height: 1.6,
                color: Palette.muted.withValues(alpha: 0.95),
              ),
            ),
          ),
          const SizedBox(height: 22),
          FilledButton.icon(
            onPressed: onAdd,
            style: FilledButton.styleFrom(
              backgroundColor: Palette.mint,
              foregroundColor: const Color(0xFF04120E),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              textStyle: const TextStyle(
                fontFamily: 'Plex',
                fontSize: 13.5,
                fontWeight: FontWeight.w600,
              ),
            ),
            icon: const Icon(Icons.add_rounded, size: 18),
            label: Text(s.addServer),
          ),
        ],
      ),
    );
  }
}

/// Kept next to the page so a caller can build the same tile elsewhere.
VpnProfile? activeProfileOf(List<VpnProfile> profiles, String? id) {
  if (profiles.isEmpty) return null;
  for (final p in profiles) {
    if (p.id == id) return p;
  }
  return profiles.first;
}
