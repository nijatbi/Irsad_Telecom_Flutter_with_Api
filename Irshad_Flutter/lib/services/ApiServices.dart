import 'dart:convert';
import 'dart:ffi';

import 'package:http/http.dart' as http;
import 'package:my_irsad_template_last/models/Tienda.dart';
import 'package:my_irsad_template_last/services/AuthServices.dart';

import '../models/Kampaniya.dart';

class Apiservice {
  static const String baseURL = 'http://10.0.2.2:5126/api';
  static Future<bool> sendContact({required String message}) async {
    final response = await http.post(
      Uri.parse("${baseURL}/contact/sendOrderMobile?mesage=$message"),
      headers: {"Content-Type": "application/json"},
    );

    if (response.statusCode == 200) {
      return true;
    } else {
      return false;
    }
  }

  static Future<List<Kampaniya>> GetAllKampaniya() async {
    final response = await http.get(Uri.parse("${baseURL}/kampaniya/GetAll"));
    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      print("Kampaniyalar : ${data}");
      return data.map((json) => Kampaniya.fromJson(json)).toList();
    } else {
      throw Exception("API error: ${response.statusCode}");
    }
  }

  Future<List<Tienda>> getStoryAll() async {
    final response = await http.get(Uri.parse("${baseURL}/Tienda/GetAll"));

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      print(data);
      return data.map((json) => Tienda.fromJson(json)).toList();
    } else {
      throw Exception("API error: ${response.statusCode}");
    }
  }

  static Future<String> registerUser(String number) async {
    final encodedNumber = Uri.encodeComponent(number);
    final response = await http.post(
      Uri.parse("${baseURL}/account/registerWithNumber?number=$encodedNumber"),
      headers: {"Content-Type": "application/json"},
    );

    if (response.statusCode == 200) {
      print(response.body);
      return response.body;
    } else {
      return '';
    }
  }

  static Future<String> getTokenFromApi(String phoneNumber, String otp) async {
    final body = jsonEncode({"phoneNumber": phoneNumber, "otp": otp});

    final response = await http.post(
      Uri.parse("${baseURL}/account/verify-otp"),
      headers: {"Content-Type": "application/json"},
      body: body,
    );
    if (response.statusCode == 200) {
      print(response.body);
      await Authservices.saveToken(jsonDecode(response.body)["token"]);
      print(jsonDecode(response.body)["token"]);
      return response.body;
    } else {
      print("API error: ${response.statusCode}");
      return '';
    }
  }

  static Future<List<Tienda>> getonLyBakuTienda() async {
    final response = await http.get(Uri.parse("${baseURL}/Tienda/OnlyBaki"));
    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      print(data);

      return data.map((json) => Tienda.fromJson(json)).toList();
    } else {
      throw Exception("API error: ${response.statusCode}");
    }
  }
}
