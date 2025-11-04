
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:my_irsad_template_last/models/Brand.dart';
import 'package:my_irsad_template_last/services/ApiServices.dart';

class BrandProvider extends ChangeNotifier{
  List<Brand> brands=[];

  Future<void> getAll() async{
    var response=await http.get(Uri.parse("${Apiservice.baseURL}/brand/GetAll"));
      if(response.statusCode==200){
        final List<dynamic> datas=jsonDecode(response.body);
        var listBrand = datas.map((json) => Brand.fromJson(json)).toList();

        brands.clear();
        notifyListeners();
        brands.addAll(listBrand);
        notifyListeners();
        print(brands);
      }
      else{
        print(response.body);
      }
  }


}