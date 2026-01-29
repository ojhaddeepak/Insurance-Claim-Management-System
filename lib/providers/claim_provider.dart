import 'package:flutter/foundation.dart';
import 'package:insurance_claim_management_system/models/claim_model.dart';
import 'package:collection/collection.dart'; // For firstWhereOrNull if needed, but standard iterable has firstWhere

class ClaimProvider with ChangeNotifier {
  final List<Claim> _claims = [];

  List<Claim> get claims => _claims;

  void addClaim({
    required String patientName,
    required String patientId,
    required String insuranceProvider,
  }) {
    final newClaim = Claim.create(
      patientName: patientName,
      patientId: patientId,
      insuranceProvider: insuranceProvider,
    );
    _claims.add(newClaim);
    notifyListeners();
  }

  // --- Financial Additions ---
  
  void addBill(String claimId, Bill bill) {
    final claim = getClaimById(claimId);
    if (claim != null && claim.status == ClaimStatus.draft) {
      claim.bills.add(bill);
      notifyListeners();
    }
  }

  void addAdvance(String claimId, Advance advance) {
    final claim = getClaimById(claimId);
    if (claim != null) {
       // Advances can be added anytime? Let's say yes for now, or maybe not in Rejected/Settled.
       if (claim.status != ClaimStatus.rejected && claim.status != ClaimStatus.settled) {
          claim.advances.add(advance);
          notifyListeners();
       }
    }
  }

  void addSettlement(String claimId, Settlement settlement) {
    final claim = getClaimById(claimId);
    if (claim != null) {
       if (claim.status == ClaimStatus.submitted || claim.status == ClaimStatus.partiallySettled) {
          claim.settlements.add(settlement);
          
          // Auto-calculate status logic
          if (claim.pendingAmount <= 0) {
             claim.status = ClaimStatus.settled;
          } else {
             claim.status = ClaimStatus.partiallySettled;
          }
          notifyListeners();
       }
    }
  }

  // --- Status Logic ---

  void updateStatus(String claimId, ClaimStatus newStatus) {
    final claim = getClaimById(claimId);
    if (claim != null) {
      
      // Draft -> Submitted
      if (claim.status == ClaimStatus.draft && newStatus == ClaimStatus.submitted) {
        if (claim.bills.isNotEmpty) {
           claim.status = newStatus;
           notifyListeners();
        }
      }
      
      // Submitted -> Rejected
      else if (claim.status == ClaimStatus.submitted && newStatus == ClaimStatus.rejected) {
          claim.status = newStatus;
          notifyListeners();
      }
      
      // Force status update if needed (e.g. manual override)
      else {
         // Allow if valid generic transition logic holds, or just simple override for now
         // For safe demo:
         claim.status = newStatus;
         notifyListeners();
      }
    }
  }

  Claim? getClaimById(String id) {
    try {
      return _claims.firstWhere((c) => c.id == id);
    } catch (e) {
      return null;
    }
  }
}
