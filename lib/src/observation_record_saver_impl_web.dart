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
    final Uri dataUri = Uri.dataFromString(
      content,
      mimeType: 'text/plain',
      encoding: utf8,
    );

    final html.AnchorElement downloadAnchor =
        html.AnchorElement(href: dataUri.toString())
      ..download = filename
      ..style.display = 'none';

    html.document.body?.children.add(downloadAnchor);
    downloadAnchor.click();
    downloadAnchor.remove();
  }
}
