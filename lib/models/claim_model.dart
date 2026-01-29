import 'package:uuid/uuid.dart';

enum ClaimStatus { draft, submitted, rejected, partiallySettled, settled }

class FinancialRecord {
  final String id;
  final String description;
  final double amount;
  final DateTime date;

  FinancialRecord({
    required this.id,
    required this.description,
    required this.amount,
    required this.date,
  });

  factory FinancialRecord.create({required String description, required double amount, required DateTime date}) {
    return FinancialRecord(
      id: const Uuid().v4(),
      description: description,
      amount: amount,
      date: date,
    );
  }
}

// Alias for clarity, though they are structurally same for now
typedef Bill = FinancialRecord;
typedef Advance = FinancialRecord;
typedef Settlement = FinancialRecord;

class Claim {
  final String id;
  final String patientName;
  final String patientId;
  final String insuranceProvider;
  ClaimStatus status;
  
  List<Bill> bills;
  List<Advance> advances;
  List<Settlement> settlements;
  
  final DateTime dateCreated;

  Claim({
    required this.id,
    required this.patientName,
    required this.patientId,
    required this.insuranceProvider,
    this.status = ClaimStatus.draft,
    List<Bill>? bills,
    List<Advance>? advances,
    List<Settlement>? settlements,
    required this.dateCreated,
  }) : 
    bills = bills ?? [],
    advances = advances ?? [],
    settlements = settlements ?? [];

  double get totalBillAmount => bills.fold(0, (sum, item) => sum + item.amount);
  double get totalAdvanceAmount => advances.fold(0, (sum, item) => sum + item.amount);
  double get totalSettledAmount => settlements.fold(0, (sum, item) => sum + item.amount);
  
  double get pendingAmount => totalBillAmount - totalAdvanceAmount - totalSettledAmount;

  factory Claim.create({
    required String patientName,
    required String patientId,
    required String insuranceProvider,
  }) {
    return Claim(
      id: const Uuid().v4(),
      patientName: patientName,
      patientId: patientId,
      insuranceProvider: insuranceProvider,
      dateCreated: DateTime.now(),
    );
  }
}
