import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../core/theme.dart';
import '../models.dart';
import '../wg_config.dart';
import 'widgets.dart';

Future<void> showImportSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => const ImportSheet(),
  );
}

class ImportSheet extends StatefulWidget {
  const ImportSheet({super.key});

  @override
  State<ImportSheet> createState() => _ImportSheetState();
}

class _ImportSheetState extends State<ImportSheet> {
  final _config = TextEditingController();
  final _name = TextEditingController();
  WgParseResult? _parsed;

  @override
  void dispose() {
    _config.dispose();
    _name.dispose();
    super.dispose();
  }

  void _revalidate() {
    final text = _config.text.trim();
    final result = text.isEmpty ? null : WgConfig.parse(text);
    setState(() => _parsed = result);
    if (result != null && result.isOk && _name.text.trim().isEmpty) {
      _name.text = result.config!.endpointHost;
    }
  }

  Future<void> _pickFile() async {
    try {
      final picked = await FilePicker.pickFiles(withData: true, type: FileType.any);
      final file = picked == null || picked.files.isEmpty ? null : picked.files.first;
      final bytes = file?.bytes;
      if (bytes == null) return;
      _config.text = utf8.decode(bytes, allowMalformed: true);
      _revalidate();
    } on PlatformException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(e.message ?? e.code)));
    }
  }

  Future<void> _paste() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    final text = data?.text;
    if (text == null || text.trim().isEmpty) return;
    _config.text = text;
    _revalidate();
  }

  String? _problemText(ConfigProblem problem) {
    final s = StateScope.of(context).s;
    switch (problem) {
      case ConfigProblem.noSections:
        return s.errNoSections;
      case ConfigProblem.missingPrivateKey:
      case ConfigProblem.missingPublicKey:
        return s.errNoKeys;
      case ConfigProblem.missingEndpoint:
      case ConfigProblem.badEndpoint:
        return s.errNoEndpoint;
      case ConfigProblem.missingAddress:
        return s.errNoSections;
      case ConfigProblem.badKey:
        return s.errBadKey;
    }
  }

  void _save() {
    final config = _parsed?.config;
    if (config == null) return;
    final state = StateScope.of(context);
    final s = state.s;
    final profile = VpnProfile(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      name: _name.text.trim().isEmpty ? config.endpointHost : _name.text.trim(),
      config: _config.text.trim(),
      endpointHost: config.endpointHost,
      endpointPort: config.endpointPort,
      address: config.address,
      dns: config.dns,
    );
    state.addProfile(profile);
    Navigator.of(context).pop();
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(s.imported)));
  }

  @override
  Widget build(BuildContext context) {
    final state = StateScope.of(context);
    final s = state.s;
    final config = _parsed?.config;
    final problem = _parsed?.problem;

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: Container(
        decoration: const BoxDecoration(
          color: Palette.ink2,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
          border: Border(top: BorderSide(color: Palette.line)),
        ),
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 42,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Text(
                s.importTitle,
                style: const TextStyle(
                  fontFamily: 'Plex',
                  fontSize: 19,
                  fontWeight: FontWeight.w600,
                  color: Palette.text,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                s.importSub,
                style: TextStyle(
                  fontFamily: 'Plex',
                  fontSize: 12,
                  color: Palette.muted.withValues(alpha: 0.95),
                ),
              ),
              const SizedBox(height: 16),
              // The config is code: force LTR so the placeholder and the text are not
              // reordered by the surrounding RTL layout.
              Directionality(
                textDirection: TextDirection.ltr,
                child: TextField(
                controller: _config,
                onChanged: (_) => _revalidate(),
                minLines: 6,
                maxLines: 9,
                style: TextStyle(
                  fontFamily: 'Grotesk',
                  fontSize: 11.5,
                  height: 1.5,
                  color: config != null ? Palette.mint : Palette.text,
                ),
                cursorColor: Palette.mint,
                decoration: InputDecoration(
                  hintText: s.importHint,
                  hintMaxLines: 8,
                  hintStyle: TextStyle(
                    fontFamily: 'Grotesk',
                    fontSize: 11,
                    height: 1.5,
                    color: Palette.muted.withValues(alpha: 0.55),
                  ),
                  filled: true,
                  fillColor: Colors.white.withValues(alpha: 0.035),
                  contentPadding: const EdgeInsets.all(14),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(18),
                    borderSide: const BorderSide(color: Palette.line),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(18),
                    borderSide: BorderSide(
                      color: config != null
                          ? Palette.mint.withValues(alpha: 0.5)
                          : Palette.line,
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(18),
                    borderSide: BorderSide(color: Palette.mint.withValues(alpha: 0.7)),
                  ),
                ),
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  OutlinedButton.icon(
                    onPressed: _pickFile,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Palette.text,
                      side: const BorderSide(color: Palette.line),
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      textStyle: const TextStyle(
                        fontFamily: 'Plex',
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    icon: const Icon(Icons.folder_open_rounded, size: 17),
                    label: Text(s.fromFile),
                  ),
                  const SizedBox(width: 10),
                  OutlinedButton.icon(
                    onPressed: _paste,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Palette.text,
                      side: const BorderSide(color: Palette.line),
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      textStyle: const TextStyle(
                        fontFamily: 'Plex',
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    icon: const Icon(Icons.content_paste_rounded, size: 17),
                    label: Text(s.paste),
                  ),
                ],
              ),
              if (problem != null) ...[
                const SizedBox(height: 12),
                Row(
                  children: [
                    const Icon(Icons.error_outline_rounded, size: 16, color: Palette.rose),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _problemText(problem) ?? '',
                        style: const TextStyle(
                          fontFamily: 'Plex',
                          fontSize: 12,
                          color: Palette.rose,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
              if (config != null) ...[
                const SizedBox(height: 16),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(Icons.check_circle_rounded, size: 16, color: Palette.mint),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  config.endpoint,
                                  style: TextStyle(
                                    fontFamily: 'Grotesk',
                                    fontSize: 12,
                                    color: Palette.mint,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          TextField(
                            controller: _name,
                            style: const TextStyle(
                              fontFamily: 'Plex',
                              fontSize: 13.5,
                              color: Palette.text,
                            ),
                            cursorColor: Palette.mint,
                            decoration: InputDecoration(
                              labelText: s.serverName,
                              hintText: s.serverNameHint,
                              labelStyle: TextStyle(
                                fontFamily: 'Plex',
                                fontSize: 12.5,
                                color: Palette.muted.withValues(alpha: 0.9),
                              ),
                              filled: true,
                              fillColor: Colors.white.withValues(alpha: 0.035),
                              contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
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
                                borderSide: BorderSide(color: Palette.mint.withValues(alpha: 0.7)),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 14),
                    Column(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: QrImageView(
                            data: _config.text.trim(),
                            version: QrVersions.auto,
                            size: 96,
                            backgroundColor: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          s.qrTitle,
                          style: TextStyle(
                            fontFamily: 'Plex',
                            fontSize: 10.5,
                            color: Palette.muted.withValues(alpha: 0.9),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                FilledButton(
                  onPressed: _save,
                  style: FilledButton.styleFrom(
                    backgroundColor: Palette.mint,
                    foregroundColor: const Color(0xFF04120E),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    textStyle: const TextStyle(
                      fontFamily: 'Plex',
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  child: Text(s.saveServer),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
