import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:hive_flutter/adapters.dart';
import 'package:http/http.dart' as http;
import 'package:jwt_decoder/jwt_decoder.dart';
import 'package:my_irsad_template_last/contant.dart';
import 'package:my_irsad_template_last/models/Product.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:my_irsad_template_last/providers/FeaturesProvider.dart';
import 'package:my_irsad_template_last/providers/ProductProvider.dart';
import 'package:my_irsad_template_last/services/ApiServices.dart';
import 'package:my_irsad_template_last/services/AuthServices.dart';
import 'package:my_irsad_template_last/views/home/PercentProductList.dart';
import 'package:my_irsad_template_last/views/products/CopyProduct.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';

class Productdetail extends StatefulWidget {
  final Product product;
  const Productdetail({required this.product, super.key});

  @override
  State<Productdetail> createState() => _ProductdetailState();
}

class _ProductdetailState extends State<Productdetail> {
  String? ipAdress;
  bool isFavorite = false;
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final productProvider = Provider.of<ProductProvider>(
        context,
        listen: false,
      );
      productProvider.getAll();
      checkIsfavourite(widget.product.id);
    });
  }

  @override
  void dispose() {
    checkIsfavourite(widget.product.id);
    super.dispose();
  }

  Future<void> checkIsfavourite(int productId) async {
    var token = await Authservices.getToken();
    var uri = Uri.parse(
      "${Apiservice.baseURL}/MobileFavourite/checkIsFavourite",
    );
    var request = http.MultipartRequest('POST', uri);

    if (token == null) {
      request.fields['ProductId'] = productId.toString();
      request.fields['IpAdres'] = ipAdress.toString();
    } else {
      Map<String, dynamic> decodedToken = JwtDecoder.decode(token);
      request.fields['ProductId'] = productId.toString();
      request.fields['EmailAdress'] = decodedToken['Email'];
    }

    var streamedResponse = await request.send();
    var response = await http.Response.fromStream(streamedResponse);
    if (response.statusCode == 200) {
      setState(() {
        isFavorite = jsonDecode(response.body);
      });
    } else {
      print(response.body);
    }
  }

  @override
  Widget build(BuildContext context) {
    var featuresProvider = Provider.of<FeaturesProvider>(context);

    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 231, 228, 228),
      body: Stack(
        children: [
          CustomScrollView(
            slivers: [
              SliverAppBar(
                pinned: true,
                backgroundColor: Colors.white,
                actions: [
                  GestureDetector(
                    onTap: () {
                      Share.share(
                        'https://example.com/product/123',
                        subject: 'Check out this product!',
                      );
                    },
                    child: Container(
                      width: 50,
                      height: 50,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: ConstantData.baseColor,
                      ),
                      child: Icon(Icons.share, size: 25, color: Colors.black),
                    ),
                  ),
                  SizedBox(width: 10),

                  Container(
                    width: 50,
                    height: 50,
                    child: Icon(Icons.scale, size: 25, color: Colors.black),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: ConstantData.baseColor,
                    ),
                  ),
                  SizedBox(width: 10),
                  GestureDetector(
                    onTap: () async {
                      setState(() {
                        isLoading = true;
                      });

                      await Future.delayed(const Duration(seconds: 2));
                      setState(() {
                        isFavorite = !isFavorite;
                        isLoading = false;
                      });
                      featuresProvider.addProductToFavourite(widget.product.id);
                    },
                    child: Container(
                      width: 50,
                      height: 50,
                      child: isLoading
                          ? const CircularProgressIndicator(strokeWidth: 1)
                          : Icon(
                              isFavorite
                                  ? Icons.favorite
                                  : Icons.favorite_outline_sharp,
                              color: isFavorite ? Colors.red : Colors.black,
                            ),
                    ),
                  ),
                ],
              ),
              SliverToBoxAdapter(child: _buildProductContent(context)),
              SliverToBoxAdapter(
                child: Column(
                  children: [
                    Container(
                      height: 50,
                      width: MediaQuery.of(context).size.width,
                      color: Colors.grey.withOpacity(0.1),
                    ),
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.all(Radius.circular(20)),
                      ),
                      width: MediaQuery.of(context).size.width,

                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(left: 20, top: 20),
                            child: Text(
                              'Benzer mehsullar',
                              style: TextStyle(
                                fontSize: 19,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          Copyproduct(product: widget.product),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          // Positioned(
          //   left: 0,
          //   right: 0,
          //   bottom: kBottomNavigationBarHeight + 10,
          //   child: Container(
          //     child: Row(
          //       children: [
          //         Column(
          //           children: [
          //             Text(
          //               '${widget.product.price}',
          //               style: TextStyle(
          //                 fontSize: 17,
          //                 decoration: TextDecoration.lineThrough,
          //               ),
          //             ),
          //             Text(
          //               '${(widget.product.price - widget.product.price / widget.product.pricePercent!).toStringAsFixed(0)}',
          //             ),
          //           ],
          //         ),
          //         Row(
          //           children: [
          //             Expanded(
          //               child: Container(
          //                 padding: EdgeInsets.all(10),
          //                 decoration: BoxDecoration(
          //                   color: Colors.deepOrangeAccent,
          //                   borderRadius: BorderRadius.circular(10),
          //                 ),
          //                 child: Row(
          //                   children: [
          //                     Icon(
          //                       Icons.touch_app,
          //                       size: 24,
          //                       color: Colors.white,
          //                     ),
          //                   ],
          //                 ),
          //               ),
          //             ),
          //             Expanded(child: Container()),
          //           ],
          //         ),
          //       ],
          //     ),
          //   ),
          // ),
        ],
      ),
    );
  }

  Container _buildProductContent(BuildContext context) {
    return Container(
      padding: EdgeInsets.only(left: 20, right: 20, top: 10, bottom: 20),
      color: Colors.white,
      width: double.infinity,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${widget.product.categoryName}',
            style: TextStyle(fontSize: 15, color: Colors.grey),
          ),
          Text(
            '${widget.product.name}',
            style: TextStyle(
              fontSize: 23,
              fontWeight: FontWeight.bold,
              color: Colors.black,
            ),
          ),
          SizedBox(height: 15),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                Container(
                  padding: EdgeInsets.all(8),
                  margin: EdgeInsets.only(right: 8),
                  decoration: BoxDecoration(
                    color: Colors.lightBlue.withOpacity(0.1),
                    borderRadius: BorderRadius.all(Radius.circular(10)),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.stacked_bar_chart_outlined,
                        size: 16,
                        color: Colors.lightBlue,
                      ),
                      SizedBox(width: 4),
                      Text(
                        'Stokda var - Məhdud sayda',
                        style: TextStyle(fontSize: 16, color: Colors.lightBlue),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: EdgeInsets.all(8),
                  margin: EdgeInsets.only(right: 8),
                  decoration: BoxDecoration(
                    color: Colors.lightBlue.withOpacity(0.1),
                    borderRadius: BorderRadius.all(Radius.circular(10)),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.money_off_csred_sharp,
                        size: 16,
                        color: Colors.lightBlue,
                      ),
                      SizedBox(width: 4),
                      Text(
                        'Faizsiz təklif',
                        style: TextStyle(fontSize: 16, color: Colors.lightBlue),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 10),
          Stack(
            children: [
              Container(
                width: double.infinity,
                height: 300,
                child: Container(
                  child: CarouselSlider(
                    items: widget.product.images!.map((item) {
                      return Image.network(
                        'http://10.0.2.2:5126/product/${item}',
                        fit: BoxFit.contain,
                        width: double.infinity,
                      );
                    }).toList(),
                    options: CarouselOptions(
                      height: 250,
                      autoPlay: true,
                      viewportFraction: 1,
                    ),
                  ),
                ),
              ),
              Positioned(
                top: 30,
                right: 10,
                child: Container(
                  width: 60,
                  height: 60,
                  child: Center(
                    child: Text(
                      '${widget.product.pricePercent!} %',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        fontSize: 16,
                      ),
                    ),
                  ),
                  decoration: BoxDecoration(
                    color: Colors.deepOrangeAccent,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ],
          ),
          Container(
            padding: EdgeInsets.all(10),
            child: Text(
              '-200 AZN nagd alisda endirim',
              style: TextStyle(color: Colors.orange, fontSize: 16),
            ),
            decoration: BoxDecoration(
              color: Colors.orange.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          SizedBox(height: 20),
          Container(
            child: Text(
              'Malın kodu: ${widget.product.productCode.toStringAsFixed(0)}',
              style: TextStyle(fontSize: 18),
            ),
          ),
          Container(
            child: Row(
              children: [
                const Icon(Icons.star, color: Colors.grey, size: 24),
                const Icon(Icons.star, color: Colors.grey, size: 24),
                const Icon(Icons.star, color: Colors.grey, size: 24),
                const Icon(Icons.star, color: Colors.grey, size: 24),
                const Icon(Icons.star, color: Colors.grey, size: 24),

                const SizedBox(width: 20),
                const Icon(
                  Icons.chat_bubble_outline,
                  size: 24,
                  color: Colors.grey,
                ),
                const SizedBox(width: 4),
                const Text("0", style: TextStyle(fontSize: 12)),
              ],
            ),
          ),
          SizedBox(height: 15),
          Container(
            child: Row(
              children: [
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: Colors.grey.withOpacity(0.3),
                    borderRadius: BorderRadius.circular(5),
                  ),
                  child: Icon(
                    Icons.info_outline_rounded,
                    color: Colors.black,
                    size: 30,
                  ),
                ),
                SizedBox(width: 15),
                Text(
                  '6 və 12 aylıq təkliflər komissiyasızdır',
                  style: TextStyle(fontSize: 14),
                ),
              ],
            ),
          ),
          SizedBox(height: 20),
          Container(
            width: double.infinity,
            height: 50,
            decoration: BoxDecoration(
              border: Border.all(width: 2, color: Colors.grey.withOpacity(0.4)),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.emoji_transportation_rounded, size: 24),
                SizedBox(width: 10),
                Text(
                  'Çatdırılma pulsuz',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
          SizedBox(height: 20),
          widget.product.features?.length != 0
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Texniki xususiyyetler',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 15),
                    Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                        border: Border.all(
                          width: 2,
                          color: Colors.grey.withOpacity(0.3),
                        ),
                        borderRadius: BorderRadius.all(Radius.circular(10)),
                      ),
                      child: Column(
                        children: widget.product.features!.map((item) {
                          return Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Expanded(
                                child: Container(
                                  padding: EdgeInsets.all(8),
                                  height: 40,
                                  decoration: BoxDecoration(
                                    border: Border(
                                      bottom: BorderSide(
                                        width: 3,
                                        color: Colors.grey.withOpacity(0.3),
                                      ),
                                      right: BorderSide(
                                        width: 3,
                                        color: Colors.grey.withOpacity(0.3),
                                      ),
                                    ),
                                  ),
                                  child: Text(
                                    item.key ?? "",
                                    style: TextStyle(fontSize: 17),
                                  ),
                                ),
                              ),
                              Expanded(
                                child: Container(
                                  height: 40,
                                  padding: EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    border: Border(
                                      bottom: BorderSide(
                                        width: 3,
                                        color: Colors.grey.withOpacity(0.3),
                                      ),
                                    ),
                                  ),
                                  child: Text(item.value ?? ""),
                                ),
                              ),
                            ],
                          );
                        }).toList(),
                      ),
                    ),
                  ],
                )
              : Container(),
        ],
      ),
    );
  }
}
