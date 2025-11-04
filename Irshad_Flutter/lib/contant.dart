import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class ConstantData {
  static Color baseColor = Colors.blueGrey.shade50;
  static Widget staticAppBar(title, context) {
    return (Container(
      color: Colors.white,
      child: Padding(
        padding: EdgeInsets.all(10),

        child: Row(
          children: [
            GestureDetector(
              onTap: () => Navigator.pop(context),
              child: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color.fromARGB(255, 218, 232, 239),
                ),
                child: Icon(Icons.arrow_back_ios_new, size: 17),
              ),
            ),
            Container(
              margin: EdgeInsets.only(left: 110),
              child: Text(
                '${title}',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500),
              ),
            ),
          ],
        ),
      ),
    ));
  }
}
