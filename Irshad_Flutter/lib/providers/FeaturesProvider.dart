import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:jwt_decoder/jwt_decoder.dart';
import 'package:get_ip_address/get_ip_address.dart';

import 'package:get_ip_address/get_ip_address.dart'
    show IpAddressException, IpAddress;
import 'package:my_irsad_template_last/models/BasketProduct.dart';
import 'package:my_irsad_template_last/models/Favourite.dart';
import 'package:my_irsad_template_last/services/ApiServices.dart';
import 'package:my_irsad_template_last/services/AuthServices.dart';

class FeaturesProvider extends ChangeNotifier {
  String ipAdress = '';
  double totalPrice = 0;
  double totalPricePercent = 0;
  List<FavouriteProduct> products = [];
  List<Basketproduct> basketProducts = [];
  Future<void> getIpAddress() async {
    try {
      final response = await http.get(Uri.parse('https://api.ipify.org?format=json'));
      if (response.statusCode == 200) {
        final jsonData = jsonDecode(response.body);
        ipAdress = jsonData['ip'];
        print("✅ Public IP: $ipAdress");
        notifyListeners();
      } else {
        print("❌ IP almaq mümkün olmadı: ${response.body}");
      }
    } catch (e) {
      print("⚠️ IP alma xətası: $e");
    }
  }



  void addProductToFavourite(int productId) async {
    var token = await Authservices.getToken();
    var uri = Uri.parse("${Apiservice.baseURL}/MobileFavourite/addFavourite");
    var request = http.MultipartRequest('POST', uri);
    await getIpAddress();

    request.fields['ProductId'] = productId.toString();

    if (token == null) {
      request.fields['IpAdres'] = ipAdress;
    } else {
      Map<String, dynamic> decodedToken = JwtDecoder.decode(token);
      request.fields['EmailAdress'] = decodedToken['Email'];
    }

    var streamedResponse = await request.send();
    var response = await http.Response.fromStream(streamedResponse);

    if (response.statusCode == 200) {
      if (products.any((p) => p.id == productId)) {
        products.removeWhere((p) => p.id == productId);
      } else {
        await getAllProducts();
        notifyListeners();
      }
      notifyListeners();
    } else {
      print(response.body);
    }
  }

  Future<void> getAllProducts() async {
    var token = await Authservices.getToken();
    String? email;

    if (token != null) {
      email = JwtDecoder.decode(token)['Email'];
      var uri = Uri.parse(
        "${Apiservice.baseURL}/MobileFavourite/getallProductwithEmail",
      );
      var request = http.MultipartRequest('POST', uri);

      if (email != null) request.fields['email'] = email;

      var streamedResponse = await request.send();
      var response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(response.body);
        final List<dynamic> productsData = data['products'] ?? [];

        final List<FavouriteProduct> returnData = productsData
            .map((x) => FavouriteProduct.fromJson(x))
            .toList();

        products.clear();
        products.addAll(returnData);
        notifyListeners();

        print(products);
      } else {
        print("Xəta: ${response.body}");
      }
      return;
    } else {
      var uri = Uri.parse(
        "${Apiservice.baseURL}/MobileFavourite/getallProduct",
      );
      var request = http.MultipartRequest('POST', uri);

      if (ipAdress.isNotEmpty) request.fields['ipAdress'] = ipAdress;

      var streamedResponse = await request.send();
      var response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 200) {
        print("GetAllProducts: ${response.body}");
        final Map<String, dynamic> data = jsonDecode(response.body);
        final List<dynamic> productsData = data['products'] ?? [];

        final List<FavouriteProduct> returnData = productsData
            .map((x) => FavouriteProduct.fromJson(x))
            .toList();

        products.clear();
        products.addAll(returnData);
        notifyListeners();

        print(products);
      } else {
        print("Xəta: ${response.body}");
      }
      return;
    }
  }

  void AddToBasket(int productId) async {
    var token = await Authservices.getToken();
    var uri = Uri.parse(
      "${Apiservice.baseURL}/MobileBasket/AddProductToBasket",
    );
    var request = http.MultipartRequest('POST', uri);
    await getIpAddress();

    request.fields['ProductId'] = productId.toString();

    if (token == null) {
      request.fields['IpAdres'] = ipAdress;

      var streamedResponse = await request.send();
      var response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 200) {
        await getAllProductsOnBasket();
        notifyListeners();
      } else {
        print("IP ilə əlavə etmə xətası: ${response.body}");
      }
    } else {
      Map<String, dynamic> decodedToken = JwtDecoder.decode(token);
      request.fields['EmailAdress'] = decodedToken['Email'];

      var streamedResponse = await request.send();
      var response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 200) {
        if (basketProducts.any((p) => p.id == productId)) {
          basketProducts.removeWhere((p) => p.id == productId);
        } else {
          await getAllProductsOnBasket();
        }
        notifyListeners();
      } else {
        print("Email ilə əlavə etmə xətası: ${response.body}");
      }
    }
  }

  Future<void> getAllProductsOnBasket() async {
    var token = await Authservices.getToken();
    String? email;

    if (token != null) {
      email = JwtDecoder.decode(token)['Email'];
      var uri = Uri.parse("${Apiservice.baseURL}/MobileBasket/getallWithEMail");
      var request = http.MultipartRequest('POST', uri);

      if (email != null) request.fields['email'] = email;

      var streamedResponse = await request.send();
      var response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 200) {
        print("GetAllProductsOnBasketwITHeeMAIL: ${response.body}");
        final Map<String, dynamic> data = jsonDecode(response.body);
        final List<dynamic> productsData = data['products'] ?? [];

        final List<Basketproduct> returnData = productsData
            .map((x) => Basketproduct.fromJson(x))
            .toList();

        basketProducts.clear();
        basketProducts.addAll(returnData);
        notifyListeners();
        print(basketProducts);
      } else {
        print("Xəta: ${response.body}");
      }
      return;
    } else {
      var uri = Uri.parse(
        "${Apiservice.baseURL}/MobileBasket/getAllProductWithIp",
      );
      var request = http.MultipartRequest('POST', uri);

      if (ipAdress.isNotEmpty) request.fields['ipAdress'] = ipAdress;

      var streamedResponse = await request.send();
      var response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 200) {
        print("GetAllProductsOnBASKETwITHiP: ${response.body}");
        final Map<String, dynamic> data = jsonDecode(response.body);
        final List<dynamic> productsData = data['products'] ?? [];

        final List<Basketproduct> returnData = productsData
            .map((x) => Basketproduct.fromJson(x))
            .toList();

        basketProducts.clear();
        basketProducts.addAll(returnData);
        notifyListeners();

        print(products);
      } else {
        print("Xəta: ${response.body}");
      }
      return;
    }
  }

  Future<void> IncrementBaksetProductCount(int productId) async {
    var token = await Authservices.getToken();
    var uri = Uri.parse("${Apiservice.baseURL}/MobileBasket/increment");
    var request = http.MultipartRequest('POST', uri);
    request.fields['ProductId'] = productId.toString();

    if (token == null) {
      request.fields['IpAdres'] = ipAdress;

      var streamedResponse = await request.send();
      var response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 200) {
        await getAllProductsOnBasket();
        updateTotalPrice();
        updateTotalPricePercent();
        notifyListeners();
      } else {
        print("IP ilə əlavə etmə xətası: ${response.body}");
      }
    } else {
      Map<String, dynamic> decodedToken = JwtDecoder.decode(token);
      request.fields['EmailAdress'] = decodedToken['Email'];

      var streamedResponse = await request.send();
      var response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 200) {
        await getAllProductsOnBasket();
        updateTotalPrice();
        updateTotalPricePercent();
        notifyListeners();
      } else {
        print("Email ilə əlavə etmə xətası: ${response.body}");
      }
    }
  }

  Future<void> DecrementBaksetProductCount(int productId) async {
    var token = await Authservices.getToken();
    var uri = Uri.parse("${Apiservice.baseURL}/MobileBasket/decrement");
    var request = http.MultipartRequest('POST', uri);
    request.fields['ProductId'] = productId.toString();

    if (token == null) {
      request.fields['IpAdres'] = ipAdress;

      var streamedResponse = await request.send();
      var response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 200) {
        await getAllProductsOnBasket();
        updateTotalPrice();
        updateTotalPricePercent();
        notifyListeners();
      } else {
        print("IP ilə əlavə etmə xətası: ${response.body}");
      }
    } else {
      Map<String, dynamic> decodedToken = JwtDecoder.decode(token);
      request.fields['EmailAdress'] = decodedToken['Email'];

      var streamedResponse = await request.send();
      var response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 200) {
        await getAllProductsOnBasket();
        updateTotalPrice();
        updateTotalPricePercent();
        notifyListeners();
      } else {
        print("Email ilə əlavə etmə xətası: ${response.body}");
      }
    }
  }

  void updateTotalPrice() {
    double total = 0;
    for (var p in basketProducts) {
      double price = p.price.toDouble();
      int count = p.count;
      total += count * price;
    }
    totalPrice = total;
    notifyListeners();
  }

  void updateTotalPricePercent() {
    double total = 0;
    for (var p in basketProducts) {
      double pricePercent = p.pricePersent!.toDouble();
      double price = p.price;
      total += (price / pricePercent);
    }
    totalPricePercent = total;
    notifyListeners();
  }
}
