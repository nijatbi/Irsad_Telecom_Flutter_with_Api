import 'package:flutter/material.dart';
import 'package:http/retry.dart';
import 'package:my_irsad_template_last/models/BasketProduct.dart';
import 'package:my_irsad_template_last/providers/FeaturesProvider.dart';

import 'package:provider/provider.dart';

class Basketproductitem extends StatefulWidget {
  final Basketproduct product;
  const Basketproductitem({required this.product, super.key});

  @override
  State<Basketproductitem> createState() => _BasketproductitemState();
}

class _BasketproductitemState extends State<Basketproductitem> {
  bool light = true;

  @override
  Widget build(BuildContext context) {
    final storeProvider = Provider.of<FeaturesProvider>(context);
    return Container(
      margin: const EdgeInsets.only(bottom: 30),
      padding: const EdgeInsets.all(15),
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(15),
        color: Colors.white,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min, // <--- burada düzəliş
        children: [
          Stack(
            children: [
              Container(
                width: double.infinity,
                height: 250,
                decoration: BoxDecoration(
                  image: DecorationImage(
                    image: NetworkImage(
                      'http://10.0.2.2:5126/product/${widget.product.imageUrl}',
                    ),

                    fit: BoxFit.contain,
                  ),
                ),
              ),
              Positioned(
                top: 10,
                right: 10,
                child: Container(
                  width: 35,
                  height: 35,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.blueGrey.withOpacity(0.2),
                  ),
                  child: Icon(Icons.delete, size: 19, color: Colors.black),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            widget.product.categoryName,
            style: TextStyle(fontSize: 13, color: Colors.grey),
          ),
          Text(
            widget.product.name,
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
          ),
          const SizedBox(height: 15),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              color: Colors.orangeAccent.withOpacity(0.3),
            ),
            child: const Text(
              '1030 AZN nagd alisda endirim',
              style: TextStyle(color: Colors.deepOrange),
            ),
          ),
          SizedBox(height: 15),
          Text(
            'Stokda var - Mehdud sayda',
            style: TextStyle(color: Colors.deepOrangeAccent, fontSize: 15),
          ),
          SizedBox(height: 15),
          Row(
            children: [
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${widget.product.pricePersent != null ? ((widget.product.price - (widget.product.price * widget.product.pricePersent! / 100)).toStringAsFixed(1)) : ''} AZN',
                      style: TextStyle(
                        decoration: TextDecoration.lineThrough,
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      '${widget.product.price} AZN',
                      style: TextStyle(
                        color: Colors.green,
                        fontWeight: FontWeight.bold,
                        fontSize: 17,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        IconButton(
                          onPressed: () async {
                            await storeProvider.DecrementBaksetProductCount(
                              widget.product.id,
                            );
                            setState(() {});
                          },
                          icon: Icon(Icons.remove),
                        ),
                        Container(
                          width: 50,
                          height: 40,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              width: 1,
                              color: Colors.grey.withOpacity(0.4),
                            ),
                          ),
                          child: Center(
                            child: Text(
                              "${widget.product.count}",
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                        IconButton(
                          onPressed: () async {
                            await storeProvider.IncrementBaksetProductCount(
                              widget.product.id,
                            );
                          },
                          icon: Icon(Icons.add),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const Divider(),
          Center(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const Text(
                  'Nağd al',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                const SizedBox(width: 10),
                Switch(
                  inactiveThumbColor: Colors.deepOrangeAccent,
                  thumbColor: MaterialStateProperty.all(Colors.white),
                  activeColor: Colors.green,
                  inactiveTrackColor: Colors.deepOrange.withOpacity(0.5),
                  value: light,
                  onChanged: (bool value) {
                    setState(() {
                      light = value;
                    });
                  },
                ),
                const SizedBox(width: 10),
                const Text(
                  'Hissə-hissə al',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
