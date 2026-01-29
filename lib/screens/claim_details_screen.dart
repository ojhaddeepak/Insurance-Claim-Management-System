import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:insurance_claim_management_system/providers/claim_provider.dart';
import 'package:insurance_claim_management_system/models/claim_model.dart';

class ClaimDetailsScreen extends StatefulWidget {
  const ClaimDetailsScreen({super.key});

  @override
  State<ClaimDetailsScreen> createState() => _ClaimDetailsScreenState();
}

class _ClaimDetailsScreenState extends State<ClaimDetailsScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _showAddDialog(BuildContext context, String type, Function(String, double, DateTime) onSave) {
    final descController = TextEditingController();
    final amountController = TextEditingController();
    
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('Add $type'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: descController,
                decoration: const InputDecoration(labelText: 'Description'),
              ),
              TextField(
                controller: amountController,
                decoration: const InputDecoration(labelText: 'Amount'),
                keyboardType: TextInputType.number,
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () {
                final desc = descController.text;
                final amount = double.tryParse(amountController.text) ?? 0.0;
                if (desc.isNotEmpty && amount > 0) {
                  onSave(desc, amount, DateTime.now());
                  Navigator.pop(context);
                }
              },
              child: const Text('Add'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final claimId = ModalRoute.of(context)!.settings.arguments as String;

    return Consumer<ClaimProvider>(
      builder: (context, provider, child) {
        final claim = provider.getClaimById(claimId);
        
        if (claim == null) {
          return Scaffold(appBar: AppBar(), body: const Center(child: Text('Claim not found')));
        }

        return Scaffold(
          appBar: AppBar(
             title: Text(claim.patientName),
             bottom: TabBar(
               controller: _tabController,
               tabs: const [
                 Tab(text: 'Bills'),
                 Tab(text: 'Advances'),
                 Tab(text: 'Settlements'),
               ],
             ),
          ),
          body: Column(
            children: [
              // Summary Section
              Container(
                padding: const EdgeInsets.all(16),
                color: Colors.grey.shade100,
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Status: ${claim.status.toString().split('.').last.toUpperCase()}', 
                             style: const TextStyle(fontWeight: FontWeight.bold)),
                        Text('Date: ${DateFormat('yyyy-MM-dd').format(claim.dateCreated)}'),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _SummaryItem(
                           label: 'Total Bill', 
                           value: claim.totalBillAmount, 
                           color: Colors.blue,
                           icon: Icons.receipt_long,
                        ),
                        _SummaryItem(
                           label: 'Paid', 
                           value: claim.totalAdvanceAmount + claim.totalSettledAmount, 
                           color: Colors.green,
                           icon: Icons.check_circle_outline,
                        ),
                        _SummaryItem(
                           label: 'Pending', 
                           value: claim.pendingAmount, 
                           color: Colors.orange,
                           icon: Icons.pending_actions,
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    _ActionButtons(claim: claim, provider: provider),
                  ],
                ),
              ),
              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  children: [
                    _FinancialList(
                      items: claim.bills, 
                      onAdd: () => _showAddDialog(context, 'Bill', (d, a, dt) {
                         provider.addBill(claim.id, Bill.create(description: d, amount: a, date: dt));
                      }),
                      isEditable: claim.status == ClaimStatus.draft,
                    ),
                    _FinancialList(
                      items: claim.advances,
                      onAdd: () => _showAddDialog(context, 'Advance', (d, a, dt) {
                         provider.addAdvance(claim.id, Advance.create(description: d, amount: a, date: dt));
                      }),
                      isEditable: claim.status != ClaimStatus.rejected && claim.status != ClaimStatus.settled, 
                    ),
                    _FinancialList(
                      items: claim.settlements,
                      onAdd: () => _showAddDialog(context, 'Settlement', (d, a, dt) {
                         provider.addSettlement(claim.id, Settlement.create(description: d, amount: a, date: dt));
                      }),
                      isEditable: claim.status == ClaimStatus.submitted || claim.status == ClaimStatus.partiallySettled,
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _SummaryItem extends StatelessWidget {
  final String label;
  final double value;
  final Color color;
  final IconData icon;

  const _SummaryItem({
    required this.label, 
    required this.value, 
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: Colors.grey.shade200),
      ),
      child: Container(
        width: 100,
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Icon(icon, color: color, size: 28),
            const SizedBox(height: 8),
            Text(label, style: TextStyle(fontSize: 12, color: Colors.grey[600]), textAlign: TextAlign.center),
            const SizedBox(height: 4),
            Text(
              '\$${value.toStringAsFixed(0)}', 
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: color),
            ),
          ],
        ),
      ),
    );
  }
}

class _ActionButtons extends StatelessWidget {
  final Claim claim;
  final ClaimProvider provider;

  const _ActionButtons({required this.claim, required this.provider});

  @override
  Widget build(BuildContext context) {
    if (claim.status == ClaimStatus.draft) {
       return ElevatedButton(
         onPressed: claim.bills.isNotEmpty 
           ? () => provider.updateStatus(claim.id, ClaimStatus.submitted)
           : null, 
         child: const Text('Submit Claim'),
       );
    } else if (claim.status == ClaimStatus.submitted) {
       return Row(
         mainAxisAlignment: MainAxisAlignment.center,
         children: [
           OutlinedButton(
             onPressed: () => provider.updateStatus(claim.id, ClaimStatus.rejected),
             child: const Text('Reject', style: TextStyle(color: Colors.red)),
           ),
           const SizedBox(width: 10),
           // Settle happens by adding settlement records which auto-updates status to Partially Settled or Settled
         ],
       );
    }
    return const SizedBox.shrink();
  }
}

class _FinancialList extends StatelessWidget {
  final List<FinancialRecord> items;
  final VoidCallback onAdd;
  final bool isEditable;

  const _FinancialList({required this.items, required this.onAdd, required this.isEditable});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: isEditable ? FloatingActionButton(
        onPressed: onAdd,
        mini: true,
        child: const Icon(Icons.add),
      ) : null,
      body: ListView.builder(
        itemCount: items.length,
        itemBuilder: (context, index) {
          final item = items[index];
          return ListTile(
            title: Text(item.description),
            subtitle: Text(DateFormat('yyyy-MM-dd').format(item.date)),
            trailing: Text('\$${item.amount.toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.bold)),
          );
        },
      ),
    );
  }
}
