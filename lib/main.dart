import 'dart:collection';
import 'dart:convert';

import 'package:flutter/material.dart';

import 'observation_record_saver.dart';

const Map<String, List<String>> _birdPresets = {
  '身近な鳥': <String>['スズメ', 'ツバメ', 'メジロ', 'ヒヨドリ', 'カワセミ'],
  '水辺の鳥': <String>['カルガモ', 'アオサギ', 'コサギ', 'カイツブリ', 'オオバン'],
};

void main() {
  runApp(BirdObservationApp(recordSaver: createObservationRecordSaver()));
}

class BirdObservationApp extends StatelessWidget {
  const BirdObservationApp({super.key, required this.recordSaver});

  final ObservationRecordSaver recordSaver;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '鳥合わせレコード',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.green),
      ),
      home: BirdObservationPage(recordSaver: recordSaver),
    );
  }
}

class BirdObservationPage extends StatefulWidget {
  const BirdObservationPage({super.key, required this.recordSaver});

  final ObservationRecordSaver recordSaver;

  @override
  State<BirdObservationPage> createState() => _BirdObservationPageState();
}

class _BirdObservationPageState extends State<BirdObservationPage> {
  late final TextEditingController _jsonController;
  final TextEditingController _speciesController = TextEditingController();
  final List<String> _observedSpecies = <String>[];

  late String _selectedPreset;
  List<String> _availableSpecies = <String>[];
  String? _selectedSpecies;
  String? _jsonError;
  String? _statusMessage;
  bool _observationFinished = false;

  @override
  void initState() {
    super.initState();
    _selectedPreset = _birdPresets.keys.first;
    _jsonController = TextEditingController(
      text: _presetJson(_birdPresets[_selectedPreset]!),
    );
    _loadBirdList();
  }

  @override
  void dispose() {
    _jsonController.dispose();
    _speciesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('鳥合わせレコード')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text(
              '鳥一覧を読み込み、観察した種名を記録できます。',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 16),
            _buildBirdListSection(),
            const SizedBox(height: 24),
            _buildObservationSection(),
            const SizedBox(height: 24),
            if (_observedSpecies.isNotEmpty) _buildObservedSpeciesSection(),
            if (_observationFinished) ...<Widget>[
              const SizedBox(height: 24),
              _buildCompletedObservationSection(),
            ],
            if (_statusMessage != null) ...<Widget>[
              const SizedBox(height: 16),
              Text(
                _statusMessage!,
                style: TextStyle(color: Theme.of(context).colorScheme.primary),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildBirdListSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text(
              '1. 鳥一覧(JSON)を入力または選択',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              key: const Key('presetDropdown'),
              value: _selectedPreset,
              decoration: const InputDecoration(
                labelText: 'プリセット',
                border: OutlineInputBorder(),
              ),
              items: _birdPresets.keys
                  .map(
                    (String preset) => DropdownMenuItem<String>(
                      value: preset,
                      child: Text(preset),
                    ),
                  )
                  .toList(),
              onChanged: (String? value) {
                if (value == null) {
                  return;
                }
                setState(() {
                  _selectedPreset = value;
                  _jsonController.text = _presetJson(_birdPresets[value]!);
                });
                _loadBirdList();
              },
            ),
            const SizedBox(height: 12),
            TextField(
              key: const Key('jsonInput'),
              controller: _jsonController,
              minLines: 4,
              maxLines: 8,
              decoration: InputDecoration(
                labelText: '鳥一覧(JSON)',
                border: const OutlineInputBorder(),
                errorText: _jsonError,
              ),
            ),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: _loadBirdList,
              child: const Text('鳥一覧を読み込む'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildObservationSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text(
              '2. 種名を入力して観察記録に追加',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            if (_availableSpecies.isNotEmpty) ...<Widget>[
              DropdownButtonFormField<String>(
                key: const Key('speciesDropdown'),
                value: _selectedSpecies,
                decoration: const InputDecoration(
                  labelText: '鳥一覧から選択',
                  border: OutlineInputBorder(),
                ),
                items: _availableSpecies
                    .map(
                      (String species) => DropdownMenuItem<String>(
                        value: species,
                        child: Text(species),
                      ),
                    )
                    .toList(),
                onChanged: (String? value) {
                  if (value == null) {
                    return;
                  }
                  setState(() {
                    _selectedSpecies = value;
                    _speciesController.text = value;
                  });
                },
              ),
              const SizedBox(height: 12),
            ],
            TextField(
              key: const Key('speciesInput'),
              controller: _speciesController,
              decoration: const InputDecoration(
                labelText: '種名',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: <Widget>[
                FilledButton(
                  onPressed: _addSpecies,
                  child: const Text('追加'),
                ),
                OutlinedButton(
                  onPressed: _observedSpecies.isEmpty ? null : _finishObservation,
                  child: const Text('観察を終える'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildObservedSpeciesSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text(
              '観察中の種一覧',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _observedSpecies
                  .map((String species) => Chip(label: Text(species)))
                  .toList(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCompletedObservationSection() {
    return Card(
      color: Theme.of(context).colorScheme.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text(
              '観察した種一覧',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            ..._observedSpecies.map(
              (String species) => ListTile(
                dense: true,
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.check_circle_outline),
                title: Text(species),
              ),
            ),
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: _saveObservationRecord,
              icon: const Icon(Icons.download),
              label: const Text('観察記録を保存'),
            ),
          ],
        ),
      ),
    );
  }

  void _loadBirdList() {
    try {
      final List<String> species = _parseSpeciesJson(_jsonController.text);
      setState(() {
        _availableSpecies = species;
        _selectedSpecies = species.isEmpty ? null : species.first;
        _speciesController.text = _nextSpeciesInputText();
        _jsonError = null;
        _statusMessage = '${species.length}件の鳥一覧を読み込みました。';
      });
    } on FormatException {
      setState(() {
        _availableSpecies = <String>[];
        _selectedSpecies = null;
        _jsonError =
            '文字列配列、または name を持つオブジェクト配列の JSON を入力してください。';
        _statusMessage = null;
      });
    }
  }

  List<String> _parseSpeciesJson(String source) {
    final dynamic decoded = jsonDecode(source);
    if (decoded is! List<dynamic>) {
      throw const FormatException('JSON list expected');
    }

    final LinkedHashSet<String> species = LinkedHashSet<String>();
    for (final dynamic item in decoded) {
      if (item is String && item.trim().isNotEmpty) {
        species.add(item.trim());
        continue;
      }
      if (item is Map<String, dynamic>) {
        final dynamic name = item['name'];
        if (name is String && name.trim().isNotEmpty) {
          species.add(name.trim());
          continue;
        }
      }
      throw const FormatException('Unsupported JSON item');
    }

    return species.toList();
  }

  String _nextSpeciesInputText() {
    final String currentText = _speciesController.text.trim();
    if (currentText.isNotEmpty || _selectedSpecies == null) {
      return _speciesController.text;
    }
    return _selectedSpecies!;
  }

  String _presetJson(List<String> species) {
    return jsonEncode(species);
  }

  void _addSpecies() {
    final String species = _speciesController.text.trim();
    if (species.isEmpty) {
      _showSnackBar('種名を入力してください。');
      return;
    }
    if (_observedSpecies.contains(species)) {
      _showSnackBar('同じ種名はすでに追加されています。');
      return;
    }

    setState(() {
      _observedSpecies.add(species);
      _speciesController.clear();
      _observationFinished = false;
      _statusMessage = null;
    });
  }

  void _finishObservation() {
    setState(() {
      _observationFinished = true;
      _statusMessage = '${_observedSpecies.length}種の観察を終了しました。';
    });
  }

  Future<void> _saveObservationRecord() async {
    final DateTime now = DateTime.now();
    final String filename = 'observation_${_buildTimestamp(now)}.txt';
    final String content = _buildObservationRecord(now);

    try {
      await widget.recordSaver.save(filename: filename, content: content);
      if (!mounted) {
        return;
      }

      setState(() {
        _statusMessage = '観察記録をテキストファイルとして保存しました。';
      });
    } on UnsupportedError {
      if (!mounted) {
        return;
      }

      setState(() {
        _statusMessage = 'この環境ではテキストファイル保存を利用できません。';
      });
    }
  }

  String _buildObservationRecord(DateTime observedAt) {
    final List<String> lines = <String>[
      '観察日時: ${observedAt.toIso8601String()}',
      '観察種数: ${_observedSpecies.length}',
      '観察種一覧:',
      ..._observedSpecies.map((String species) => '- $species'),
    ];
    return lines.join('\n');
  }

  String _buildTimestamp(DateTime value) {
    return '${value.year}${_twoDigits(value.month)}${_twoDigits(value.day)}_'
        '${_twoDigits(value.hour)}${_twoDigits(value.minute)}${_twoDigits(value.second)}';
  }

  String _twoDigits(int value) {
    return value.toString().padLeft(2, '0');
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }
}
