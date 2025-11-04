import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:jwt_decoder/jwt_decoder.dart';
import 'package:my_irsad_template_last/contant.dart';
import 'package:my_irsad_template_last/providers/FeaturesProvider.dart';
import 'package:my_irsad_template_last/views/favourites/FavouriteProductItem.dart';

import 'package:permission_handler/permission_handler.dart';
import 'package:get_ip_address/get_ip_address.dart';
import 'package:provider/provider.dart';

class FavouritesProduct extends StatefulWidget {
  const FavouritesProduct({super.key});

  @override
  State<FavouritesProduct> createState() => _FavouritesProductState();
}

class _FavouritesProductState extends State<FavouritesProduct> {
  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final storeProvider = Provider.of<FeaturesProvider>(
        context,
        listen: false,
      );
      await storeProvider.getIpAddress();
      await storeProvider.getAllProducts();
    });
  }

  @override
  Widget build(BuildContext context) {
    final StoreProvider = Provider.of<FeaturesProvider>(context);
    return SafeArea(
      child: Scaffold(
        backgroundColor: ConstantData.baseColor,
        body: CustomScrollView(
          slivers: [
            SliverAppBar(
              centerTitle: true,
              pinned: true,
              title: Text(
                'Bəyəndiklərim',
                style: TextStyle(fontSize: 19, fontWeight: FontWeight.w400),
              ),
            ),

            StoreProvider.products.isEmpty
                ? SliverFillRemaining(
                    hasScrollBody: false,
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.center,

                        children: [
                          Icon(Icons.info, color: Colors.black, size: 26),
                          Text(
                            'Məlumat yoxdur',
                            style: TextStyle(
                              fontSize: 25,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                : SliverList(
                    delegate: SliverChildBuilderDelegate((context, index) {
                      return Favouriteproductitem(
                        product: StoreProvider.products[index],
                      );
                    }, childCount: StoreProvider.products.length),
                  ),
          ],
        ),
      ),
    );
  }
}
