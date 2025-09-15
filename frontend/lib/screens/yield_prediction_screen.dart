import 'package:flutter/material.dart';

class YieldPredictionScreen extends StatefulWidget {
  @override
  _YieldPredictionScreenState createState() => _YieldPredictionScreenState();
}

class _YieldPredictionScreenState extends State<YieldPredictionScreen> {
  final _formKey = GlobalKey<FormState>();

  final List<String> _crops = ['Rice', 'Coconut', 'Tea', 'Rubber', 'Pepper', 'Banana'];
  final List<String> _soilTypes = ['Clay', 'Sandy', 'Loamy', 'Peaty', 'Chalky', 'Silty'];

  String? _selectedCrop;
  String? _selectedSoil;

  final TextEditingController _rainfallController = TextEditingController();
  final TextEditingController _fertilizerController = TextEditingController();
  final TextEditingController _temperatureController = TextEditingController();

  String _predictionResult = '';

  void _predictYield() {
    if (!_formKey.currentState!.validate()) return;

    final rainfall = double.parse(_rainfallController.text);
    final fertilizer = double.parse(_fertilizerController.text);
    final temperature = double.parse(_temperatureController.text);

    double baseYield = 1000;
    if (_selectedCrop == 'Rice') baseYield += 500;
    if (_selectedSoil == 'Loamy') baseYield += 300;
    baseYield += rainfall * 2;
    baseYield += fertilizer * 1.5;
    baseYield -= (temperature - 25).abs() * 10;

    setState(() {
      _predictionResult = "Estimated yield: ${baseYield.toStringAsFixed(2)} kg/hectare";
    });
  }

  @override
  void dispose() {
    _rainfallController.dispose();
    _fertilizerController.dispose();
    _temperatureController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final primaryColor = Colors.green.shade800;
    final accentColor = Colors.orange.shade700;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: primaryColor,
        title: Text('Yield Prediction - Kerala Farmers'),
      ),
      body: Stack(
        children: [
          // Background image
          Container(
            decoration: BoxDecoration(
              image: DecorationImage(
                image: AssetImage('assets/images/s.jpg'), // Updated background
                fit: BoxFit.cover,
              ),
            ),
          ),

          // Semi-transparent overlay for readability
          Container(
            color: Colors.white.withOpacity(0.85),
          ),

          // Main content
          SafeArea(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Enter Crop Details",
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: primaryColor,
                      ),
                    ),
                    SizedBox(height: 24),

                    DropdownButtonFormField<String>(
                      decoration: InputDecoration(
                        labelText: "Select Crop",
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        prefixIcon: Icon(Icons.agriculture),
                      ),
                      value: _selectedCrop,
                      items: _crops.map((crop) => DropdownMenuItem(
                        value: crop,
                        child: Text(crop),
                      )).toList(),
                      onChanged: (val) => setState(() => _selectedCrop = val),
                      validator: (val) => val == null ? 'Please select a crop' : null,
                    ),
                    SizedBox(height: 20),

                    DropdownButtonFormField<String>(
                      decoration: InputDecoration(
                        labelText: "Select Soil Type",
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        prefixIcon: Icon(Icons.terrain),
                      ),
                      value: _selectedSoil,
                      items: _soilTypes.map((soil) => DropdownMenuItem(
                        value: soil,
                        child: Text(soil),
                      )).toList(),
                      onChanged: (val) => setState(() => _selectedSoil = val),
                      validator: (val) => val == null ? 'Please select a soil type' : null,
                    ),
                    SizedBox(height: 20),

                    TextFormField(
                      controller: _rainfallController,
                      keyboardType: TextInputType.numberWithOptions(decimal: true),
                      decoration: InputDecoration(
                        labelText: "Average Rainfall (mm)",
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        prefixIcon: Icon(Icons.grain),
                      ),
                      validator: (val) {
                        if (val == null || val.isEmpty) return 'Enter rainfall';
                        if (double.tryParse(val) == null) return 'Enter a valid number';
                        if (double.parse(val) < 0) return 'Value cannot be negative';
                        return null;
                      },
                    ),
                    SizedBox(height: 20),

                    TextFormField(
                      controller: _fertilizerController,
                      keyboardType: TextInputType.numberWithOptions(decimal: true),
                      decoration: InputDecoration(
                        labelText: "Fertilizer Used (kg/hectare)",
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        prefixIcon: Icon(Icons.eco),
                      ),
                      validator: (val) {
                        if (val == null || val.isEmpty) return 'Enter fertilizer amount';
                        if (double.tryParse(val) == null) return 'Enter a valid number';
                        if (double.parse(val) < 0) return 'Value cannot be negative';
                        return null;
                      },
                    ),
                    SizedBox(height: 20),

                    TextFormField(
                      controller: _temperatureController,
                      keyboardType: TextInputType.numberWithOptions(decimal: true),
                      decoration: InputDecoration(
                        labelText: "Average Temperature (°C)",
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        prefixIcon: Icon(Icons.thermostat),
                      ),
                      validator: (val) {
                        if (val == null || val.isEmpty) return 'Enter temperature';
                        if (double.tryParse(val) == null) return 'Enter a valid number';
                        if (double.parse(val) < 0 || double.parse(val) > 50) return 'Enter temperature between 0-50°C';
                        return null;
                      },
                    ),
                    SizedBox(height: 32),

                    Center(
                      child: ElevatedButton.icon(
                        icon: Icon(Icons.analytics),
                        label: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 14.0, horizontal: 12),
                          child: Text(
                            "Predict Yield",
                            style: TextStyle(fontSize: 18),
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: accentColor,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                          elevation: 6,
                          shadowColor: accentColor.withOpacity(0.5),
                        ),
                        onPressed: _predictYield,
                      ),
                    ),
                    SizedBox(height: 36),

                    if (_predictionResult.isNotEmpty)
                      Center(
                        child: Container(
                          padding: EdgeInsets.all(24),
                          decoration: BoxDecoration(
                            color: Colors.green.shade50,
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.green.shade100,
                                blurRadius: 12,
                                offset: Offset(0, 8),
                              ),
                            ],
                          ),
                          child: Text(
                            _predictionResult,
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: primaryColor,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ),
                    SizedBox(height: 20),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
