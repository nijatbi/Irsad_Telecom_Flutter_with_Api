import 'package:flutter/material.dart';
import 'package:my_irsad_template_last/models/Product.dart';
import 'package:my_irsad_template_last/views/home/Search.dart';
import 'package:provider/provider.dart';

import '../../providers/BrandProvider.dart';
import '../../providers/ProductProvider.dart';
import '../home/PercentProductItem.dart';

class Outletview extends StatefulWidget {
  const Outletview({super.key});

  @override
  State<Outletview> createState() => _OutletviewState();
}

class _OutletviewState extends State<Outletview> with SingleTickerProviderStateMixin {
  bool _isFilterOpen = false;
  late final AnimationController _controller;
  late final Animation<double> _animation;
  bool _isLoadingMore=false;
  int _visibleItemCount = 3;
  RangeValues _currentRangeValues = const RangeValues(34, 7000);
  final ScrollController _scrollController=ScrollController();
  final List<String> _filterOptions = ["Yenilər əvvəlcə", "Əvvəlcə ucuz", "Əvvəlcə baha",
    ];
  final FocusNode _focusNode = FocusNode();
   List<Product> productsFilter=[];
  List<Product> visibleProducts = [];
  String? _selectedSortOption;

  String rangeTexts="";
  late List<bool> selectedBrands;
  Future<void> _loadMoreItems() async {
    final total = productsFilter.length;
    if (_visibleItemCount < total) {
      await Future.delayed(const Duration(milliseconds: 500));
      setState(() {
        _visibleItemCount += 3;
        if (_visibleItemCount > total) {
          _visibleItemCount = total;
        }
        visibleProducts = productsFilter.take(_visibleItemCount).toList();
      });
    }
  }




  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _animation = CurvedAnimation(parent: _controller, curve: Curves.easeInOut);
    _scrollController.addListener(() async {
      if (_scrollController.position.pixels >= _scrollController.position.maxScrollExtent - 100) {
        if (!_isLoadingMore) {
          _isLoadingMore = true;
          await _loadMoreItems();
          _isLoadingMore = false;
        }
      }
    });


    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<ProductProvider>(context, listen: false).getAll();
      productsFilter.addAll(Provider.of<ProductProvider>(context, listen: false).products);
      Provider.of<BrandProvider>(context,listen:false).getAll();
      visibleProducts = productsFilter.take(_visibleItemCount).toList();

    });
    _focusNode.addListener((){
      if (_focusNode.hasFocus) {
        Future.delayed(const Duration(milliseconds: 300), () {
          showSearch(
            context: context,
            delegate: SearchPage(
              Provider.of<ProductProvider>(context, listen: false).products,
            ),
          ).then((_) {
            _focusNode.unfocus();

          });
        });
      }
    });
    setState(() {
      selectedBrands = List.generate(
        Provider.of<BrandProvider>(context, listen: false).brands.length,
            (_) => false,
      );
      print("Brendler : ${selectedBrands}");
    });
  }

  void _toggleFilter() {
    setState(() {
      _isFilterOpen = !_isFilterOpen;
      if (_isFilterOpen) {
        _controller.forward();
      } else {
        _controller.reverse();
      }
    });
  }



  void applyFilters(ProductProvider productProvider, BrandProvider brandProvider) {
    List<Product> baseProducts = List.from(productProvider.products);

    // --- Qiymət aralığı filteri ---
    List<Product> filtered = baseProducts.where((e) =>
    e.price >= _currentRangeValues.start &&
        e.price <= _currentRangeValues.end).toList();

    // --- Brend filteri ---
    final selectedBrandNames = brandProvider.brands
        .asMap()
        .entries
        .where((entry) => selectedBrands[entry.key])
        .map((entry) => entry.value.name)
        .toList();

    if (selectedBrandNames.isNotEmpty) {
      filtered = filtered
          .where((product) => selectedBrandNames.contains(product.brandName))
          .toList();
    }

    if (_selectedSortOption != null) {
      switch (_selectedSortOption) {
        case "Əvvəlcə ucuz":
          filtered.sort((a, b) => a.price.compareTo(b.price));
          break;
        case "Əvvəlcə baha":
          filtered.sort((a, b) => b.price.compareTo(a.price));
          break;
        case "Yenilər əvvəlcə":
          filtered.sort((a, b) => b.id.compareTo(a.id)); // əgər məhsul id-si ardıcıllıqla gəlirsə
          break;


      }
    }

    setState(() {
      productsFilter = filtered;
      visibleProducts = filtered.take(_visibleItemCount).toList();
    });
  }




  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final productProvider = Provider.of<ProductProvider>(context);
    final brandProvider=Provider.of<BrandProvider>(context);
    int selectedCount = selectedBrands.where((e) => e).length;

    return SafeArea(
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: Colors.white,
          automaticallyImplyLeading: false,
          toolbarHeight: 100,
          title: GestureDetector(
            onTap: (){
              showSearch(context: context, delegate: SearchPage(productProvider.products!));
            },
            child: SizedBox(
              child: TextField(
                focusNode: _focusNode,
                decoration: InputDecoration(
                  hintText: 'Outlet üzrə axtarış',
                  hintStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
                  contentPadding: const EdgeInsets.symmetric(vertical: 12, horizontal: 15),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.all(Radius.circular(20)),
                    borderSide: BorderSide(color: Colors.grey.withOpacity(0.2), width: 1),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.all(Radius.circular(20)),
                    borderSide: BorderSide(color: Colors.grey.withOpacity(0.2), width: 2),
                  ),
                  prefixIcon: Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: GestureDetector(
                      onTap: () {
                        Navigator.pop(context);
                      },
                      child: Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.grey.withOpacity(0.2),
                        ),
                        child: const Icon(Icons.chevron_left, size: 35, color: Colors.black),
                      ),
                    ),
                  ),
                  suffixIcon: const Icon(Icons.clear),
                ),
              ),
            ),
          ),
        ),
        body: Stack(
          children: [
            SingleChildScrollView(
            child: Container(
              width: MediaQuery.of(context).size.width,
              child: Column(
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(10.0),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Outlet üzrə axtarış',
                              style: TextStyle(fontSize: 23, fontWeight: FontWeight.bold),
                            ),
                            GestureDetector(
                              onTap: _toggleFilter,
                              child: const Icon(
                                Icons.filter_list_outlined,
                                size: 40,
                                color: Colors.black,
                              ),
                            )
                          ],
                        ),
                      ),
                      const SizedBox(height: 10),

                      // Horizontal scroll filters
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        child: Row(
                          children: [
                            GestureDetector(child: _buildFilterChip("Qiymət aralığı"),onTap: (){
                              showModalBottomSheet(
                                context: context,
                                isScrollControlled: false,
                                backgroundColor: Colors.transparent,
                                builder: (context) {
                                  return StatefulBuilder(
                                    builder: (context, setModalState) {
                                      return Container(
                                        height: 300,
                                        decoration: BoxDecoration(
                                          color: Colors.white,
                                          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
                                        ),
                                        child: Column(
                                          children: [
                                            Flexible(
                                              flex: 1,
                                              child: Padding(
                                                padding: const EdgeInsets.all(15.0),
                                                child: Row(
                                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                  children: [
                                                    Container(),
                                                    const Text(
                                                      "Qiymət aralığı",
                                                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                                                    ),
                                                    GestureDetector(
                                                      child: const Icon(Icons.clear, size: 30, color: Colors.black),
                                                      onTap: () {
                                                        Navigator.pop(context);
                                                      },
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ),
                                            Flexible(
                                              flex: 3,
                                              child: Column(
                                                mainAxisSize: MainAxisSize.min, // <— çox vacib
                                                children: [
                                                  RangeSlider(
                                                    values: _currentRangeValues,
                                                    max: 7000,
                                                    labels: RangeLabels(
                                                      _currentRangeValues.start.round().toString(),
                                                      _currentRangeValues.end.round().toString(),
                                                    ),
                                                    onChanged: (RangeValues value) {
                                                      setModalState(() {
                                                        _currentRangeValues = value;
                                                      });
                                                      setState(() {
                                                        _currentRangeValues = value;
                                                      });
                                                    },
                                                  ),
                                                  const SizedBox(height: 10),
                                                  Row(
                                                    children: [
                                                      Expanded(
                                                        child: Column(
                                                          children: [
                                                            const Text("Minimal qiymət",
                                                                style: TextStyle(fontSize: 15, color: Colors.grey)),
                                                            const SizedBox(height: 5),
                                                            Text(
                                                              _currentRangeValues.start.round().toString(),
                                                              style: const TextStyle(
                                                                  fontWeight: FontWeight.bold, fontSize: 16),
                                                            ),
                                                          ],
                                                        ),
                                                      ),
                                                      Expanded(
                                                        child: Column(
                                                          children: [
                                                            const Text("Maksimal qiymət",
                                                                style: TextStyle(fontSize: 15, color: Colors.grey)),
                                                            const SizedBox(height: 5),
                                                            Text(
                                                              _currentRangeValues.end.round().toString(),
                                                              style: const TextStyle(
                                                                  fontWeight: FontWeight.bold, fontSize: 16),
                                                            ),
                                                          ],
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                  SizedBox(height: 15,),
                                                  Padding(
                                                    padding: const EdgeInsets.all(8.0),
                                                    child: SizedBox(
                                                        height: 50,
                                                        width: double.infinity,
                                                        child: ElevatedButton(onPressed: (){
                                                          setState(() {
                                                            rangeTexts = "${_currentRangeValues.start.toStringAsFixed(1)}AZN - ${_currentRangeValues.end.toStringAsFixed(1)}AZN ";
                                                          });
                                                          Navigator.pop(context);

                                                          applyFilters(productProvider, brandProvider);

                                                        },
                                                            child: Text('Nəticələri göstər',
                                                              style: TextStyle(
                                                                  fontSize: 18,
                                                                  color: Colors.white,
                                                                  fontWeight: FontWeight.bold
                                                              ),),style: ElevatedButton.styleFrom(backgroundColor: Colors.green),)),
                                                  )
                                                ],
                                              ),
                                            ),
                                          ],
                                        ),
                                      );
                                    },
                                  );
                                },
                              );

                            },),
                            GestureDetector(child: _buildFilterChip("Brend"),onTap: (){
                              showModalBottomSheet(
                                context: context,
                                isScrollControlled: false,
                                backgroundColor: Colors.transparent,
                                builder: (context) {
                                  return StatefulBuilder(
                                    builder: (context, setModalState) {
                                      return Container(
                                        decoration: BoxDecoration(
                                          color: Colors.white,
                                          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
                                        ),
                                        child: Column(
                                          children: [
                                            // Header
                                            Expanded(
                                              flex: 1,
                                              child: Padding(
                                                padding: const EdgeInsets.all(15.0),
                                                child: Row(
                                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                  children: [
                                                    Container(),
                                                    const Text(
                                                      "Brend",
                                                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                                                    ),
                                                    GestureDetector(
                                                      child: const Icon(Icons.clear, size: 30, color: Colors.black),
                                                      onTap: () {
                                                        Navigator.pop(context);
                                                      },
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ),

                                            const Divider(height: 1),

                                            // Brend list
                                            Expanded(
                                              flex: 5,
                                              child: brandProvider.brands.length>0 ?
                                               ListView.builder(
                                                itemCount: brandProvider.brands.length,
                                                itemBuilder: (context, index) {
                                                  return ListTile(
                                                    leading: Checkbox(
                                                      value: selectedBrands[index],
                                                      onChanged: (value) {
                                                        // Modalın içini yenilə
                                                        setModalState(() {
                                                          selectedBrands[index] = value ?? false;
                                                        });
                                                      },
                                                      activeColor: Colors.green,
                                                    ),
                                                    title: Text(
                                                      brandProvider.brands[index].name ?? "",
                                                      style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                                                    ),
                                                    trailing: Container(
                                                      padding: const EdgeInsets.all(10),
                                                      decoration: BoxDecoration(
                                                        color: Colors.grey.withOpacity(0.6),
                                                        borderRadius: const BorderRadius.all(Radius.circular(10)),
                                                      ),
                                                      child: const Text(
                                                        "20",
                                                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                                                      ),
                                                    ),
                                                  );
                                                },
                                              ) : Center(
                                                child: Container(
                                                  child: Text('Brend yoxdu',style: TextStyle(fontSize: 20,fontWeight: FontWeight.bold),),
                                                ),
                                              )



                                            ),

                                            // Button
                                            Container(
                                              padding: const EdgeInsets.only(top: 10, left: 10, right: 10, bottom: 25),
                                              color: Colors.white,
                                              child: SizedBox(
                                                width: double.infinity,
                                                height: 50,
                                                child: ElevatedButton(
                                                  onPressed: () {
                                                    Navigator.pop(context);

                                                    applyFilters(productProvider, brandProvider);
                                                  },

                                                  style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                                                  child: const Text(
                                                    "Nəticələri göstər",
                                                    style: TextStyle(
                                                      color: Colors.white,
                                                      fontWeight: FontWeight.bold,
                                                      fontSize: 20,
                                                    ),
                                                  ),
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






                            }),
                            _buildFilterChip("Mövcuddur"),
                          ],
                        ),
                      ),
                    ],
                  ),


                  SizedBox(height: 20,),
                  Container(
                    width: MediaQuery.of(context).size.width,
                    height: 600,
                    color: Colors.white,
                    child: GridView.builder(
                      padding: const EdgeInsets.all(8),
                      controller: _scrollController,
                      itemCount: _isLoadingMore ? visibleProducts.length + 1 : visibleProducts.length,
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        mainAxisSpacing: 8,
                        crossAxisSpacing: 8,
                        childAspectRatio: 0.52,
                      ),
                      itemBuilder: (context, index) {
                        if (index < visibleProducts.length) {
                          return Percentproductitem(product: visibleProducts[index]);
                        } else {
                          return const Center(
                            child: Padding(
                              padding: EdgeInsets.all(16.0),
                              child: CircularProgressIndicator(strokeWidth: 20,color: Colors.blueAccent,),
                            ),
                          );
                        }
                      },
                    ),


                  )




                ],
              ),
            ),
          ),
            Positioned(
              top: 60, // appbar height + padding + title height + spacing
              right: 30,
              child: SizeTransition(
                sizeFactor: _animation,
                axisAlignment: -1.0,
                child: Container(
                  width: 300,
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.2),
                        blurRadius: 8,
                        offset: const Offset(0, 4), // aşağıya kölgə
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: _filterOptions.map((e) {
                      final isSelected = _selectedSortOption == e;
                      return GestureDetector(
                        onTap: () {
                          setState(() {
                            _selectedSortOption = e;
                          });

                          applyFilters(
                            Provider.of<ProductProvider>(context, listen: false),
                            Provider.of<BrandProvider>(context, listen: false),
                          );

                          setState(() {
                            _isFilterOpen = false;
                          });
                          _toggleFilter();
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 15),
                          margin: const EdgeInsets.symmetric(vertical: 5),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? Colors.green.withOpacity(0.1)
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  e,
                                  style: TextStyle(
                                    fontSize: 17,
                                    fontWeight: FontWeight.bold,
                                    color: isSelected ? Colors.green : Colors.black,
                                  ),
                                ),
                              ),
                              if (isSelected)
                                const Icon(Icons.check, color: Colors.green, size: 20),
                            ],
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ),
            ),



          ]),
      ),
    );
  }

  Widget _buildFilterChip(String label)
  {
    return Container(
      margin: const EdgeInsets.only(right: 10),
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.greenAccent.withOpacity(0.2),
        borderRadius: BorderRadius.circular(5),
      ),
        child: Row(
          children: [
            Text(
              label,
              style: const TextStyle(
                color: Colors.black,
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
            const SizedBox(width: 10),

            // Şərtli container
            if (label == "Qiymət aralığı" && rangeTexts != "")
              Container(
                padding: const EdgeInsets.all(5),
                decoration: BoxDecoration(
                  color: Colors.green,
                  borderRadius: BorderRadius.circular(5),
                ),
                child: Text(
                  rangeTexts,
                  style: const TextStyle(color: Colors.white, fontSize: 15),
                ),
              )
            else if (label == "Brend" && selectedBrands.where((e)=>e==true).isNotEmpty)
              Container(
                padding: const EdgeInsets.all(5),
                decoration: BoxDecoration(
                  color: Colors.green,
                  borderRadius: BorderRadius.circular(5),
                ),
                child: Text(
                  selectedBrands.where((e) => e == true).isNotEmpty
                      ? selectedBrands.where((e) => e == true).length.toString()
                      : '',
                  style: const TextStyle(color: Colors.white, fontSize: 15),
                ),

              )
            else
              const SizedBox.shrink(),
          ],
        )


    );
  }
}
