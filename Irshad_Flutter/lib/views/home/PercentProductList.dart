import 'package:my_irsad_template_last/providers/ProductProvider.dart';
import 'package:my_irsad_template_last/views/home/PercentProductItem.dart';
import 'package:provider/provider.dart';

import 'package:flutter/material.dart';

class Percentproductlist extends StatefulWidget {
  const Percentproductlist({super.key});

  @override
  State<Percentproductlist> createState() => _PercentproductlistState();
}

class _PercentproductlistState extends State<Percentproductlist> {
  @override
  Widget build(BuildContext context) {
    final productProvider = Provider.of<ProductProvider>(context);

    return Container(
      height: 450,
      margin: const EdgeInsets.only(top: 20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.3),
            spreadRadius: 2,
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.all(16.0),
            child: Text(
              'Endirimli məhsullar',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ),

          Expanded(
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: productProvider.products.length,
              itemBuilder: (context, index) {
                final product = productProvider.products[index];
                return Container(
                  width: 200, // item width
                  margin: const EdgeInsets.only(left: 10, right: 10),
                  child: Percentproductitem(product: product),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
