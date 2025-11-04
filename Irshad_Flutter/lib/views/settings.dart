import 'package:flutter/material.dart';
import 'package:jwt_decoder/jwt_decoder.dart';
import 'package:my_irsad_template_last/services/AuthServices.dart';

class SettingView extends StatefulWidget {
  const SettingView({super.key});

  @override
  State<SettingView> createState() => _SettingViewState();
}

class _SettingViewState extends State<SettingView> {
  var bolmeler = [
    'Müqayisə',
    'Kampaniyalar',
    'Mağazalar',
    'Outlet',
    'Yalnız onlayn məhsullar',
    'İrşad TV',
  ];
  var iconBolmeler = [
    Icons.compare_outlined,
    Icons.campaign_sharp,
    Icons.store,
    Icons.outlet,
    Icons.book_online_rounded,
    Icons.video_collection_sharp,
    Icons.video_collection_sharp,
  ];

  var tenzimlemeler = [
    "Order",
    "Dil secimi",
    "destek",
    "Sual-cavab",
    "Bildirisler",
  ];
  String phone = '';
  String returnToken = '';
  @override
  void initState() {
    super.initState();
    decodeToken();
    loadToken();
  }

  Future<void> decodeToken() async {
    var token = await Authservices.getToken();
    if (token != null && token.isNotEmpty) {
      Map<String, dynamic> decodedToken = JwtDecoder.decode(token);
      setState(() {
        phone = decodedToken["Phone"] ?? '';
      });
    }
  }

  Future<void> loadToken() async {
    var token = await Authservices.getToken();
    if (token == null) {
      setState(() {
        returnToken = '';
      });
    } else {
      setState(() {
        returnToken = token;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(centerTitle: true, title: Text('Hesab və tənzimləmələr')),

      body: Container(
        color: const Color.fromARGB(255, 231, 228, 228),
        width: double.infinity,
        height: MediaQuery.of(context).size.height,
        child: SingleChildScrollView(
          child: Column(
            children: [
              returnToken != ''
                  ? GestureDetector(
                      child: Card(
                        elevation: 3,

                        child: ListTile(
                          contentPadding: EdgeInsets.all(10),
                          leading: CircleAvatar(
                            backgroundColor: const Color.fromARGB(
                              255,
                              197,
                              108,
                              138,
                            ),
                            child: Icon(Icons.person, size: 20),
                          ),
                          title: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "Ad, soyad",
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                phone,
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w400,
                                ),
                              ),
                            ],
                          ),
                          trailing: Icon(
                            Icons.keyboard_arrow_right_outlined,
                            size: 20,
                          ),
                        ),
                      ),
                      onTap: () {
                        Navigator.pushNamed(context, '/hesab');
                      },
                    )
                  : GestureDetector(
                      onTap: () {
                        Navigator.pushNamed(context, '/login');
                      },
                      child: Card(
                        elevation: 3,
                        child: ListTile(
                          leading: Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.green,
                            ),
                            child: Icon(Icons.person, color: Colors.white),
                          ),
                          title: Text(
                            'Daxil ol',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                          subtitle: Text(
                            'Şəxsi kabinetə keçid et',
                            style: TextStyle(fontSize: 12),
                          ),
                          trailing: Icon(
                            Icons.arrow_right_sharp,
                            color: Color.fromARGB(255, 185, 183, 183),
                          ),
                        ),
                      ),
                    ),

              Card(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: EdgeInsetsGeometry.only(top: 10, left: 20),
                      child: Text(
                        'Digər bölmələr',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: Colors.grey,
                        ),
                      ),
                    ),
                    ListView.builder(
                      itemBuilder: (context, index) {
                        return GestureDetector(
                          onTap: () => {
                            if (bolmeler[index] == 'Mağazalar')
                              {Navigator.pushNamed(context, '/Magazalar')}
                            else if (bolmeler[index] == 'Kampaniyalar')
                              {Navigator.pushNamed(context, '/Kampaniyalar')}
                            else if (bolmeler[index] == 'hesab')
                              {Navigator.pushNamed(context, '/hesab')}
                            else if (bolmeler[index] == 'İrşad TV')
                              {Navigator.pushNamed(context, '/videos')}
                            else if (bolmeler[index] == 'Outlet')
                        {Navigator.pushNamed(context, '/outlet')}
                          },
                          child: ListTile(
                            leading: Icon(iconBolmeler[index]),
                            title: Text(
                              bolmeler[index],
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w400,
                              ),
                            ),
                            trailing: Icon(Icons.arrow_right),
                          ),
                        );
                      },
                      itemCount: bolmeler.length,
                      shrinkWrap: true, // ölçünü içindəkilərə görə alır
                      physics:
                          NeverScrollableScrollPhysics(), // ayrıca scroll olmasın
                    ),
                  ],
                ),
              ),
              Card(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: EdgeInsetsGeometry.only(top: 10, left: 20),
                      child: Text(
                        'Tənzimləmələr',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: Colors.grey,
                        ),
                      ),
                    ),
                    ListView.builder(
                      itemCount: tenzimlemeler.length,
                      itemBuilder: (context, index) {
                        return GestureDetector(
                          onTap: () {
                            if (tenzimlemeler[index] == 'Order') {
                              Navigator.pushNamed(context, '/Order');
                            } else if (tenzimlemeler[index] == 'Sual-cavab') {
                              Navigator.pushNamed(context, '/sual-cavab');
                            }
                          },
                          child: ListTile(
                            leading: Icon(Icons.person),
                            title: Text(
                              tenzimlemeler[index],
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w400,
                              ),
                            ),
                            trailing: Icon(Icons.arrow_right),
                          ),
                        );
                      },
                      shrinkWrap: true, // ölçünü içindəkilərə görə alır
                      physics:
                          NeverScrollableScrollPhysics(), // ayrıca scroll olmasın
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
