import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:my_irsad_template_last/models/Product.dart';
import 'package:my_irsad_template_last/services/ApiServices.dart';

class ProductProvider extends ChangeNotifier {
  List<Product> products = [];
  Future<void> getAll() async {
    var response = await http.get(
      Uri.parse("${Apiservice.baseURL}/product/getall"),
    );
    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);

      var listProducts = data.map((json) => Product.fromJson(json)).toList();
      products.clear();
      notifyListeners();
      products.addAll(listProducts);
      notifyListeners();
    } else {
      print(response.body);
    }
  }
}
