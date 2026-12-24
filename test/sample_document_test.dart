import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:documind_ai/models/attention.dart';
import 'package:documind_ai/models/doc_item.dart';
import 'package:documind_ai/services/sample_document.dart';

void main() {
  test('the sample analysis is valid and has the fields the screens read', () {
    final data = jsonDecode(SampleDocument.analysisJson()) as Map<String, dynamic>;
    for (final key in [
      'document_type',
      'summary',
      'review_level',
      'key_details',
      'risks',
      'important_dates',
      'amounts',
      'action_items',
      'suggested_questions',
    ]) {
      expect(data.containsKey(key), isTrue, reason: key);
    }
  });

  test('the sample gives the Home hero an upcoming deadline and a high risk', () {
    final doc = DocItem(SampleDocument.name, 'TXT', '1 KB', 'Just now',
        'Analyzed',
        path: '/tmp/sample.txt', analysisJson: SampleDocument.analysisJson());
    final items = collectAttention([doc], DateTime.now());
    expect(items.any((i) => i.when != null), isTrue);
    expect(items.any((i) => i.kind == AttentionKind.highRisk), isTrue);
    expect(highRiskCount(doc), 1);
  });
}
