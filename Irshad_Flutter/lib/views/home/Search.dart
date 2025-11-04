import 'package:flutter/material.dart';
import 'package:my_irsad_template_last/models/Product.dart';
import 'package:my_irsad_template_last/views/home/PercentProductItem.dart';

class SearchPage extends SearchDelegate<Product> {
  final List<Product> products;
  SearchPage(this.products);

  @override
  List<Widget>? buildActions(BuildContext context) => [
    IconButton(onPressed: () => query = '', icon: const Icon(Icons.clear)),
  ];

  @override
  Widget? buildLeading(BuildContext context) => IconButton(
    onPressed: () => Navigator.pop(context),
    icon: const Icon(Icons.arrow_back_ios_new),
  );

  @override
  Widget buildResults(BuildContext context) {
    final results = products
        .where((x) => x.name.toLowerCase().contains(query.toLowerCase()))
        .toList();

    return Column(
      children: [
        Container(
          width: double.infinity,
          height: 60,
          padding: const EdgeInsets.all(20),
          color: Colors.white,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: const [
              Text(
                'Məhsullar üzrə axtarış',
                style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
              ),
              Icon(
                Icons.format_list_bulleted_rounded,
                size: 25,
                color: Colors.black,
              ),
            ],
          ),
        ),
        Expanded(
          child: GridView.builder(
            padding: const EdgeInsets.all(8),
            itemCount: results.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 8,
              crossAxisSpacing: 8,
              childAspectRatio: 0.52,
            ),
            itemBuilder: (context, index) {
              return Percentproductitem(product: results[index]);
            },
          ),
        ),
      ],
    );
  }

  @override
  Widget buildSuggestions(BuildContext context) {
    return Column(
      children: [
        Container(
          width: double.infinity,
          height: 60,
          padding: const EdgeInsets.all(20),
          color: Colors.white,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Məhsullar üzrə axtarış',
                style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
              ),
              SizedBox(width: 10),
              Icon(
                Icons.format_list_bulleted_rounded,
                size: 25,
                color: Colors.black,
              ),
            ],
          ),
        ),
        Expanded(
          child: GridView.builder(
            padding: const EdgeInsets.all(8),
            itemCount: products.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 8,
              crossAxisSpacing: 8,
              childAspectRatio: 0.52,
            ),
            itemBuilder: (context, index) {
              return Percentproductitem(product: products[index]);
            },
          ),
        ),
      ],
    );
  }
}
