import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:insurance_claim_management_system/providers/claim_provider.dart';
import 'package:insurance_claim_management_system/models/claim_model.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  Color _getStatusColor(ClaimStatus status) {
    switch (status) {
      case ClaimStatus.draft:
        return Colors.grey;
      case ClaimStatus.submitted:
        return Colors.blue;
      case ClaimStatus.partiallySettled:
        return Colors.green;
      case ClaimStatus.rejected:
        return Colors.red;
      case ClaimStatus.settled:
        return Colors.teal;
    }
  }

  String _formatStatus(ClaimStatus status) {
    return status.toString().split('.').last.toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Claims Dashboard'),
        actions: [
          IconButton(
             onPressed: () {
               // Placeholder for any other action
             }, 
             icon: const Icon(Icons.refresh)
          )
        ],
      ),
      body: Consumer<ClaimProvider>(
        builder: (context, claimProvider, child) {
          final claims = claimProvider.claims;
          if (claims.isEmpty) {
             return const Center(child: Text('No claims found. Create one!'));
          }
          return ListView.builder(
            itemCount: claims.length,
            itemBuilder: (context, index) {
              final claim = claims[index];
              return Card(
                child: InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: () {
                    Navigator.pushNamed(
                      context, 
                      '/claim_details',
                      arguments: claim.id,
                    );
                  },
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                CircleAvatar(
                                  backgroundColor: Theme.of(context).colorScheme.primary.withOpacity(0.1),
                                  child: Icon(Icons.person, color: Theme.of(context).colorScheme.primary),
                                ),
                                const SizedBox(width: 12),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      claim.patientName, 
                                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                                    ),
                                    Text(
                                      DateFormat('MMM d, yyyy').format(claim.dateCreated),
                                      style: TextStyle(color: Colors.grey[600], fontSize: 12),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                              decoration: BoxDecoration(
                                color: _getStatusColor(claim.status).withOpacity(0.1),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(color: _getStatusColor(claim.status).withOpacity(0.5)),
                              ),
                              child: Text(
                                _formatStatus(claim.status),
                                style: TextStyle(
                                  color: _getStatusColor(claim.status), 
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        const Divider(),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            _DashboardFinancialItem(
                              label: 'Total Bill', 
                              value: claim.totalBillAmount, 
                              color: Colors.blue.shade700
                            ),
                            _DashboardFinancialItem(
                              label: 'Paid', 
                              value: claim.totalAdvanceAmount + claim.totalSettledAmount, 
                              color: Colors.green.shade700
                            ),
                            _DashboardFinancialItem(
                              label: 'Pending', 
                              value: claim.pendingAmount, 
                              color: Colors.orange.shade800
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.pushNamed(context, '/create_claim');
        },
        label: const Text('New Claim'),
        icon: const Icon(Icons.add),
      ),
    );
  }
}

class _DashboardFinancialItem extends StatelessWidget {
  final String label;
  final double value;
  final Color color;

  const _DashboardFinancialItem({required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(color: Colors.grey[600], fontSize: 10)),
        Text(
          '\$${value.toStringAsFixed(0)}', 
          style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 14)
        ),
      ],
    );
  }
}
