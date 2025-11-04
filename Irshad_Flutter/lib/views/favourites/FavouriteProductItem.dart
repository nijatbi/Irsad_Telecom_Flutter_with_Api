import 'package:flutter/material.dart';
import 'package:http/retry.dart';
import 'package:my_irsad_template_last/models/Favourite.dart';
import 'package:my_irsad_template_last/models/Product.dart';
import 'package:my_irsad_template_last/providers/FeaturesProvider.dart';
import 'package:my_irsad_template_last/providers/ProductProvider.dart';
import 'package:my_irsad_template_last/views/basket/BasketProducts.dart';

import 'package:provider/provider.dart';

class Favouriteproductitem extends StatefulWidget {
  final FavouriteProduct product;

  Favouriteproductitem({required this.product, Key? key})
    : super(key: ValueKey<int>(product.id));

  @override
  State<Favouriteproductitem> createState() => _FavouriteproductitemState();
}

class _FavouriteproductitemState extends State<Favouriteproductitem> {
  bool checkInBasket(int productId) {
    final products = Provider.of<FeaturesProvider>(
      context,
      listen: false,
    ).basketProducts;
    return products.any((p) => p.id == productId);
  }

  Product returnProduct() {
    final products = Provider.of<ProductProvider>(
      context,
      listen: false,
    ).products;
    var finalProduct = products.firstWhere(
      (p) => p.id == widget.product.id,
      orElse: () => Product(
        id: widget.product.id,
        name: widget.product.name,
        price: widget.product.price,
        isDeleted: false,
        categoryName: widget.product.categoryName,
        count: 1,
        commentCount: 0,
        productCode: 0,
        isFAvourite: true,
      ),
    );

    return finalProduct;
  }

  // @override
  // void initState() {
  //   super.initState();
  //   returnProduct();
  // }

  @override
  Widget build(BuildContext context) {
    final storeProvider = Provider.of<FeaturesProvider>(context);

    return GestureDetector(
      onTap: () {
        Navigator.pushNamed(
          context,
          '/productDetail',
          arguments: returnProduct(),
        );
      },
      child: (Container(
        margin: const EdgeInsets.only(bottom: 8),

        width: MediaQuery.of(context).size.width,
        height: 300,
        color: Colors.white,
        child: Row(
          children: [
            Expanded(
              flex: 1,
              child: Container(
                width: double.infinity,
                height: double.infinity,
                child: Padding(
                  padding: const EdgeInsets.only(left: 8, right: 8, top: 8),
                  child: Column(
                    children: [
                      Expanded(
                        flex: 1,
                        child: Container(
                          width: double.infinity,
                          height: 200,
                          decoration: BoxDecoration(
                            border: Border.all(width: 1, color: Colors.grey),
                            image: DecorationImage(
                              fit: BoxFit.contain,
                              image: NetworkImage(
                                'http://10.0.2.2:5126/product/${widget.product.imageUrl}',
                              ),
                            ),
                          ),
                        ),
                      ),
                      Expanded(flex: 3, child: Container()),
                    ],
                  ),
                ),
              ),
            ),
            Expanded(
              flex: 3,
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: Container(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${widget.product.categoryName}',
                        style: TextStyle(fontSize: 13),
                      ),
                      Text(
                        '${widget.product.name}',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 10),

                      Row(
                        children: [
                          Icon(Icons.star, color: Colors.grey, size: 19),
                          Icon(Icons.star, color: Colors.grey, size: 19),
                          Icon(Icons.star, color: Colors.grey, size: 19),
                          Icon(Icons.star, color: Colors.grey, size: 19),
                          Icon(Icons.star, color: Colors.grey, size: 19),

                          SizedBox(width: 20),
                          Icon(
                            Icons.messenger_sharp,
                            color: Colors.grey,
                            size: 19,
                          ),
                          Text('0', style: TextStyle(fontSize: 15)),
                        ],
                      ),
                      SizedBox(height: 15),

                      Container(
                        padding: EdgeInsets.only(
                          top: 8,
                          bottom: 8,
                          left: 12,
                          right: 12,
                        ),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(10),
                          color: Colors.orangeAccent.withOpacity(0.3),
                        ),
                        child: Text(
                          '${(widget.product.price / 20).toStringAsFixed(0)} AZN nagd alisda endirim',
                          style: TextStyle(color: Colors.deepOrange),
                        ),
                      ),
                      SizedBox(height: 15),
                      Container(
                        child: Text(
                          'Stokda var - Mehdud sayda',
                          style: TextStyle(
                            color: Colors.deepOrangeAccent,
                            fontSize: 15,
                          ),
                        ),
                      ),
                      SizedBox(height: 10),
                      Container(
                        child: Row(
                          children: [
                            Text(
                              widget.product.pricePersent != null
                                  ? ((widget.product.price -
                                            (widget.product.price *
                                                widget.product.pricePersent! /
                                                100))
                                        .toStringAsFixed(1))
                                  : '',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            SizedBox(width: 10),
                            Text(
                              '${widget.product.price}',
                              style: TextStyle(
                                fontSize: 16,
                                color: Colors.grey,
                                decoration: TextDecoration.lineThrough,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: 15),
                      Row(
                        children: [
                          GestureDetector(
                            onTap: () async {
                              await Future.delayed(Duration(seconds: 1));
                              storeProvider.addProductToFavourite(
                                widget.product.id,
                              );
                            },
                            child: Icon(
                              Icons.favorite,
                              color: Colors.red,
                              size: 25,
                            ),
                          ),
                          SizedBox(width: 10),
                          Icon(Icons.scale, size: 25, color: Colors.black),
                          SizedBox(width: 20),
                          SizedBox(
                            height: 40,
                            width: 200,
                            child: ElevatedButton(
                              onPressed: () async {
                                if (checkInBasket(widget.product.id)) {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => Basketproducts(),
                                    ),
                                  );
                                } else {
                                  storeProvider.AddToBasket(widget.product.id);
                                }
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor:
                                    checkInBasket(widget.product.id)
                                    ? Colors.orange
                                    : Colors.green,
                              ),
                              child: Text(
                                checkInBasket(widget.product.id)
                                    ? 'Səbətə keç'
                                    : 'Səbətə əlavə et',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      )),
    );
  }
}
