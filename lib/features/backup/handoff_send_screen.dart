import 'dart:async';

import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../core/app_info.dart';
import '../../data/app_store.dart';
import '../../data/backup.dart';
import '../../data/handoff.dart';
import '../../data/receipts.dart';
import '../../l10n/l10n.dart';
import '../../theme/tokens.dart';
import '../../widgets/pf.dart';

enum _Stage { packing, waiting, sent, noNetwork, error }

/// The old phone: packs everything up, serves it on the local Wi-Fi, and
/// shows the code the new phone scans.
class HandoffSendScreen extends StatefulWidget {
  const HandoffSendScreen({super.key});

  @override
  State<HandoffSendScreen> createState() => _HandoffSendScreenState();
}

class _HandoffSendScreenState extends State<HandoffSendScreen> {
  _Stage stage = _Stage.packing;
  HandoffSender? sender;
  String? failure;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _start());
  }

  @override
  void dispose() {
    // The server lives exactly as long as this screen does.
    unawaited(sender?.stop());
    super.dispose();
  }

  Future<void> _start() async {
    final store = AppScope.read(context);
    try {
      // Sealed with a key invented for this one transfer, which travels
      // only in the QR on this screen.
      final key = handoffKey();
      final sealed = await BackupCodec.encode(
        {
          ...store.snapshot(),
          'receipts': await Receipts.readAll(store.claimedPhotos),
        },
        password: key,
        appVersion: appVersion,
      );
      final started = await HandoffSender.start(sealed: sealed, key: key);
      if (!mounted) {
        await started.stop();
        return;
      }
      setState(() {
        sender = started;
        stage = _Stage.waiting;
      });
      await started.delivered;
      if (!mounted) return;
      await store.recordBackup();
      if (!mounted) return;
      setState(() => stage = _Stage.sent);
    } on HandoffException catch (e) {
      if (!mounted) return;
      setState(
        () => stage = e.problem == HandoffProblem.noNetwork
            ? _Stage.noNetwork
            : _Stage.error,
      );
    } catch (e) {
      if (!mounted) return;
      setState(() {
        failure = '$e';
        stage = _Stage.error;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: pagePadding,
          children: [
            PfHeader(title: l.moveSend, close: true),
            const SizedBox(height: 16),
            ...switch (stage) {
              _Stage.packing => [_Busy(label: l.moveSendPreparing)],
              _Stage.waiting => _waiting(context),
              _Stage.sent => _sent(context),
              _Stage.noNetwork => [
                PfEmptyCard(
                  icon: LucideIcons.wifiOff,
                  title: l.moveNoNetworkTitle,
                  body: l.moveNoNetworkBody,
                ),
              ],
              _Stage.error => [PfErrorBanner(failure ?? l.moveUnreachableBody)],
            },
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  List<Widget> _waiting(BuildContext context) {
    final l = context.l10n;
    final c = context.pf;
    final ticket = sender!.ticket;
    return [
      Text(
        l.moveSendTitle,
        style: pfText(20, weight: w900),
        textAlign: TextAlign.center,
      ),
      const SizedBox(height: 6),
      Text(
        l.moveSendSameWifi,
        style: pfText(13.5, weight: w700, color: c.sub),
        textAlign: TextAlign.center,
      ),
      const SizedBox(height: 18),
      Center(
        child: Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            // The code is read by a camera, so it stays black on white
            // whatever theme the phone is in.
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
          ),
          child: QrImageView(
            data: ticket.code,
            size: 240,
            version: QrVersions.auto,
            backgroundColor: Colors.white,
            eyeStyle: const QrEyeStyle(
              eyeShape: QrEyeShape.square,
              color: Colors.black,
            ),
            dataModuleStyle: const QrDataModuleStyle(
              dataModuleShape: QrDataModuleShape.square,
              color: Colors.black,
            ),
          ),
        ),
      ),
      const SizedBox(height: 18),
      PfCard(
        padding: const EdgeInsets.all(18),
        child: Column(
          children: [
            Row(
              children: [
                SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.2,
                    color: c.cashIn,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    l.moveSendWaiting,
                    style: pfText(15, weight: w800),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            const PfDivider(),
            const SizedBox(height: 12),
            Row(
              children: [
                Text(
                  l.moveSendAddress,
                  style: pfText(13, weight: w700, color: c.sub),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    '${ticket.host}:${ticket.port}',
                    textAlign: TextAlign.end,
                    style: pfText(13, weight: w800),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Align(
              alignment: Alignment.centerRight,
              child: Text(
                l.moveSendSize(byteSize(sender!.size)),
                style: pfText(13, weight: w700, color: c.sub),
              ),
            ),
          ],
        ),
      ),
    ];
  }

  List<Widget> _sent(BuildContext context) {
    final l = context.l10n;
    return [
      PfEmptyCard(
        icon: LucideIcons.circleCheckBig,
        title: l.moveSendDone,
        body: l.moveSendDoneBody,
        actionLabel: l.done,
        onAction: () => Navigator.pop(context),
      ),
    ];
  }
}

class _Busy extends StatelessWidget {
  const _Busy({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final c = context.pf;
    return PfCard(
      padding: const EdgeInsets.all(28),
      child: Column(
        children: [
          CircularProgressIndicator(color: c.cashIn),
          const SizedBox(height: 18),
          Text(
            label,
            style: pfText(15, weight: w800, color: c.sub),
          ),
        ],
      ),
    );
  }
}
