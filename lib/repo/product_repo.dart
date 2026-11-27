import 'dart:convert';

import 'package:glow_glass/model/product_model.dart';
import 'package:http/http.dart' as http;

class Repository {
  final String apiUrl =
      "https://makeup-api.herokuapp.com/api/v1/products.json?brand=maybelline";

  Future<List<ProductModel>> getItems() async {
    final response = await http.get(Uri.parse(apiUrl));

    if (response.statusCode == 200) {
      final List<dynamic> jsonResponse =
          json.decode(response.body) as List<dynamic>;
      return jsonResponse
          .map((item) => ProductModel.fromJson(item as Map<String, dynamic>))
          .toList();
    } else {
      throw Exception('Failed to load data (${response.statusCode})');
    }
  }
}
