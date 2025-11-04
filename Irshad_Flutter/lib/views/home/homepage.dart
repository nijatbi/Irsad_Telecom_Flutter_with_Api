import 'package:flutter/material.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:my_irsad_template_last/contant.dart';
import 'package:my_irsad_template_last/providers/ProductProvider.dart';
import 'package:my_irsad_template_last/views/home/HomeCategroyList.dart';
import 'package:my_irsad_template_last/views/home/LastKampaniya.dart';
import 'package:my_irsad_template_last/views/home/PercentProductList.dart';
import 'package:my_irsad_template_last/views/home/Search.dart';
import 'package:provider/provider.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final FocusNode _focusNode = FocusNode();
  bool _isFocused = false;

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(() {
      setState(() {
        _isFocused = _focusNode.hasFocus;
      });

      if (_focusNode.hasFocus) {
        Future.delayed(const Duration(milliseconds: 300), () {
          showSearch(
            context: context,
            delegate: SearchPage(
              Provider.of<ProductProvider>(context, listen: false).products,
            ),
          ).then((_) {
            _focusNode.unfocus();
            setState(() {
              _isFocused = false;
            });
          });
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    double screenWidth = MediaQuery.of(context).size.width - 50;
    double collapsedWidth = 300;

    return Scaffold(
      backgroundColor: ConstantData.baseColor,
      body: Stack(
        children: [
          ListView(
            children: [
              CarouselSlider(
                items: [
                  Image.asset(
                    "assets/images/maxresdefault.jpg",
                    fit: BoxFit.cover,
                    width: double.infinity,
                  ),
                  Image.asset(
                    "assets/images/maxresdefault.jpg",
                    fit: BoxFit.cover,
                    width: double.infinity,
                  ),
                  Image.asset(
                    "assets/images/maxresdefault.jpg",
                    fit: BoxFit.cover,
                    width: double.infinity,
                  ),
                ],
                options: CarouselOptions(
                  height: 250,
                  autoPlay: true,
                  viewportFraction: 1,
                ),
              ),
              Percentproductlist(),
              Lastkampaniya(),
              Homecategroylist(),
            ],
          ),

          // üst search bar
          Positioned(
            top: 10,
            left: 0,
            right: 0,
            child: AppBar(
              backgroundColor: Colors.transparent,
              elevation: 0,
              title: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.easeInOut,
                    width: _isFocused ? screenWidth : collapsedWidth,
                    child: TextField(
                      focusNode: _focusNode,
                      readOnly: true,
                      decoration: InputDecoration(
                        hintText: "Məhsullar üzrə axtarış",
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 15,
                        ),
                        suffixIcon: const Icon(Icons.search),
                        filled: true,
                        fillColor: Colors.white.withOpacity(0.9),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(25),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  if (!_isFocused)
                    CircleAvatar(
                      backgroundColor: Colors.white.withOpacity(0.8),
                      child: const Icon(
                        Icons.notifications,
                        color: Colors.black,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
