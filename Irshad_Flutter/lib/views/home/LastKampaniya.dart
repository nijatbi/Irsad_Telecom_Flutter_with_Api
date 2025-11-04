import 'package:flutter/material.dart';
import 'package:my_irsad_template_last/data/LocatStorage.dart';
import 'package:my_irsad_template_last/main.dart';
import 'package:my_irsad_template_last/models/Kampaniya.dart';
import 'package:my_irsad_template_last/services/ApiServices.dart';

class Lastkampaniya extends StatefulWidget {
  const Lastkampaniya({super.key});

  @override
  State<Lastkampaniya> createState() => _LastkampaniyaState();
}

class _LastkampaniyaState extends State<Lastkampaniya> {
  Kampaniya? kampaniya;

  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadLastKampaniya();
  }

  Future<void> _loadLastKampaniya() async {
    try {
      final apiData = await Apiservice.GetAllKampaniya();
      if (apiData.isNotEmpty) {
        setState(() {
          kampaniya = apiData[0];
          _isLoading = false;
        });
      }
    } catch (e) {
      print("Xəta baş verdi: $e");
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.pushNamed(context, '/kampaniyaDetail', arguments: kampaniya);
      },
      child: Padding(
        padding: const EdgeInsets.only(
          left: 15,
          right: 15,
          top: 20,
          bottom: 20,
        ),
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : kampaniya != null && kampaniya!.imageUrl != null
            ? Container(
                width: MediaQuery.of(context).size.width,
                height: 200,
                decoration: BoxDecoration(
                  borderRadius: const BorderRadius.all(Radius.circular(20)),
                  image: DecorationImage(
                    image: NetworkImage(
                      'http://10.0.2.2:5126/img/${kampaniya!.imageUrl}',
                    ),
                    fit: BoxFit.cover,
                  ),
                ),
              )
            : const SizedBox.shrink(),
      ),
    );
  }
}
