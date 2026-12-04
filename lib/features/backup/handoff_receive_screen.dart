import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../data/handoff.dart';
import '../../l10n/l10n.dart';
import '../../theme/tokens.dart';
import '../../widgets/pf.dart';
import 'restore_screen.dart';

enum _Stage { scanning, downloading, failed }

/// The new phone: scans the old one's code, pulls the sealed file over the
/// local Wi-Fi, and hands it to the ordinary restore flow — preview,
/// merge or replace, the lot.
class HandoffReceiveScreen extends StatefulWidget {
  const HandoffReceiveScreen({super.key});

  @override
  State<HandoffReceiveScreen> createState() => _HandoffReceiveScreenState();
}

class _HandoffReceiveScreenState extends State<HandoffReceiveScreen> {
  final controller = MobileScannerController(
    detectionSpeed: DetectionSpeed.noDuplicates,
    formats: const [BarcodeFormat.qrCode],
  );
  _Stage stage = _Stage.scanning;
  HandoffProblem? problem;

  /// One scan at a time: the camera keeps firing while we download.
  bool busy = false;

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  Future<void> _onScan(BarcodeCapture capture) async {
    if (busy) return;
    final raw = capture.barcodes
        .map((b) => b.rawValue)
        .whereType<String>()
        .firstOrNull;
    if (raw == null) return;
    final ticket = HandoffTicket.parse(raw);
    if (ticket == null) {
      setState(() {
        problem = HandoffProblem.notAHandoff;
        stage = _Stage.failed;
      });
      return;
    }
    busy = true;
    setState(() => stage = _Stage.downloading);
    await controller.stop();
    Uint8List bytes;
    try {
      bytes = await fetchHandoff(ticket);
    } on HandoffException catch (e) {
      if (!mounted) return;
      busy = false;
      setState(() {
        problem = e.problem;
        stage = _Stage.failed;
      });
      return;
    }
    if (!mounted) return;
    // From here it is an ordinary restore: nothing changes until the user
    // has seen what's inside and chosen merge or replace.
    await Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => RestoreScreen(
          bytes: bytes,
          fileName: 'Paisa Flow',
          password: ticket.key,
        ),
      ),
    );
  }

  Future<void> _again() async {
    busy = false;
    setState(() {
      problem = null;
      stage = _Stage.scanning;
    });
    await controller.start();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.pf;
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: pagePadding,
          children: [
            PfHeader(title: l.moveReceive, close: true),
            const SizedBox(height: 10),
            if (stage == _Stage.failed)
              PfEmptyCard(
                icon: LucideIcons.scanLine,
                title: switch (problem) {
                  HandoffProblem.notAHandoff => l.moveNotAHandoffTitle,
                  HandoffProblem.refused => l.moveRefusedTitle,
                  _ => l.moveUnreachableTitle,
                },
                body: switch (problem) {
                  HandoffProblem.notAHandoff => l.moveNotAHandoffBody,
                  HandoffProblem.refused => l.moveRefusedBody,
                  _ => l.moveUnreachableBody,
                },
                actionLabel: l.moveTryAgain,
                onAction: _again,
              )
            else ...[
              Text(l.moveReceiveTitle, style: pfText(20, weight: w900)),
              const SizedBox(height: 6),
              Text(
                l.moveReceiveBody,
                style: pfText(14, weight: w700, color: c.sub, height: 1.45),
              ),
              const SizedBox(height: 16),
              ClipRRect(
                borderRadius: BorderRadius.circular(24),
                child: AspectRatio(
                  aspectRatio: 1,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      MobileScanner(
                        controller: controller,
                        onDetect: _onScan,
                        errorBuilder: (_, _) => Container(
                          color: c.card2,
                          alignment: Alignment.center,
                          padding: const EdgeInsets.all(24),
                          child: Text(
                            l.moveCameraNeeded,
                            textAlign: TextAlign.center,
                            style: pfText(14, weight: w700, color: c.sub),
                          ),
                        ),
                      ),
                      if (stage == _Stage.downloading)
                        Container(
                          color: Colors.black54,
                          alignment: Alignment.center,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const CircularProgressIndicator(
                                color: Colors.white,
                              ),
                              const SizedBox(height: 16),
                              Text(
                                l.moveReceiveDownloading,
                                style: pfText(
                                  15,
                                  weight: w800,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ],
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }
}
