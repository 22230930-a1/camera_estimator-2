import 'package:flutter/material.dart';
import '../services/api_service.dart';

class AddEstimateScreen extends StatefulWidget {
  const AddEstimateScreen({super.key});

  @override
  State<AddEstimateScreen> createState() => _AddEstimateScreenState();
}

class _AddEstimateScreenState extends State<AddEstimateScreen> {
  final _formKey = GlobalKey<FormState>();

  final customerNameController = TextEditingController();
  final phoneController = TextEditingController();
  final cameraCountController = TextEditingController();
  final cableMetersController = TextEditingController();
  final notesController = TextEditingController();

  String cameraType = 'Outdoor Bullet Camera';
  String nvrType = '4CH NVR';
  String installationType = 'Home Installation';

  bool isLoading = false;
  double totalPrice = 0;

  void calculateTotal() {
    final cameraCount = int.tryParse(cameraCountController.text) ?? 0;
    final cableMeters = int.tryParse(cableMetersController.text) ?? 0;

    double cameraPrice = 55;
    double nvrPrice = 90;
    double cablePrice = cableMeters * 0.5;
    double installationPrice = 40;

    if (cameraType == 'Indoor Dome Camera') cameraPrice = 45;
    if (cameraType == 'Outdoor Bullet Camera') cameraPrice = 55;
    if (cameraType == 'Full Color Camera') cameraPrice = 65;

    if (nvrType == '4CH NVR') nvrPrice = 90;
    if (nvrType == '8CH NVR') nvrPrice = 140;
    if (nvrType == '16CH NVR') nvrPrice = 230;

    if (installationType == 'Home Installation') installationPrice = 40;
    if (installationType == 'Business Installation') installationPrice = 80;

    setState(() {
      totalPrice = (cameraCount * cameraPrice) + nvrPrice + cablePrice + installationPrice;
    });
  }

  Future<void> saveEstimate() async {
    if (!_formKey.currentState!.validate()) return;

    calculateTotal();

    setState(() {
      isLoading = true;
    });

    try {
      final data = {
        'customer_name': customerNameController.text.trim(),
        'phone': phoneController.text.trim(),
        'camera_type': cameraType,
        'camera_count': int.tryParse(cameraCountController.text) ?? 0,
        'nvr_type': nvrType,
        'installation_type': installationType,
        'cable_meters': int.tryParse(cableMetersController.text) ?? 0,
        'total_price': totalPrice,
        'notes': notesController.text.trim(),
      };

      await ApiService.createEstimate(data);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Estimate saved successfully')),
      );

      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  @override
  void dispose() {
    customerNameController.dispose();
    phoneController.dispose();
    cameraCountController.dispose();
    cableMetersController.dispose();
    notesController.dispose();
    super.dispose();
  }

  InputDecoration inputDecoration(String label) {
    return InputDecoration(
      labelText: label,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
      filled: true,
      fillColor: Colors.white,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xfff4f7fb),
      appBar: AppBar(
        title: const Text('Add Estimate'),
        backgroundColor: const Color(0xff0b2d5c),
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(18),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: customerNameController,
                decoration: inputDecoration('Customer Name'),
                validator: (value) =>
                    value == null || value.trim().isEmpty ? 'Enter customer name' : null,
              ),
              const SizedBox(height: 14),

              TextFormField(
                controller: phoneController,
                keyboardType: TextInputType.phone,
                decoration: inputDecoration('Phone Number'),
                validator: (value) =>
                    value == null || value.trim().isEmpty ? 'Enter phone number' : null,
              ),
              const SizedBox(height: 14),

              DropdownButtonFormField<String>(
                value: cameraType,
                decoration: inputDecoration('Camera Type'),
                items: const [
                  DropdownMenuItem(value: 'Indoor Dome Camera', child: Text('Indoor Dome Camera')),
                  DropdownMenuItem(value: 'Outdoor Bullet Camera', child: Text('Outdoor Bullet Camera')),
                  DropdownMenuItem(value: 'Full Color Camera', child: Text('Full Color Camera')),
                ],
                onChanged: (value) {
                  setState(() {
                    cameraType = value!;
                  });
                  calculateTotal();
                },
              ),
              const SizedBox(height: 14),

              TextFormField(
                controller: cameraCountController,
                keyboardType: TextInputType.number,
                decoration: inputDecoration('Number of Cameras'),
                onChanged: (_) => calculateTotal(),
                validator: (value) {
                  final count = int.tryParse(value ?? '');
                  if (count == null || count <= 0) {
                    return 'Enter valid camera count';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 14),

              DropdownButtonFormField<String>(
                value: nvrType,
                decoration: inputDecoration('NVR Type'),
                items: const [
                  DropdownMenuItem(value: '4CH NVR', child: Text('4CH NVR')),
                  DropdownMenuItem(value: '8CH NVR', child: Text('8CH NVR')),
                  DropdownMenuItem(value: '16CH NVR', child: Text('16CH NVR')),
                ],
                onChanged: (value) {
                  setState(() {
                    nvrType = value!;
                  });
                  calculateTotal();
                },
              ),
              const SizedBox(height: 14),

              DropdownButtonFormField<String>(
                value: installationType,
                decoration: inputDecoration('Installation Type'),
                items: const [
                  DropdownMenuItem(value: 'Home Installation', child: Text('Home Installation')),
                  DropdownMenuItem(value: 'Business Installation', child: Text('Business Installation')),
                ],
                onChanged: (value) {
                  setState(() {
                    installationType = value!;
                  });
                  calculateTotal();
                },
              ),
              const SizedBox(height: 14),

              TextFormField(
                controller: cableMetersController,
                keyboardType: TextInputType.number,
                decoration: inputDecoration('Cable Meters'),
                onChanged: (_) => calculateTotal(),
              ),
              const SizedBox(height: 14),

              TextFormField(
                controller: notesController,
                maxLines: 3,
                decoration: inputDecoration('Notes'),
              ),
              const SizedBox(height: 20),

              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: const Color(0xff0b2d5c),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Text(
                  'Total: \$${totalPrice.toStringAsFixed(2)}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(height: 20),

              SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton(
                  onPressed: isLoading ? null : saveEstimate,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xff0b2d5c),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: isLoading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text(
                          'Save Estimate',
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}