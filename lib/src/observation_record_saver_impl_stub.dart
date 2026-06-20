import '../observation_record_saver_base.dart';

ObservationRecordSaver createObservationRecordSaver() {
  return const _UnsupportedObservationRecordSaver();
}

class _UnsupportedObservationRecordSaver implements ObservationRecordSaver {
  const _UnsupportedObservationRecordSaver();

  @override
  Future<void> save({required String filename, required String content}) {
    throw UnsupportedError('Observation record saving is only supported on web.');
  }
}
