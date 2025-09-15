import 'package:flutter/material.dart';

class CropRecommendationScreen extends StatefulWidget {
  @override
  _CropRecommendationScreenState createState() => _CropRecommendationScreenState();
}

class _CropRecommendationScreenState extends State<CropRecommendationScreen> {
  final _formKey = GlobalKey<FormState>();

  String? selectedSoil;
  String? selectedSeason;
  double? landSize;

  final List<String> soilTypes = [
    'Laterite Soil',
    'Alluvial Soil',
    'Black Soil',
    'Red Soil',
    'Sandy Soil',
  ];

  final List<String> seasons = [
    'Monsoon',
    'Summer',
    'Winter',
  ];

  List<String> recommendedCrops = [];

  void recommendCrops() {
    List<String> crops = [];

    if (selectedSoil == null || selectedSeason == null || landSize == null) {
      crops = [];
    } else {
      if (selectedSoil == 'Laterite Soil') {
        if (selectedSeason == 'Monsoon') {
          crops = ['Pepper', 'Ginger', 'Coconut'];
        } else if (selectedSeason == 'Summer') {
          crops = ['Cashew', 'Rubber'];
        } else {
          crops = ['Arecanut', 'Banana'];
        }
      } else if (selectedSoil == 'Alluvial Soil') {
        crops = ['Rice', 'Banana', 'Sugarcane'];
      } else if (selectedSoil == 'Black Soil') {
        crops = ['Cotton', 'Maize', 'Groundnut'];
      } else if (selectedSoil == 'Red Soil') {
        crops = ['Millets', 'Pulses', 'Cashew'];
      } else if (selectedSoil == 'Sandy Soil') {
        crops = ['Watermelon', 'Groundnut'];
      }

      if (landSize! > 5 && !crops.contains('Rubber')) {
        crops.add('Rubber');
      }
    }

    setState(() {
      recommendedCrops = crops;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primaryColor = Color(0xFF2E7D32); // Deep green
    final accentColor = Color(0xFFF9A825); // Yellow accent

    return Scaffold(
      appBar: AppBar(
        title: Text('Crop Recommendation'),
        backgroundColor: primaryColor,
      ),
      body: Stack(
        children: [
          // Background image
          Container(
            decoration: BoxDecoration(
              image: DecorationImage(
                image: AssetImage('assets/images/r.jpg'), // Updated path
                fit: BoxFit.cover,
              ),
            ),
          ),

          // Semi-transparent overlay for visibility
          Container(
            color: Colors.white.withOpacity(0.85),
          ),

          // Main content
          SingleChildScrollView(
            padding: EdgeInsets.all(20),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Select Soil Type',
                    style: theme.textTheme.titleMedium!
                        .copyWith(fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 8),
                  DropdownButtonFormField<String>(
                    decoration: InputDecoration(
                      border: OutlineInputBorder(),
                      hintText: 'Choose soil type',
                    ),
                    value: selectedSoil,
                    items: soilTypes.map((soil) {
                      return DropdownMenuItem(value: soil, child: Text(soil));
                    }).toList(),
                    onChanged: (val) {
                      setState(() {
                        selectedSoil = val;
                      });
                    },
                    validator: (val) =>
                        val == null ? 'Please select soil type' : null,
                  ),
                  SizedBox(height: 20),

                  Text(
                    'Select Season',
                    style: theme.textTheme.titleMedium!
                        .copyWith(fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 8),
                  DropdownButtonFormField<String>(
                    decoration: InputDecoration(
                      border: OutlineInputBorder(),
                      hintText: 'Choose season',
                    ),
                    value: selectedSeason,
                    items: seasons.map((season) {
                      return DropdownMenuItem(value: season, child: Text(season));
                    }).toList(),
                    onChanged: (val) {
                      setState(() {
                        selectedSeason = val;
                      });
                    },
                    validator: (val) =>
                        val == null ? 'Please select season' : null,
                  ),
                  SizedBox(height: 20),

                  Text(
                    'Enter Land Size (in acres)',
                    style: theme.textTheme.titleMedium!
                        .copyWith(fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 8),
                  TextFormField(
                    keyboardType:
                        TextInputType.numberWithOptions(decimal: true),
                    decoration: InputDecoration(
                      border: OutlineInputBorder(),
                      hintText: 'e.g. 2.5',
                    ),
                    validator: (val) {
                      if (val == null || val.isEmpty)
                        return 'Please enter land size';
                      final numValue = double.tryParse(val);
                      if (numValue == null || numValue <= 0)
                        return 'Enter a valid number > 0';
                      return null;
                    },
                    onSaved: (val) {
                      if (val != null) landSize = double.tryParse(val);
                    },
                  ),
                  SizedBox(height: 30),

                  Center(
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: primaryColor,
                        padding: EdgeInsets.symmetric(
                            horizontal: 30, vertical: 15),
                        textStyle: TextStyle(
                            fontSize: 18, fontWeight: FontWeight.bold),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      icon: Icon(Icons.agriculture),
                      label: Text('Get Recommendations'),
                      onPressed: () {
                        if (_formKey.currentState!.validate()) {
                          _formKey.currentState!.save();
                          recommendCrops();
                        }
                      },
                    ),
                  ),

                  SizedBox(height: 40),
                  if (recommendedCrops.isNotEmpty)
                    Text(
                      'Recommended Crops:',
                      style: theme.textTheme.titleLarge!.copyWith(
                          color: primaryColor, fontWeight: FontWeight.bold),
                    ),
                  SizedBox(height: 10),

                  ...recommendedCrops.map((crop) => Card(
                        elevation: 3,
                        margin: EdgeInsets.symmetric(vertical: 6),
                        child: ListTile(
                          leading: Icon(Icons.local_florist, color: accentColor),
                          title: Text(crop,
                              style: TextStyle(fontWeight: FontWeight.w600)),
                          subtitle: Text(_cropDescription(crop)),
                        ),
                      )),

                  if (recommendedCrops.isEmpty)
                    Center(
                      child: Padding(
                        padding: const EdgeInsets.all(20.0),
                        child: Text(
                          'Please fill all fields and tap the button to get recommendations.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                              color: Colors.grey[700],
                              fontStyle: FontStyle.italic),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _cropDescription(String crop) {
    switch (crop) {
      case 'Pepper':
        return 'High-value spice crop suited for humid climates.';
      case 'Ginger':
        return 'Popular rhizome used for culinary and medicinal purposes.';
      case 'Coconut':
        return 'Essential Kerala crop with multiple uses.';
      case 'Cashew':
        return 'Nut crop suitable for summer season.';
      case 'Rubber':
        return 'Cash crop grown on large land areas.';
      case 'Arecanut':
        return 'Widely used crop in Kerala, used in betel preparations.';
      case 'Banana':
        return 'Fast-growing fruit crop, requires moderate water.';
      case 'Rice':
        return 'Staple food crop, thrives in alluvial soils.';
      case 'Sugarcane':
        return 'Sugar-producing crop needing rich soil.';
      case 'Cotton':
        return 'Fiber crop suitable for black soil.';
      case 'Maize':
        return 'Versatile cereal crop.';
      case 'Groundnut':
        return 'Oilseed crop good for sandy soils.';
      case 'Millets':
        return 'Drought-resistant grains.';
      case 'Pulses':
        return 'Protein-rich legume crops.';
      case 'Watermelon':
        return 'Fruit crop suited to sandy soils.';
      default:
        return 'Information not available.';
    }
  }
}
