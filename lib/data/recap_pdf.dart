import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

/// The recap's picture on a page of its own, sized to it.
///
/// The recap is drawn once, as a widget, and the PDF carries that drawing
/// rather than setting the same text again: the two can never drift apart,
/// and it sidesteps shaping Devanagari in a PDF, which the writer does not
/// do.
Future<Uint8List> recapPdf(Uint8List png) async {
  final image = pw.MemoryImage(png);
  // A comfortable reading width; the height follows the picture.
  const width = 420.0;
  final pixels = (width: image.width ?? 1, height: image.height ?? 1);
  final height = width * pixels.height / pixels.width;
  final document = pw.Document();
  document.addPage(
    pw.Page(
      pageFormat: PdfPageFormat(width, height),
      build: (_) => pw.Image(image, fit: pw.BoxFit.fill),
    ),
  );
  return document.save();
}
