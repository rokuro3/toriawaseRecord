import 'observation_record_saver_base.dart';
import 'src/observation_record_saver_impl_stub.dart'
    if (dart.library.html) 'src/observation_record_saver_impl_web.dart' as impl;

export 'observation_record_saver_base.dart';

ObservationRecordSaver createObservationRecordSaver() {
  return impl.createObservationRecordSaver();
}
