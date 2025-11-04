import 'package:flutter/material.dart';
import 'package:my_irsad_template_last/models/Product.dart';
import 'package:my_irsad_template_last/providers/ProductProvider.dart';
import 'package:my_irsad_template_last/views/home/PercentProductItem.dart';
import 'package:provider/provider.dart';

class Copyproduct extends StatefulWidget {
  final Product product;

  const Copyproduct({required this.product, super.key});

  @override
  State<Copyproduct> createState() => _CopyproductState();
}

class _CopyproductState extends State<Copyproduct> {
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
          Expanded(
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: productProvider.products.length,
              itemBuilder: (context, index) {
                final product = productProvider.products[index];
                return Percentproductitem(product: product);
              },
            ),
          ),
        ],
      ),
    );
  }
}
