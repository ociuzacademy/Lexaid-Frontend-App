import 'package:flutter_test/flutter_test.dart';
import 'package:online_complaint_registration/core/ui/status_chip.dart';
import 'package:online_complaint_registration/features/grievance/presentation/widgets/complaint_status_chip.dart';

void main() {
  test('maps backend status text to a colour tone', () {
    expect(ComplaintStatusChip.toneFor('Pending'), StatusTone.warning);
    expect(ComplaintStatusChip.toneFor('In Progress'), StatusTone.info);
    expect(ComplaintStatusChip.toneFor('Resolved'), StatusTone.success);
    expect(ComplaintStatusChip.toneFor('Rejected'), StatusTone.danger);
    expect(ComplaintStatusChip.toneFor('Something new'), StatusTone.neutral);
    expect(ComplaintStatusChip.toneFor(null), StatusTone.neutral);
  });
}
