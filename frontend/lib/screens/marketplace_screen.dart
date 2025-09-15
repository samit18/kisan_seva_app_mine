import 'package:flutter/material.dart';
import 'crop_recommendation_screen.dart';
import 'yield_prediction_screen.dart';

class MarketplaceScreen extends StatefulWidget {
  @override
  State<MarketplaceScreen> createState() => _MarketplaceScreenState();
}

class _MarketplaceScreenState extends State<MarketplaceScreen> {
  String selectedCategory = "Fruits";

  final List<Map<String, dynamic>> products = [
    {
      "name": "Fresh Tomatoes",
      "price": 40,
      "unit": "per kg",
      "image": "https://upload.wikimedia.org/wikipedia/commons/8/89/Tomato_je.jpg",
      "category": "Vegetables"
    },
    {
      "name": "Organic Wheat",
      "price": 55,
      "unit": "per kg",
      "image": "https://upload.wikimedia.org/wikipedia/commons/5/5a/Wheat_close-up.JPG",
      "category": "Grains"
    },
    {
      "name": "Green Apples",
      "price": 120,
      "unit": "per kg",
      "image": "https://upload.wikimedia.org/wikipedia/commons/1/15/Red_Apple.jpg",
      "category": "Fruits"
    },
    {
      "name": "Basmati Rice",
      "price": 95,
      "unit": "per kg",
      "image": "https://upload.wikimedia.org/wikipedia/commons/6/65/Basmati_Rice.jpg",
      "category": "Grains"
    },
    {
      "name": "Potatoes",
      "price": 30,
      "unit": "per kg",
      "image": "https://upload.wikimedia.org/wikipedia/commons/6/60/Potatoes.jpg",
      "category": "Vegetables"
    },
    {
      "name": "Bananas",
      "price": 60,
      "unit": "per dozen",
      "image": "https://upload.wikimedia.org/wikipedia/commons/8/8a/Banana-Single.jpg",
      "category": "Fruits"
    },
    {
      "name": "Fresh Milk",
      "price": 50,
      "unit": "per litre",
      "image": "https://upload.wikimedia.org/wikipedia/commons/a/a4/Milk_glass.jpg",
      "category": "Dairy"
    },
    {
      "name": "Cheese",
      "price": 200,
      "unit": "per kg",
      "image": "https://upload.wikimedia.org/wikipedia/commons/6/6f/Cheddar_cheese.jpg",
      "category": "Dairy"
    },
  ];

  List<Map<String, dynamic>> get filteredProducts {
    return products.where((p) => p["category"] == selectedCategory).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: Text(
          "Farmer's Marketplace",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.green[700],
        elevation: 4,
        actions: [
          IconButton(
            icon: Icon(Icons.shopping_cart),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text("Cart is under development")),
              );
            },
          )
        ],
      ),
      body: Column(
        children: [
          // 🔍 Search Bar
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: TextField(
              decoration: InputDecoration(
                hintText: "Search fresh produce...",
                prefixIcon: Icon(Icons.search),
                filled: true,
                fillColor: Colors.white,
                contentPadding: EdgeInsets.symmetric(vertical: 0, horizontal: 16),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30),
                  borderSide: BorderSide.none,
                ),
              ),
              onChanged: (value) {
                setState(() {
                  selectedCategory = "All";
                });
              },
            ),
          ),

          // 📂 Categories Row
          SizedBox(
            height: 70,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: EdgeInsets.symmetric(horizontal: 12),
              children: [
                _buildCategory("Fruits", Icons.apple, Colors.red),
                _buildCategory("Vegetables", Icons.grass, Colors.green),
                _buildCategory("Grains", Icons.rice_bowl, Colors.orange),
                _buildCategory("Dairy", Icons.local_drink, Colors.blue),
                _buildCategory("Others", Icons.more_horiz, Colors.brown),
              ],
            ),
          ),

          // 🌟 Hackathon-level Buttons
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Row(
              children: [
                Expanded(
                  child: _buildFeatureButton(
                    "Crop Recommendation",
                    Icons.agriculture,
                    Colors.orange,
                    () {
                      Navigator.pushNamed(context, '/crop_recommendation');
                    },
                  ),
                ),
                SizedBox(width: 12),
                Expanded(
                  child: _buildFeatureButton(
                    "Yield Prediction",
                    Icons.bar_chart,
                    Colors.purple,
                    () {
                      Navigator.pushNamed(context, '/yield_prediction');
                    },
                  ),
                ),
              ],
            ),
          ),

          // 🛒 Products Grid
          Expanded(
            child: GridView.builder(
              padding: EdgeInsets.all(12),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 0.75,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
              ),
              itemCount: filteredProducts.length,
              itemBuilder: (context, index) {
                final product = filteredProducts[index];
                return _buildProductCard(product);
              },
            ),
          ),
        ],
      ),
    );
  }

  // Hackathon-level Feature Button
  Widget _buildFeatureButton(
      String title, IconData icon, Color color, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(14),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [color.withOpacity(0.8), color],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.4),
              offset: Offset(0, 6),
              blurRadius: 8,
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: Colors.white, size: 26),
            SizedBox(width: 8),
            Text(
              title,
              style: TextStyle(
                  color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
            ),
          ],
        ),
      ),
    );
  }

  // Category Widget
  Widget _buildCategory(String name, IconData icon, Color color) {
    final isSelected = selectedCategory == name;
    return GestureDetector(
      onTap: () {
        setState(() {
          selectedCategory = name;
        });
      },
      child: AnimatedContainer(
        duration: Duration(milliseconds: 300),
        margin: EdgeInsets.only(right: 12),
        padding: EdgeInsets.symmetric(horizontal: 18, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? color.withOpacity(0.2) : Colors.white,
          borderRadius: BorderRadius.circular(30),
          border: Border.all(
            color: isSelected ? color : color.withOpacity(0.4),
            width: isSelected ? 2 : 1,
          ),
          boxShadow: isSelected
              ? [BoxShadow(color: color.withOpacity(0.3), blurRadius: 8)]
              : [],
        ),
        child: Row(
          children: [
            Icon(icon, color: color, size: 22),
            SizedBox(width: 6),
            Text(
              name,
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: isSelected ? color : Colors.black87,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Product Card Widget
  Widget _buildProductCard(Map<String, dynamic> product) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 4,
      shadowColor: Colors.grey.withOpacity(0.2),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
            child: Image.network(
              product["image"],
              height: 120,
              width: double.infinity,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) => Container(
                height: 120,
                color: Colors.grey[300],
                child: Icon(Icons.broken_image, size: 40, color: Colors.grey),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(10.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product["name"],
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                SizedBox(height: 4),
                Text(
                  "₹${product["price"]} ${product["unit"]}",
                  style: TextStyle(color: Colors.green[700], fontSize: 14),
                ),
                SizedBox(height: 10),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green[600],
                    minimumSize: Size(double.infinity, 38),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text("${product["name"]} added to cart")),
                    );
                  },
                  icon: Icon(Icons.add_shopping_cart, size: 18),
                  label: Text("Add to Cart"),
                ),
              ],
            ),
          )
        ],
      ),
    );
  }
}
