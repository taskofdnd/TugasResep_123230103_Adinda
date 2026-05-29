import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:hive/hive.dart';

class DetailPage extends StatefulWidget {
  final String recipeId;
  const DetailPage({super.key, required this.recipeId});

  @override
  State<DetailPage> createState() => _DetailPageState();
}

class _DetailPageState extends State<DetailPage> {
  Map<String, dynamic>? recipeDetails;
  bool isLoading = true;
  late Box favoriteBox;
  bool isFavorite = false;

  @override
  void initState() {
    super.initState();
    favoriteBox = Hive.box('favorite_recipes');
    isFavorite = favoriteBox.containsKey(widget.recipeId);
    fetchRecipeDetails();
  }

  Future<void> fetchRecipeDetails() async {
    final response = await http.get(
      Uri.parse('https://www.themealdb.com/api/json/v1/1/lookup.php?i=${widget.recipeId}'),
    );

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      setState(() {
        recipeDetails = data['meals'][0];
        isLoading = false;
      });
    }
  }

  void toggleFavorite() {
    setState(() {
      if (isFavorite) {
        favoriteBox.delete(widget.recipeId);
        isFavorite = false;
      } else {
        favoriteBox.put(widget.recipeId, {
          'idMeal': recipeDetails!['idMeal'],
          'strMeal': recipeDetails!['strMeal'],
          'strMealThumb': recipeDetails!['strMealThumb'],
        });
        isFavorite = true;
      }
    });
  }

  List<String> getIngredients() {
    List<String> ingredients = [];
    for (int i = 1; i <= 20; i++) {
      String? ingredient = recipeDetails!['strIngredient$i'];
      String? measure = recipeDetails!['strMeasure$i'];
      if (ingredient != null && ingredient.trim().isNotEmpty) {
        ingredients.add('${measure ?? ""} $ingredient'.trim());
      }
    }
    return ingredients;
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return Scaffold(
        appBar: AppBar(backgroundColor: Colors.orange),
        body: const Center(child: CircularProgressIndicator(color: Colors.orange)),
      );
    }

    final ingredients = getIngredients();

    return Scaffold(
      appBar: AppBar(
        title: Text(recipeDetails!['strMeal'], style: const TextStyle(color: Colors.white)),
        backgroundColor: Colors.orange,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Image.network(recipeDetails!['strMealThumb'], width: double.infinity, height: 250, fit: BoxFit.cover),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(recipeDetails!['strMeal'], style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Chip(label: Text(recipeDetails!['strCategory'] ?? '')),
                      const SizedBox(width: 8),
                      Chip(label: Text(recipeDetails!['strArea'] ?? '')),
                    ],
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: isFavorite ? Colors.red : Colors.orange,
                      minimumSize: const Size.fromHeight(50),
                    ),
                    onPressed: toggleFavorite,
                    icon: Icon(isFavorite ? Icons.favorite : Icons.favorite_border, color: Colors.white),
                    label: Text(
                      isFavorite ? 'Hapus dari Favorit' : 'Tambah ke Favorit',
                      style: const TextStyle(color: Colors.white, fontSize: 16),
                    ),
                  ),
                  const SizedBox(height: 24),
                  const Text('Bahan-bahan', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const Divider(),
                  ...ingredients.map((item) => Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4.0),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('• ', style: TextStyle(fontWeight: FontWeight.bold)),
                            Expanded(child: Text(item)),
                          ],
                        ),
                      )),
                  const SizedBox(height: 24),
                  const Text('Cara Memasak', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const Divider(),
                  Text(recipeDetails!['strInstructions'] ?? '', style: const TextStyle(height: 1.5)),
                ],
              ),
            )
          ],
        ),
      ),
    );
  }
}