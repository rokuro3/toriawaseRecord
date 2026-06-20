import 'dart:convert';
import 'dart:html' as html;

import '../observation_record_saver_base.dart';

ObservationRecordSaver createObservationRecordSaver() {
  return const _WebObservationRecordSaver();
}

class _WebObservationRecordSaver implements ObservationRecordSaver {
  const _WebObservationRecordSaver();

  @override
  Future<void> save({required String filename, required String content}) async {
    final uri = Uri.dataFromString(
      content,
      mimeType: 'text/plain',
      encoding: utf8,
    );

    final anchor = html.AnchorElement(href: uri.toString())
      ..download = filename
      ..style.display = 'none';

    html.document.body?.children.add(anchor);
    anchor.click();
    anchor.remove();
  }
}
