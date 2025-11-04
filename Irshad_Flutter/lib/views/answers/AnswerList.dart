import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:my_irsad_template_last/contant.dart';
import 'package:my_irsad_template_last/models/Answer.dart';
import 'package:my_irsad_template_last/services/ApiServices.dart';

class Answerlist extends StatefulWidget {
  const Answerlist({super.key});

  @override
  State<Answerlist> createState() => _AnswerlistState();
}

class _AnswerlistState extends State<Answerlist> {
  final List<String> titles = [
    'Bütün suallar',
    'Filiallar üzrə',
    'Satış üzrə',
    'Mobil telefonlar üzrə',
  ];
  @override
  void initState() {
    super.initState();
    getAllAnswer(0, 10);
  }

  int _selectedIndex = 0;
  Future<List<Answer>> getAllAnswer(int status, int num) async {
    final url = Uri.parse(
      "${Apiservice.baseURL}/Answer/GetAnswerWithStatusCode/$status/$num",
    );

    try {
      final response = await http.get(url);

      print("URL: $url"); // Debug üçün
      print("HTTP Status: ${response.statusCode}");

      if (response.statusCode == 200) {
        final List<dynamic> jsonData = jsonDecode(response.body);
        print(jsonData);
        return jsonData.map((item) => Answer.fromJson(item)).toList();
      } else {
        print("Xəta: ${response.statusCode}");
        print("Mesaj: ${response.body}");
        return [];
      }
    } catch (e) {
      print("API çağırışında xəta: $e");
      return [];
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: GestureDetector(
          onTap: () => Navigator.pop(context),
          child: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: ConstantData.baseColor,
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.arrow_back_ios_new, size: 18),
          ),
        ),
        title: const Text(
          'Sual-Cavab',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 19),
        ),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      body: Column(
        children: [
          SizedBox(
            height: 60,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: titles.length,
              itemBuilder: (context, index) {
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: ChoiceChip(
                    label: Text(titles[index], style: TextStyle(fontSize: 15)),
                    selected: _selectedIndex == index,
                    selectedColor: Colors.orange,
                    onSelected: (val) async {
                      setState(() {
                        _selectedIndex = index;
                      });
                      if (_selectedIndex == 0) {
                        await getAllAnswer(0, 10);
                      } else {
                        await getAllAnswer(_selectedIndex, 10);
                      }
                    },
                  ),
                );
              },
            ),
          ),

          Expanded(
            child: FutureBuilder<List<Answer>>(
              future: getAllAnswer(_selectedIndex, 10),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                } else if (snapshot.hasError) {
                  return Center(child: Text('Xəta: ${snapshot.error}'));
                } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return const Center(child: Text('Məlumat tapılmadı'));
                } else {
                  final answer = snapshot!.data;
                  return ListView.builder(
                    itemCount: answer!.length,
                    itemBuilder: (context, index) {
                      return Container(
                        margin: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.1),
                              blurRadius: 6,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: ExpansionTile(
                          shape: RoundedRectangleBorder(
                            side: BorderSide.none,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          collapsedShape: RoundedRectangleBorder(
                            side: BorderSide.none,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          title: Text(
                            '${answer[index].title}',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                            ),
                          ),
                          children: [
                            Padding(
                              padding: const EdgeInsets.all(15.0),
                              child: Text(
                                '${answer[index].description}',
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w400,
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  );
                }
              },
            ),
          ),
        ],
      ),
    );
  }
}
