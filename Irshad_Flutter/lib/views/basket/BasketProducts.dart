import 'package:flutter/material.dart';
import 'package:my_irsad_template_last/contant.dart';
import 'package:my_irsad_template_last/views/basket/BasketProductItem.dart';
import 'package:provider/provider.dart';

import '../../providers/FeaturesProvider.dart';

class Basketproducts extends StatefulWidget {
  const Basketproducts({super.key});

  @override
  State<Basketproducts> createState() => _BasketproductsState();
}

class _BasketproductsState extends State<Basketproducts> {
  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final storeProvider = Provider.of<FeaturesProvider>(
        context,
        listen: false,
      );
      await storeProvider.getIpAddress();
      await storeProvider.getAllProductsOnBasket();
      storeProvider.updateTotalPrice();
      storeProvider.updateTotalPricePercent();
    });
  }

  @override
  Widget build(BuildContext context) {
    final StoreProvider = Provider.of<FeaturesProvider>(context);
    return SafeArea(
      child: Scaffold(
        backgroundColor: ConstantData.baseColor,
        body: Stack(
          children: [
            CustomScrollView(
              slivers: [
                SliverAppBar(
                  centerTitle: true,
                  pinned: true,
                  title: Text(
                    'Mənim səbətim',
                    style: TextStyle(fontSize: 19, fontWeight: FontWeight.w400),
                  ),
                  backgroundColor: Colors.white,
                ),

                StoreProvider.basketProducts.isEmpty
                    ? SliverFillRemaining(
                        hasScrollBody: false,
                        child: Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.center,

                            children: [
                              Icon(Icons.info, color: Colors.black, size: 26),
                              Text(
                                'Səbətdə məhsul yoxdur',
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
                          return Basketproductitem(
                            product: StoreProvider.basketProducts[index],
                          );
                        }, childCount: StoreProvider.basketProducts.length),
                      ),
              ],
            ),
            Positioned(
              bottom: 0,
              child: Container(
                width: MediaQuery.of(context).size.width,
                height: 100,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(15)),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black26,
                      blurRadius: 6,
                      offset: Offset(0, -2),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    GestureDetector(
                      onTap: () {
                        showModalBottomSheet(
                          context: context,
                          isScrollControlled: true,
                          backgroundColor: Colors.transparent,
                          builder: (context) {
                            return DraggableScrollableSheet(
                              initialChildSize: 0.2,
                              minChildSize: 0.2,
                              maxChildSize: 0.3,
                              expand: false,
                              builder: (context, scrollController) {
                                return Container(
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.vertical(
                                      top: Radius.circular(20),
                                    ),
                                  ),
                                  child: ListView(
                                    controller: scrollController,
                                    children: [
                                      Center(
                                        child: Container(
                                          margin: EdgeInsets.symmetric(
                                            vertical: 10,
                                          ),
                                          width: 50,
                                          height: 5,
                                          decoration: BoxDecoration(
                                            color: Colors.grey,
                                            borderRadius: BorderRadius.circular(
                                              10,
                                            ),
                                          ),
                                        ),
                                      ),
                                      ListTile(
                                        title: Text(
                                          "Səbətdəki məhsullar",
                                          style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 18,
                                          ),
                                        ),
                                      ),
                                      Divider(),
                                      ListTile(
                                        title: Text("Məhsullarin qiyməti"),
                                        trailing: Text(
                                          "${StoreProvider.totalPrice} AZN",
                                          style: TextStyle(
                                            fontSize: 17,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                      ListTile(
                                        title: Text("Nağd alış endirimi"),
                                        trailing: Text(
                                          "-${StoreProvider.totalPricePercent} AZN",
                                          style: TextStyle(
                                            fontSize: 17,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              },
                            );
                          },
                        );
                      },
                      child: Container(
                        margin: EdgeInsets.only(top: 8),
                        width: 50,
                        height: 6,
                        decoration: BoxDecoration(
                          color: Colors.black,
                          borderRadius: BorderRadius.circular(15),
                        ),
                      ),
                    ),

                    Padding(
                      padding: const EdgeInsets.all(15.0),
                      child: Row(
                        mainAxisSize: MainAxisSize.max,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Toplam qiymət',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.green,
                                ),
                              ),
                              Text(
                                '${StoreProvider.totalPrice - StoreProvider.totalPricePercent} AZN',
                                style: TextStyle(
                                  fontSize: 19,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                          Container(
                            decoration: BoxDecoration(
                              color: Colors.green,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.green,
                              ),
                              onPressed: () {},
                              child: Text(
                                'Sifarişi rəsmləşdir',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
