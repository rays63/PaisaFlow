import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../data/receipts.dart';
import '../l10n/l10n.dart';
import '../theme/tokens.dart';
import 'option_sheet.dart';
import 'pf.dart';

/// A row of receipt thumbnails. Tapping one opens it full-screen; with
/// [onChanged] there is an add button too, and a photo can be removed.
class ReceiptStrip extends StatefulWidget {
  const ReceiptStrip({
    super.key,
    required this.photos,
    this.onChanged,
    this.openCameraAtOnce = false,
  });

  /// File names in the receipts folder.
  final List<String> photos;

  /// Null makes the strip read-only (an entry's detail page).
  final ValueChanged<List<String>>? onChanged;

  /// Opens the camera the moment the form appears, for the "Scan a bill"
  /// shortcut: the point of it is not having to tap twice.
  final bool openCameraAtOnce;

  @override
  State<ReceiptStrip> createState() => _ReceiptStripState();
}

const _thumb = 78.0;

class _ReceiptStripState extends State<ReceiptStrip> {
  bool busy = false;

  @override
  void initState() {
    super.initState();
    if (widget.openCameraAtOnce && widget.onChanged != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _add(straightToCamera: true);
      });
    }
  }

  Future<void> _add({bool straightToCamera = false}) async {
    if (busy) return;
    final l = context.l10n;
    final source = straightToCamera
        ? ImageSource.camera
        : await showOptionSheet<ImageSource>(
            context,
            title: l.receiptAdd,
            selected: null,
            options: () => [
              SheetOption(
                ImageSource.camera,
                l.receiptCamera,
                LucideIcons.camera,
              ),
              SheetOption(
                ImageSource.gallery,
                l.receiptGallery,
                LucideIcons.image,
              ),
            ],
          );
    if (source == null || !mounted) return;
    setState(() => busy = true);
    try {
      // Receipts are read, not framed: a long edge of 2000 keeps the
      // writing sharp and the backup small.
      final picked = await ImagePicker().pickImage(
        source: source,
        maxWidth: 2000,
        maxHeight: 2000,
        imageQuality: 85,
      );
      if (picked == null) return;
      final name = await Receipts.add(await picked.readAsBytes());
      widget.onChanged?.call([...widget.photos, name]);
    } catch (problem) {
      if (mounted) showPfToast(context, l.receiptFailed('$problem'));
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> _open(int index) async {
    final removed = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (_) => ReceiptViewer(
          photos: widget.photos,
          initial: index,
          canRemove: widget.onChanged != null,
        ),
      ),
    );
    if (removed != true || !mounted) return;
    // The file itself goes when the entry is saved, not before: leaving
    // the form without saving must leave the entry as it was.
    widget.onChanged?.call([
      for (final (i, name) in widget.photos.indexed)
        if (i != index) name,
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.pf;
    final l = context.l10n;
    final editable = widget.onChanged != null;
    if (widget.photos.isEmpty && !editable) return const SizedBox.shrink();
    return SizedBox(
      height: _thumb,
      child: ListView(
        scrollDirection: Axis.horizontal,
        clipBehavior: Clip.none,
        children: [
          for (final (i, name) in widget.photos.indexed) ...[
            _Thumb(name: name, onTap: () => _open(i)),
            const SizedBox(width: 10),
          ],
          if (editable)
            Semantics(
              button: true,
              label: l.receiptAdd,
              child: InkWell(
                onTap: busy ? null : _add,
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  width: _thumb,
                  height: _thumb,
                  decoration: BoxDecoration(
                    color: c.card2,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: c.line),
                  ),
                  child: Icon(
                    busy ? LucideIcons.loader : LucideIcons.plus,
                    size: 22,
                    color: c.sub,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _Thumb extends StatelessWidget {
  const _Thumb({required this.name, required this.onTap});

  final String name;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.pf;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: SizedBox(
          width: _thumb,
          height: _thumb,
          child: ReceiptImage(name: name, fit: BoxFit.cover, color: c.card2),
        ),
      ),
    );
  }
}

/// One receipt from the folder. A photo that has gone missing (a restore
/// that didn't carry it, a file cleared away) shows as a quiet placeholder
/// rather than a red error box.
class ReceiptImage extends StatefulWidget {
  const ReceiptImage({
    super.key,
    required this.name,
    this.fit = BoxFit.contain,
    this.color,
  });

  final String name;
  final BoxFit fit;
  final Color? color;

  @override
  State<ReceiptImage> createState() => _ReceiptImageState();
}

class _ReceiptImageState extends State<ReceiptImage> {
  Future<File>? file;

  @override
  void initState() {
    super.initState();
    file = Receipts.fileOf(widget.name);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.pf;
    return FutureBuilder<File>(
      future: file,
      builder: (context, snapshot) {
        final found = snapshot.data;
        if (found == null || !found.existsSync()) {
          return ColoredBox(
            color: widget.color ?? c.card2,
            child: Icon(LucideIcons.imageOff, size: 20, color: c.mute),
          );
        }
        return Image.file(
          found,
          fit: widget.fit,
          errorBuilder: (_, _, _) => ColoredBox(
            color: widget.color ?? c.card2,
            child: Icon(LucideIcons.imageOff, size: 20, color: c.mute),
          ),
        );
      },
    );
  }
}

/// A receipt full-screen, pinch to zoom, swipe between them. Pops true
/// when the user asks for the one on screen to go.
class ReceiptViewer extends StatefulWidget {
  const ReceiptViewer({
    super.key,
    required this.photos,
    required this.initial,
    this.canRemove = false,
  });

  final List<String> photos;
  final int initial;
  final bool canRemove;

  @override
  State<ReceiptViewer> createState() => _ReceiptViewerState();
}

class _ReceiptViewerState extends State<ReceiptViewer> {
  late final controller = PageController(initialPage: widget.initial);
  late int page = widget.initial;

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          PageView.builder(
            controller: controller,
            itemCount: widget.photos.length,
            onPageChanged: (value) => setState(() => page = value),
            itemBuilder: (_, i) => InteractiveViewer(
              maxScale: 5,
              child: Center(child: ReceiptImage(name: widget.photos[i])),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
              child: Row(
                children: [
                  PfIconButton(
                    icon: LucideIcons.x,
                    tooltip: l.close,
                    background: Colors.white24,
                    foreground: Colors.white,
                    onPressed: () => Navigator.pop(context, false),
                  ),
                  const Spacer(),
                  if (widget.photos.length > 1)
                    PfBadge(
                      label: '${page + 1}/${widget.photos.length}',
                      background: Colors.white24,
                      foreground: Colors.white,
                      fontSize: 12,
                      pill: true,
                    ),
                  if (widget.canRemove) ...[
                    const SizedBox(width: 10),
                    PfIconButton(
                      icon: LucideIcons.trash2,
                      tooltip: l.receiptRemove,
                      background: Colors.white24,
                      foreground: Colors.white,
                      onPressed: () => Navigator.pop(context, true),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
