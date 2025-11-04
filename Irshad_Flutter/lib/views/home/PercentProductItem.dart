import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:jwt_decoder/jwt_decoder.dart';
import 'package:my_irsad_template_last/models/Product.dart';
import 'package:my_irsad_template_last/providers/FeaturesProvider.dart';
import 'package:my_irsad_template_last/providers/ProductProvider.dart';
import 'package:provider/provider.dart';
import 'package:my_irsad_template_last/services/ApiServices.dart';
import 'package:my_irsad_template_last/services/AuthServices.dart';
import 'package:flutter/material.dart';

class Percentproductitem extends StatefulWidget {
  final Product product;
  const Percentproductitem({required this.product, super.key});

  @override
  State<Percentproductitem> createState() => _PercentproductitemState();
}

class _PercentproductitemState extends State<Percentproductitem> {
  String? ipAdress;
  bool isLoading = false;
  bool isFavorite = false;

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

    bool isFavorite = featuresProvider.products.any(
      (p) => p.id == widget.product.id,
    );

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      child: GestureDetector(
        onTap: () {
          Navigator.pushNamed(
            context,
            '/productDetail',
            arguments: widget.product,
          );
        },
        child: Container(
          width: 200, // sabit width
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Stack(
                children: [
                  Container(
                    width: 200,
                    height: 200,
                    decoration: BoxDecoration(
                      border: Border.all(
                        width: 1,
                        color: Colors.grey.withOpacity(0.3),
                      ),
                      borderRadius: BorderRadius.circular(15),
                      image: DecorationImage(
                        image: NetworkImage(
                          (widget.product.images != null && widget.product.images!.isNotEmpty)
                              ? 'http://10.0.2.2:5126/product/${widget.product.images!.first}'
                              : 'https://via.placeholder.com/300x200?text=No+Image',
                        ),
                        fit: BoxFit.cover,
                        onError: (error, stackTrace) {
                          debugPrint('Image load error: $error');
                        },
                      ),
                    ),
                  ),

                  if (widget.product.pricePercent != null)
                    Positioned(
                      top: 8,
                      left: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.red,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          "-${widget.product.pricePercent!.toStringAsFixed(0)}%",
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ),
                  Positioned(
                    top: 8,
                    right: 8,
                    child: Column(
                      children: [
                        GestureDetector(
                          child: Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.white,
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.grey.withOpacity(0.3),
                                  spreadRadius: 1,
                                  blurRadius: 6,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: isLoading
                                ? const CircularProgressIndicator(
                                    strokeWidth: 1,
                                  )
                                : Icon(
                                    isFavorite
                                        ? Icons.favorite
                                        : Icons.favorite_outline_sharp,
                                    color: isFavorite
                                        ? Colors.red
                                        : Colors.black,
                                  ),
                          ),
                          onTap: () async {
                            setState(() {
                              isLoading = true;
                            });

                            await Future.delayed(const Duration(seconds: 2));
                            setState(() {
                              isFavorite = !isFavorite;
                              isLoading = false;
                            });
                            featuresProvider.addProductToFavourite(
                              widget.product.id,
                            );
                          },
                        ),
                        const SizedBox(height: 10),
                        Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.grey.withOpacity(0.3),
                                spreadRadius: 1,
                                blurRadius: 6,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: const Icon(
                            Icons.scale,
                            size: 18,
                            color: Colors.black,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                widget.product.name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 6),
              Row(
                children: const [
                  Icon(Icons.star, color: Colors.amber, size: 18),
                  Icon(Icons.star, color: Colors.amber, size: 18),
                  Icon(Icons.star, color: Colors.amber, size: 18),
                  Icon(Icons.star, color: Colors.amber, size: 18),
                  Icon(Icons.star_half, color: Colors.amber, size: 18),
                  SizedBox(width: 10),
                  Icon(Icons.chat_bubble_outline, size: 16, color: Colors.grey),
                  SizedBox(width: 4),
                  Text("12", style: TextStyle(fontSize: 12)),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                '${widget.product.price} AZN',
                style: const TextStyle(
                  color: Colors.black,
                  fontSize: 14,
                  decoration: TextDecoration.lineThrough,
                  decorationStyle: TextDecorationStyle.solid,
                ),
              ),
              Text(
                widget.product.pricePercent != null
                    ? ((widget.product.price -
                                  (widget.product.price *
                                      widget.product.pricePercent! /
                                      100))
                              .toStringAsFixed(1)) +
                          " AZN"
                    : '',
                style: const TextStyle(
                  color: Colors.green,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
