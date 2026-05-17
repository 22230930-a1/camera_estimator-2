import 'package:flutter/material.dart';
import '../models/estimate.dart';
import '../services/api_service.dart';
import 'add_estimate_screen.dart';
import 'edit_estimate_screen.dart';

class EstimatesScreen extends StatefulWidget {
  const EstimatesScreen({super.key});

  @override
  State<EstimatesScreen> createState() => _EstimatesScreenState();
}

class _EstimatesScreenState extends State<EstimatesScreen> {
  late Future<List<Estimate>> estimatesFuture;

  @override
  void initState() {
    super.initState();
    refreshData();
  }

  void refreshData() {
    setState(() {
      estimatesFuture = ApiService.getEstimates();
    });
  }

  Future<void> openAddScreen() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const AddEstimateScreen()),
    );

    if (result == true) {
      refreshData();
    }
  }

  Future<void> openEditScreen(Estimate estimate) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => EditEstimateScreen(estimate: estimate)),
    );

    if (result == true) {
      refreshData();
    }
  }

  Future<void> deleteEstimate(int id) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Estimate'),
        content: const Text('Are you sure you want to delete this estimate?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    try {
      await ApiService.deleteEstimate(id);
      refreshData();

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Estimate deleted')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error deleting: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xfff4f7fb),
      appBar: AppBar(
        title: const Text('Saved Estimates'),
        backgroundColor: const Color(0xff0b2d5c),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            onPressed: refreshData,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: openAddScreen,
        backgroundColor: const Color(0xff0b2d5c),
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Add Estimate'),
      ),
      body: FutureBuilder<List<Estimate>>(
        future: estimatesFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Text(
                  'Error: ${snapshot.error}',
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }

          final estimates = snapshot.data ?? [];

          if (estimates.isEmpty) {
            return const Center(child: Text('No estimates found'));
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: estimates.length,
            itemBuilder: (context, index) {
              final estimate = estimates[index];

              return Card(
                margin: const EdgeInsets.only(bottom: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                elevation: 3,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        estimate.customerName,
                        style: const TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text('Phone: ${estimate.phone}'),
                      Text('Camera: ${estimate.cameraType}'),
                      Text('Count: ${estimate.cameraCount}'),
                      Text('NVR: ${estimate.nvrType}'),
                      Text('Installation: ${estimate.installationType}'),
                      Text('Cable: ${estimate.cableMeters} meters'),
                      const SizedBox(height: 8),
                      Text(
                        'Total: \$${estimate.totalPrice.toStringAsFixed(2)}',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Color(0xff0b2d5c),
                        ),
                      ),
                      if (estimate.notes.isNotEmpty) ...[
                        const SizedBox(height: 6),
                        Text('Notes: ${estimate.notes}'),
                      ],
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          ElevatedButton.icon(
                            onPressed: () => openEditScreen(estimate),
                            icon: const Icon(Icons.edit),
                            label: const Text('Edit'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xff0b2d5c),
                              foregroundColor: Colors.white,
                            ),
                          ),
                          const SizedBox(width: 10),
                          ElevatedButton.icon(
                            onPressed: () => deleteEstimate(estimate.id),
                            icon: const Icon(Icons.delete),
                            label: const Text('Delete'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.red,
                              foregroundColor: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}