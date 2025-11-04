import 'package:flutter/material.dart';

class Homecategroylist extends StatefulWidget {
  const Homecategroylist({super.key});

  @override
  State<Homecategroylist> createState() => _HomecategroylistState();
}

class _HomecategroylistState extends State<Homecategroylist> {
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(bottom: 30),
      padding: EdgeInsets.only(top: 20, left: 10, bottom: 10, right: 10),
      width: MediaQuery.of(context).size.width,
      height: 220,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Kateqoriyalar',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),

              Row(
                mainAxisSize: MainAxisSize.min,
                children: const [
                  Text(
                    "Bütün kateqoriyalar ",
                    style: TextStyle(fontSize: 20, color: Colors.grey),
                  ),
                  Icon(
                    Icons.keyboard_arrow_right_rounded,
                    size: 20,
                    color: Colors.grey,
                  ),
                ],
              ),
            ],
          ),
          Container(
            height: 140,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemBuilder: (context, index) {
                return Container(
                  width: 150,
                  height: 120,
                  margin: EdgeInsets.only(right: 15, top: 20),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    children: [
                      Container(
                        width: double.infinity,
                        height: 60,
                        decoration: BoxDecoration(
                          color: (index + 1) % 3 == 0
                              ? Colors.blueGrey
                              : (index + 1) % 2 == 0
                              ? Colors.orange
                              : Colors.green,
                          borderRadius: BorderRadius.only(
                            topLeft: Radius.circular(10),
                            topRight: Radius.circular(10),
                          ),
                        ),
                        child: Center(
                          child: Padding(
                            padding: const EdgeInsets.all(10.0),
                            child: Text(
                              'Boyuk meiset texnikasi',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w500,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ),
                      Container(
                        width: double.infinity,
                        height: 60,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.only(
                            bottomLeft: Radius.circular(10),
                            bottomRight: Radius.circular(10),
                          ),
                          image: DecorationImage(
                            image: AssetImage(
                              'assets/images/maxresdefault.jpg',
                            ),
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
              itemCount: 10,
            ),
          ),
        ],
      ),
    );
  }
}
