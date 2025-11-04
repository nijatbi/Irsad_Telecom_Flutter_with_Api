import 'dart:io';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:jwt_decoder/jwt_decoder.dart';
import 'package:my_irsad_template_last/main.dart';
import 'package:my_irsad_template_last/services/ApiServices.dart';
import 'package:my_irsad_template_last/services/AuthServices.dart';


class Accountpage extends StatefulWidget {
  const Accountpage({super.key});

  @override
  State<Accountpage> createState() => _AccountpageState();
}

class _AccountpageState extends State<Accountpage> {
  var bolmeler = [
    'Kredit limitini oyren',
    'Menim hesabim',
    'aLIS-VERIS TARIXCESI',
    'Qebz tarixcesi',
    'Promokod',
    'Kreditini ode',
    'Servis merkezi',
    'Bonus hesabim',
    'Cixis et',
    'Hesabi sil',
  ];
  var iconlar = [
    Icon(Icons.credit_card),
    Icon(Icons.person),
    Icon(Icons.credit_score_rounded),
    Icon(Icons.panorama_horizontal_select_outlined),
    Icon(Icons.code_sharp),
    Icon(Icons.code_sharp),
    Icon(Icons.code_sharp),
    Icon(Icons.code_sharp),
    Icon(Icons.logout),
    Icon(Icons.clear),
  ];
  String phone = '';

  File? _image;

  final ImagePicker _picker = ImagePicker();

  Future<void> loadPhotoOnGalery() async {
    await Authservices.deleteToken();
    // final XFile? pickedFile = await _picker.pickImage(
    //   source: ImageSource.gallery,
    // );

    // if (pickedFile != null) {
    //   setState(() {
    //     _image = File(pickedFile.path);
    //   });
    // }
  }

  Future<Map<String, dynamic>> loadToken() async {
    try {
      var token = await Authservices.getToken();
      Map<String, dynamic> decodedToken = JwtDecoder.decode(token!);
      setState(() {
        phone = decodedToken["Phone"];
      });
      return decodedToken;
    } catch (e) {
      throw Exception("Token decoding failed: $e");
    }
  }

  Future<void> deleteUser() async {
    var data = await loadToken();

    final response = await http.delete(
      Uri.parse(
        "${Apiservice.baseURL}/account/deleteUser?userId=${data["Id"]}",
      ),
      headers: {"Content-Type": "application/json"},
    );
    if (response.statusCode == 200) {
      await Authservices.deleteToken();
      setState(() {});
      print(response.body);
    } else {
      throw Exception("Eror : ${response}");
    }
  }

  Future<void> logOutUser() async {
    await Authservices.deleteToken();
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => const MyApp()),
      (Route<dynamic> route) => false,
    );
  }

  @override
  void initState() {
    super.initState();
    loadToken();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        appBar: AppBar(
          centerTitle: true,
          backgroundColor: Colors.white,
          leading: Padding(
            padding: const EdgeInsets.only(
              top: 4.0,
              left: 8.0,
            ), // yuxarı və soldan aralıq
            child: GestureDetector(
              onTap: () {
                Navigator.pop(context);
              },
              child: Container(
                width: 35, // ikonun eni
                height: 35, // ikonun hündürlüyü
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white,
                ),
                child: Icon(
                  Icons.arrow_back_ios,
                  size: 22, //
                ),
              ),
            ),
          ),
          title: Text(
            'Şəxsi kabinet',
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.w500),
          ),
        ),
        backgroundColor: Color.fromARGB(255, 206, 208, 213),
        body: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Container(
                width: MediaQuery.of(context).size.width,
                height: 200,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(20),
                    bottomRight: Radius.circular(20),
                  ),
                  color: Colors.white,
                ),
                child: Center(
                  child: Column(
                    children: [
                      Stack(
                        children: [
                          Padding(
                            padding: EdgeInsetsGeometry.only(top: 30),
                            child: GestureDetector(
                              onTap: () {
                                loadPhotoOnGalery();
                              },
                              child: Container(
                                width: 70,
                                height: 70,
                                decoration: BoxDecoration(
                                  color: Color.fromARGB(255, 206, 208, 213),
                                  shape: BoxShape.circle,
                                  image: _image != null
                                      ? DecorationImage(
                                          image: FileImage(_image!),
                                          fit: BoxFit.cover,
                                        )
                                      : null,
                                ),
                                child: _image != null
                                    ? null
                                    : Icon(Icons.person, color: Colors.white),
                              ),
                            ),
                          ),
                          Positioned(
                            bottom: 0,
                            right: 0,
                            child: Container(
                              width: 20,
                              height: 20,

                              decoration: BoxDecoration(
                                color: Colors.green,
                                shape: BoxShape.circle,
                              ),
                              child: Center(
                                child: Text(
                                  '+',
                                  style: TextStyle(
                                    fontSize: 15,
                                    color: Colors.black,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 20),
                      Text(
                        'Ad, soyad',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 17,
                        ),
                      ),
                      Text('${phone}', style: TextStyle(fontSize: 14)),
                    ],
                  ),
                ),
              ),
            ),

            SliverToBoxAdapter(
              child: Card(
                margin: EdgeInsets.symmetric(horizontal: 0, vertical: 8),
                color: Colors.white,
                elevation: 3,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(top: 10, left: 15),
                      child: Text(
                        'Diger bolmeler',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    SizedBox(height: 10),
                    ...List.generate(bolmeler.length, (index) {
                      return Column(
                        children: [
                          ListTile(
                            leading: iconlar[index],
                            title: Text(
                              bolmeler[index],
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w400,
                              ),
                            ),
                            trailing: Icon(
                              Icons.keyboard_arrow_right_outlined,
                              size: 22,
                            ),
                            onTap: () async {
                              if (index == 1) {
                                Navigator.pushNamed(context, '/myprofile');
                              }
                              if (bolmeler[index] == "Hesabi sil") {
                                await deleteUser();
                                Navigator.pushAndRemoveUntil(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => const MyApp(),
                                  ),
                                  (Route<dynamic> route) => false,
                                );
                              } else if (bolmeler[index] == "Cixis et") {
                                await logOutUser();
                              }
                              // burda klik eventini yaza bilərsən
                            },
                          ),
                        ],
                      );
                    }),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
