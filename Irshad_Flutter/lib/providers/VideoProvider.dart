import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:my_irsad_template_last/models/VideoBlog.dart';
import 'package:my_irsad_template_last/services/ApiServices.dart';
import 'package:http/http.dart' as http;

class Videoprovider extends ChangeNotifier {
  List<Videoblog> videos = [];

  Future<void> getAllVideos() async {
    try {
      final response = await http.get(
        Uri.parse("${Apiservice.baseURL}/VideoBlog/GetAll"),
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        final List<Videoblog> returnData = data
            .map((json) => Videoblog.fromJson(json))
            .toList();
        videos.clear();
        notifyListeners();
        videos.addAll(returnData);
        print(videos);
        notifyListeners();
      } else {
        print("Server error: ${response.statusCode}");
      }
    } catch (e) {
      print("Xeta: $e");
    }
  }
}
