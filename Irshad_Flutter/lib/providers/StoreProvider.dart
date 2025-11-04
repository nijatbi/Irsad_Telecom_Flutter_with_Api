import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:http/http.dart' as http;
import 'package:my_irsad_template_last/models/Tienda.dart';
import 'package:my_irsad_template_last/services/ApiServices.dart';

class StoreProvider with ChangeNotifier {
  List<Tienda> stores = [];

  Future<void> getOnlyBaku() async {
    try {
      var apiData = await Apiservice.getonLyBakuTienda();
      print(apiData);
      notifyListeners();
      stores.clear();
      stores.addAll(apiData);
      notifyListeners();
    } catch (e) {
      print("Xəta: $e");
    }
  }

  Future<void> getwithStatucCodeTienda(int statusCode) async {
    final response = await http.post(
      Uri.parse("${Apiservice.baseURL}/Tienda/GetLocation/$statusCode"),
      headers: {"Content-Type": "application/json"},
    );

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      var datas = data.map((json) => Tienda.fromJson(json)).toList();

      print(datas);

      stores.clear();
      stores.addAll(datas);
      notifyListeners();
    } else {
      throw Exception("API error: ${response.statusCode}");
    }
  }
}
