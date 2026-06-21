import 'package:flutter_test/flutter_test.dart';
import 'package:toriawase_record/main.dart';
import 'package:toriawase_record/observation_record_saver.dart';

void main() {
  testWidgets('observed species are shown after finishing observation', (
    WidgetTester tester,
  ) async {
    final FakeObservationRecordSaver saver = FakeObservationRecordSaver();

    await tester.pumpWidget(BirdObservationApp(recordSaver: saver));

    await tester.enterText(find.byKey(const Key('speciesInput')), 'スズメ');
    await tester.tap(find.text('追加'));
    await tester.pump();

    await tester.enterText(find.byKey(const Key('speciesInput')), 'ツバメ');
    await tester.tap(find.text('追加'));
    await tester.pump();

    await tester.tap(find.text('観察を終える'));
    await tester.pumpAndSettle();

    expect(find.text('観察した種一覧'), findsOneWidget);
    expect(find.text('スズメ'), findsWidgets);
    expect(find.text('ツバメ'), findsWidgets);

    await tester.tap(find.text('観察記録を保存'));
    await tester.pumpAndSettle();

    expect(saver.savedContents.single, contains('- スズメ'));
    expect(saver.savedContents.single, contains('- ツバメ'));
    expect(saver.savedFileNames.single, endsWith('.txt'));
  });

  testWidgets('invalid json shows an error message', (WidgetTester tester) async {
    await tester.pumpWidget(
      BirdObservationApp(recordSaver: FakeObservationRecordSaver()),
    );

    await tester.enterText(find.byKey(const Key('jsonInput')), '{"invalid":true}');
    await tester.tap(find.text('鳥一覧を読み込む'));
    await tester.pumpAndSettle();

    expect(
      find.text('文字列配列、または name を持つオブジェクト配列の JSON を入力してください。'),
      findsOneWidget,
    );
  });
}

class FakeObservationRecordSaver implements ObservationRecordSaver {
  final List<String> savedFileNames = <String>[];
  final List<String> savedContents = <String>[];

  @override
  Future<void> save({required String filename, required String content}) async {
    savedFileNames.add(filename);
    savedContents.add(content);
  }
}
