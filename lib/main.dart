import 'package:flutter/material.dart';

void main() {
  runApp(const CRCCameraEstimatorApp());
}

class CRCCameraEstimatorApp extends StatelessWidget {
  const CRCCameraEstimatorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'CRC Camera Estimator',
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF4F6FB),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF0D47A1),
        ),
        textTheme: const TextTheme(
          bodyMedium: TextStyle(fontSize: 15),
        ),
      ),
      home: const CameraEstimatorScreen(),
    );
  }
}

class CameraEstimatorScreen extends StatefulWidget {
  const CameraEstimatorScreen({super.key});

  @override
  State<CameraEstimatorScreen> createState() => _CameraEstimatorScreenState();
}

class _CameraEstimatorScreenState extends State<CameraEstimatorScreen> {
  final TextEditingController quantityController = TextEditingController();

  String? selectedCameraCategory;
  String? selectedCameraType;
  String? selectedNvr;

  bool installationIncluded = false;
  double totalPrice = 0.0;

  final Map<String, Map<String, double>> crcCameraData = {
    'Dome': {
      'CRC Dome 2MP - Indoor IR Camera - \$25': 25.0,
      'CRC Dome 5MP - Full Color Camera - \$35': 35.0,
      'CRC Dome 8MP - POE IP Camera - \$55': 55.0,
    },
    'Bullet': {
      'CRC Bullet 2MP - Outdoor Camera - \$30': 30.0,
      'CRC Bullet 5MP - IR Camera - \$40': 40.0,
      'CRC Bullet 8MP - Full Color Camera - \$60': 60.0,
    },
    'PTZ': {
      'CRC PTZ 2MP - Speed Dome - \$85': 85.0,
      'CRC PTZ 5MP - Smart Tracking - \$110': 110.0,
    },
  };

  final Map<String, double> nvrOptions = {
    'CRC NVR Model A - 4 Channel - \$50': 50.0,
    'CRC NVR Model B - 8 Channel - \$85': 85.0,
    'CRC NVR Model C - 16 Channel - \$140': 140.0,
  };

  void calculateTotal() {
    if (selectedCameraCategory == null ||
        selectedCameraType == null ||
        selectedNvr == null ||
        quantityController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please complete all fields'),
        ),
      );
      return;
    }

    final int quantity = int.tryParse(quantityController.text) ?? 0;

    if (quantity <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter a valid quantity'),
        ),
      );
      return;
    }

    final double cameraPrice =
        crcCameraData[selectedCameraCategory]![selectedCameraType]!;
    final double nvrPrice = nvrOptions[selectedNvr]!;
    final double installationPrice = installationIncluded ? 20.0 : 0.0;

    setState(() {
      totalPrice = (cameraPrice * quantity) + nvrPrice + installationPrice;
    });
  }

  void resetForm() {
    setState(() {
      selectedCameraCategory = null;
      selectedCameraType = null;
      selectedNvr = null;
      installationIncluded = false;
      totalPrice = 0.0;
      quantityController.clear();
    });
  }

  Widget buildDropdown({
    required String label,
    required String? value,
    required String hint,
    required List<String> items,
    required void Function(String?) onChanged,
    required IconData icon,
  }) {
    return DropdownButtonFormField<String>(
      value: value,
      isExpanded: true,
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(
          fontWeight: FontWeight.w600,
          color: Color(0xFF355070),
        ),
        hintText: hint,
        prefixIcon: Icon(icon, color: const Color(0xFF0D47A1)),
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 18,
          vertical: 20,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(
            color: Color(0xFFD8E1F0),
            width: 1.2,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(
            color: Color(0xFF0D47A1),
            width: 1.6,
          ),
        ),
      ),
      items: items.map((item) {
        return DropdownMenuItem<String>(
          value: item,
          child: Text(
            item,
            overflow: TextOverflow.ellipsis,
            maxLines: 1,
            style: const TextStyle(fontWeight: FontWeight.w500),
          ),
        );
      }).toList(),
      onChanged: onChanged,
    );
  }

  Widget buildBillRow(String title, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 4,
            child: Text(
              title,
              style: const TextStyle(
                fontSize: 15,
                color: Color(0xFF5C677D),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Expanded(
            flex: 6,
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: Color(0xFF1F2937),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget buildPriceBillRow(String title, double price) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                fontSize: 15,
                color: Color(0xFF5C677D),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Text(
            '\$${price.toStringAsFixed(2)}',
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: Color(0xFF0D47A1),
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    quantityController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final int quantity = int.tryParse(quantityController.text) ?? 0;

    final double selectedCameraPrice =
        selectedCameraCategory != null && selectedCameraType != null
            ? crcCameraData[selectedCameraCategory]![selectedCameraType]!
            : 0.0;

    final double selectedNvrPrice =
        selectedNvr != null ? nvrOptions[selectedNvr]! : 0.0;

    final double installationPrice = installationIncluded ? 20.0 : 0.0;
    final double camerasTotal = selectedCameraPrice * quantity;

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
          child: Column(
            children: [
              Container(
                width: double.infinity,
                height: 300,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(28),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.18),
                      blurRadius: 14,
                      offset: const Offset(0, 8),
                    ),
                  ],
                  image: const DecorationImage(
                    image: AssetImage('assets/camera.png'),
                    fit: BoxFit.cover,
                  ),
                ),
                child: Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(28),
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.black.withOpacity(0.18),
                        Colors.black.withOpacity(0.68),
                      ],
                    ),
                  ),
                  child: const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Text(
                        'CRC Camera\nEstimator',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 36,
                          height: 1.05,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 0.2,
                        ),
                      ),
                      SizedBox(height: 10),
                      Text(
                        'Professional CCTV quotation and pricing tool',
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 15,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 22),
              Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(24),
                  color: Colors.white.withOpacity(0.96),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.06),
                      blurRadius: 14,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    children: [
                      Row(
                        children: const [
                          Icon(
                            Icons.tune_rounded,
                            color: Color(0xFF0D47A1),
                            size: 24,
                          ),
                          SizedBox(width: 8),
                          Text(
                            'System Configuration',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF0F172A),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),
                      buildDropdown(
                        label: 'Select Camera',
                        hint: 'Select Camera',
                        value: selectedCameraCategory,
                        items: crcCameraData.keys.toList(),
                        icon: Icons.camera_alt_outlined,
                        onChanged: (value) {
                          setState(() {
                            selectedCameraCategory = value;
                            selectedCameraType = null;
                          });
                        },
                      ),
                      const SizedBox(height: 14),
                      buildDropdown(
                        label: 'Select Camera Type',
                        hint: 'Select Camera Type',
                        value: selectedCameraType,
                        items: selectedCameraCategory == null
                            ? []
                            : crcCameraData[selectedCameraCategory]!
                                .keys
                                .toList(),
                        icon: Icons.videocam_outlined,
                        onChanged: (value) {
                          setState(() {
                            selectedCameraType = value;
                          });
                        },
                      ),
                      const SizedBox(height: 14),
                      TextField(
                        controller: quantityController,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          labelText: 'Select Quantity',
                          hintText: 'Enter quantity',
                          labelStyle: const TextStyle(
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF355070),
                          ),
                          prefixIcon: const Icon(
                            Icons.numbers_rounded,
                            color: Color(0xFF0D47A1),
                          ),
                          filled: true,
                          fillColor: Colors.white,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 18,
                            vertical: 20,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(18),
                            borderSide: BorderSide.none,
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(18),
                            borderSide: const BorderSide(
                              color: Color(0xFFD8E1F0),
                              width: 1.2,
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(18),
                            borderSide: const BorderSide(
                              color: Color(0xFF0D47A1),
                              width: 1.6,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      buildDropdown(
                        label: 'Select NVR',
                        hint: 'Select NVR',
                        value: selectedNvr,
                        items: nvrOptions.keys.toList(),
                        icon: Icons.developer_board_outlined,
                        onChanged: (value) {
                          setState(() {
                            selectedNvr = value;
                          });
                        },
                      ),
                      const SizedBox(height: 14),
                      Container(
                        decoration: BoxDecoration(
                          color: const Color(0xFFF8FAFC),
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                            color: const Color(0xFFD8E1F0),
                            width: 1.2,
                          ),
                        ),
                        child: SwitchListTile(
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 4,
                          ),
                          value: installationIncluded,
                          onChanged: (value) {
                            setState(() {
                              installationIncluded = value;
                            });
                          },
                          title: const Text(
                            'Include Installation',
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 15,
                              color: Color(0xFF0F172A),
                            ),
                          ),
                          subtitle: const Text(
                            'Add professional installation service',
                            style: TextStyle(
                              color: Color(0xFF64748B),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          secondary: const Icon(
                            Icons.build_circle_outlined,
                            color: Color(0xFF0D47A1),
                            size: 28,
                          ),
                        ),
                      ),
                      const SizedBox(height: 18),
                      Row(
                        children: [
                          Expanded(
                            child: ElevatedButton(
                              onPressed: calculateTotal,
                              style: ElevatedButton.styleFrom(
                                elevation: 0,
                                backgroundColor: const Color(0xFF0D47A1),
                                foregroundColor: Colors.white,
                                padding:
                                    const EdgeInsets.symmetric(vertical: 16),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(18),
                                ),
                              ),
                              child: const Text(
                                'Calculate',
                                style: TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 0.2,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: OutlinedButton(
                              onPressed: resetForm,
                              style: OutlinedButton.styleFrom(
                                foregroundColor: const Color(0xFF0D47A1),
                                side: const BorderSide(
                                  color: Color(0xFF0D47A1),
                                  width: 1.4,
                                ),
                                padding:
                                    const EdgeInsets.symmetric(vertical: 16),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(18),
                                ),
                              ),
                              child: const Text(
                                'Reset',
                                style: TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 0.2,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 22),
              if (totalPrice > 0)
                Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(24),
                    color: Colors.white,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.07),
                        blurRadius: 14,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: const [
                            Icon(
                              Icons.receipt_long_rounded,
                              color: Color(0xFF0D47A1),
                              size: 28,
                            ),
                            SizedBox(width: 8),
                            Text(
                              'Estimated Bill',
                              style: TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w900,
                                color: Color(0xFF0F172A),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        const Divider(),
                        buildBillRow(
                          'Camera',
                          selectedCameraCategory ?? '-',
                        ),
                        buildBillRow(
                          'Camera Type',
                          selectedCameraType ?? '-',
                        ),
                        buildBillRow(
                          'Quantity',
                          quantityController.text.isEmpty
                              ? '-'
                              : quantityController.text,
                        ),
                        const SizedBox(height: 6),
                        buildPriceBillRow(
                          'Camera Unit Price',
                          selectedCameraPrice,
                        ),
                        buildPriceBillRow(
                          'Cameras Total',
                          camerasTotal,
                        ),
                        buildPriceBillRow(
                          'NVR Price',
                          selectedNvrPrice,
                        ),
                        buildPriceBillRow(
                          'Installation',
                          installationPrice,
                        ),
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 10),
                          child: Divider(thickness: 1.2),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 14,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFEFF6FF),
                            borderRadius: BorderRadius.circular(18),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'Grand Total',
                                style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w900,
                                  color: Color(0xFF0D47A1),
                                ),
                              ),
                              Text(
                                '\$${totalPrice.toStringAsFixed(2)}',
                                style: const TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.w900,
                                  color: Color(0xFF0D47A1),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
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