import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import '../models/doc_item.dart';

/// A built-in example so a new user sees a finished analysis in seconds,
/// without picking a file or spending one of their free analyses. The analysis
/// is saved with the document (no AI call), and its dates are set relative to
/// today so the Home deadline card and reminders have something real to show.
abstract final class SampleDocument {
  static const name = 'Sample lease agreement.txt';

  static const text = '''RESIDENTIAL LEASE AGREEMENT (SAMPLE)

This is a built-in example so you can see what DocuMind does. It is not a real contract.

1. Rent. The tenant pays 1,200 USD per month, due on the 5th of each month.
2. Deposit. A security deposit of 2,400 USD is paid before move-in and returned within 30 days after the lease ends, minus any damage.
3. Late fee. Rent paid after the 5th carries a late fee of 60 USD.
4. Term. The lease runs for 12 months and renews automatically for another 12 months unless the tenant gives written notice at least 60 days before it ends.
5. Termination. The landlord may end the lease with 30 days notice for any reason.
6. Maintenance. The tenant is responsible for all repairs under 150 USD.
''';

  static String _day(int daysFromNow) {
    final d = DateTime.now().add(Duration(days: daysFromNow));
    return '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
  }

  static String analysisJson() => jsonEncode({
        'document_type': 'Residential lease',
        'summary':
            'A 12-month apartment lease at 1,200 USD a month with a 2,400 USD deposit. It renews automatically unless you give written notice 60 days before it ends, and the landlord can end it with only 30 days notice.',
        'review_level': 58,
        'key_details': [
          'Rent: 1,200 USD per month, due on the 5th',
          'Security deposit: 2,400 USD, returned within 30 days after the lease ends',
          'Term: 12 months, then renews for 12 more months automatically',
          'Tenant pays for repairs under 150 USD',
        ],
        'risks': [
          {
            'level': 'High',
            'title': 'Automatic renewal',
            'detail':
                'The lease renews for another year unless you give written notice at least 60 days before the end date.'
          },
          {
            'level': 'Medium',
            'title': 'Landlord can end the lease on 30 days notice',
            'detail':
                'The tenant has a fixed term but the landlord can leave early, which makes the arrangement uneven.'
          },
          {
            'level': 'Low',
            'title': 'Late fee',
            'detail': 'A 60 USD fee applies to rent paid after the 5th.'
          },
        ],
        'important_dates': [
          {
            'label': 'Rent due',
            'date': _day(5),
            'note': 'Due on the 5th of every month'
          },
          {
            'label': 'Last day to give notice and avoid renewal',
            'date': _day(21),
            'note': '60 days before the lease ends'
          },
          {'label': 'Lease ends', 'date': _day(81), 'note': ''},
        ],
        'amounts': [
          {'label': 'Monthly rent', 'value': '1,200 USD'},
          {'label': 'Security deposit', 'value': '2,400 USD'},
          {'label': 'Late fee', 'value': '60 USD'},
        ],
        'action_items': [
          'Decide before the notice date whether to renew',
          'Put the rent due date in your calendar',
          'Ask the landlord to shorten the 30-day termination notice or make it fair for both sides',
        ],
        'suggested_questions': [
          'What happens if I want to leave early?',
          'When is the last day to cancel the renewal?',
          'What costs am I responsible for?',
        ],
        'confidence_notes':
            'This is a built-in sample, not a real contract. Your own documents are analyzed from their actual text.',
      });

  /// Writes the sample file into the app's documents folder and returns it as
  /// an already analyzed document.
  static Future<DocItem> create() async {
    final dir = await getApplicationDocumentsDirectory();
    final folder = Directory('${dir.path}/documents');
    if (!await folder.exists()) await folder.create(recursive: true);
    final path = '${folder.path}/sample_lease_agreement.txt';
    await File(path).writeAsString(text, flush: true);
    return DocItem(name, 'TXT', '1 KB', 'Just now', 'Analyzed',
        path: path, analysisJson: analysisJson());
  }
}
