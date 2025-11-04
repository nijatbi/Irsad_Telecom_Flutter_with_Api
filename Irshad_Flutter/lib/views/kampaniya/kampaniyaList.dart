import 'package:flutter/material.dart';
import 'package:my_irsad_template_last/views/kampaniya/KampaniyaDetail.dart';
import 'package:my_irsad_template_last/views/kampaniya/SingleKampaniya.dart';
import 'package:my_irsad_template_last/views/products/productDetail.dart';
import '../../contant.dart';
import '../../data/LocatStorage.dart';
import '../../main.dart';
import '../../models/Kampaniya.dart';
import '../../services/ApiServices.dart';
import 'package:shimmer/shimmer.dart';

class Kampaniyalist extends StatefulWidget {
  const Kampaniyalist({super.key});

  @override
  State<Kampaniyalist> createState() => _KampaniyalistState();
}

class _KampaniyalistState extends State<Kampaniyalist> {
  List<Kampaniya> _kampaniyas = [];
  late LocalStorage<Kampaniya> _localStorage;
  final api = Apiservice();
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    _localStorage = locator<LocalStorage<Kampaniya>>();
    getallKampaniyas();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        backgroundColor: Colors.white,

        body: CustomScrollView(
          slivers: [
            SliverAppBar(
              title: Text(
                'Kampaniyalar',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
              ),
              centerTitle: true,
              pinned: true,
              backgroundColor: Colors.white,
              expandedHeight: 50,
              elevation: 0,
              floating: false,
              snap: false,
            ),
            isLoading
                ? _buildShimmerList()
                : SliverList(
                    delegate: SliverChildBuilderDelegate((context, index) {
                      return Singlekampaniya(kampaniya: _kampaniyas[index]);
                    }, childCount: _kampaniyas.length),
                  ),
          ],
        ),
      ),
    );
  }

  Widget _buildShimmerList() {
    return SliverList(
      delegate: SliverChildBuilderDelegate((context, index) {
        return Shimmer.fromColors(
          baseColor: Colors.grey.shade300,
          highlightColor: Colors.grey.shade100,
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            height: 250,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        );
      }, childCount: 5),
    );
  }

  void getallKampaniyas() async {
    isLoading = true;

    final apiData = await Apiservice.GetAllKampaniya();
    print("Kampaniyalar bunlardir : ${apiData}");
    final validData = apiData.where((k) {
      try {
        final end = DateTime.parse(k.dateTime);
        final result = end.isAfter(DateTime.now());
        print("✅ ${k.title} --> tarix: ${k.dateTime} --> keçərli: $result");
        return end.isAfter(DateTime.now());
      } catch (e) {
        return false;
      }
    }).toList();
    await _localStorage.clearList();
    await _localStorage.addAllItems(validData);
    final data = await _localStorage.allItem();
    print("Hive saxlanildi : ${_kampaniyas.length}");

    print(data);
    setState(() {
      _kampaniyas = data;
    });
    for (var k in _kampaniyas) {
      print("Kampaniya: ${k.title}");
    }
    Future.delayed(const Duration(seconds: 1), () {
      setState(() {
        isLoading = false;
      });
    });
  }
}
