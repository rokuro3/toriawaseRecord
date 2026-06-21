abstract interface class ObservationRecordSaver {
  Future<void> save({required String filename, required String content});
}
