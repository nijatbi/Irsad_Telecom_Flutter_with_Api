import 'dart:async';

import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:my_irsad_template_last/contant.dart';
import 'package:my_irsad_template_last/models/Kampaniya.dart';
import 'package:my_irsad_template_last/views/home/PercentProductItem.dart';
import 'package:my_irsad_template_last/views/products/CopyProduct.dart';

class Kampaniyaitem extends StatefulWidget {
  final Kampaniya kampaniya;
  const Kampaniyaitem({required this.kampaniya, super.key});

  @override
  State<Kampaniyaitem> createState() => _KampaniyaitemState();
}

class _KampaniyaitemState extends State<Kampaniyaitem> {
  late Timer _timer;
  late Duration _remaining;
  var months = [
    '',
    'Yanvar',
    'Fevral',
    'Mart',
    'Aprel',
    'May',
    'İyun',
    'İyul',
    'Avqust',
    'Sentyabr',
    'Oktyabr',
    'Noyabr',
    'Dekabr',
  ];
  @override
  void initState() {
    super.initState();
    _remaining = DateTime.parse(
      widget.kampaniya.dateTime,
    ).difference(DateTime.now());
    _timer = Timer.periodic(Duration(seconds: 1), (timer) {
      final diff = DateTime.parse(
        widget.kampaniya.dateTime,
      ).difference(DateTime.now());
      if (diff.isNegative) {
        _timer.cancel();
        setState(() => _remaining = Duration.zero);
      } else {
        setState(() => _remaining = diff);
      }
    });
  }

  String formatDuration(Duration duration) {
    final days = duration.inDays;
    final hours = duration.inHours % 24;
    final minutes = duration.inMinutes % 60;
    final seconds = duration.inSeconds % 60;
    return '$days gün $hours:$minutes:$seconds';
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        backgroundColor: ConstantData.baseColor,
        body: Stack(
          children: [
            CustomScrollView(
              slivers: [
                SliverAppBar(
                  pinned: true,

                  expandedHeight: 200,
                  flexibleSpace: LayoutBuilder(
                    builder: (BuildContext context, BoxConstraints constraints) {
                      // scroll olunub-olunmadığını yoxlayırıq
                      var top = constraints.biggest.height;
                      return FlexibleSpaceBar(
                        centerTitle: true,
                        title:
                            top <=
                                kToolbarHeight +
                                    50 // yalnız appbar sıxılanda göstər
                            ? Text(
                                widget.kampaniya.title.length > 25
                                    ? '${widget.kampaniya.title.substring(0, 25)}...'
                                    : widget.kampaniya.title,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w400,
                                ),
                              )
                            : const SizedBox.shrink(),

                        background: Hero(
                          tag: widget.kampaniya.id,
                          child: Image.network(
                            'http://10.0.2.2:5126/img/${widget.kampaniya.imageUrl}',
                            fit: BoxFit.cover,
                            width: double.infinity,
                          ),
                        ),
                      );
                    },
                  ),
                ),
                SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.only(
                            bottomLeft: Radius.circular(40),
                            bottomRight: Radius.circular(40),
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.grey.withValues(alpha: 0.3),
                              spreadRadius: 5,
                              blurRadius: 7,
                              offset: Offset(
                                0,
                                3,
                              ), // changes position of shadow
                            ),
                          ],
                          color: Colors.white,
                        ),
                        child: Padding(
                          padding: EdgeInsetsGeometry.all(15),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 8,
                                ),
                                decoration: BoxDecoration(
                                  border: BoxBorder.all(
                                    width: 1.2,
                                    color: Colors.deepOrangeAccent,
                                  ),
                                  borderRadius: BorderRadius.all(
                                    Radius.circular(10),
                                  ),
                                ),
                                child: Text('${formatDuration(_remaining)}'),
                              ),
                              SizedBox(height: 10),
                              Text(
                                '${DateTime.parse(widget.kampaniya.startTime!).day} ${months[DateTime.parse(widget.kampaniya.startTime!).month]} - ${DateTime.parse(widget.kampaniya.dateTime).day} ${months[DateTime.parse(widget.kampaniya.dateTime).month]}',
                                style: TextStyle(
                                  fontSize: 13,
                                  color: Colors.grey.shade600,
                                ),
                              ),
                              SizedBox(height: 10),
                              Text(
                                widget.kampaniya.title,
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 17,
                                ),
                              ),
                              SizedBox(height: 10),

                              Text(widget.kampaniya.desc),
                            ],
                          ),
                        ),
                      ),
                      Padding(
                        padding: EdgeInsetsGeometry.all(15),
                        child: Container(
                          child: Text(
                            'Kampaniya mehsullari',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 17,
                            ),
                          ),
                        ),
                      ),
                      Container(
                        margin: const EdgeInsets.only(top: 20),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(20),
                          color: Colors.white,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.grey.withOpacity(0.3),
                              spreadRadius: 2,
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: GridView.builder(
                          physics: NeverScrollableScrollPhysics(),
                          shrinkWrap: true,
                          padding: const EdgeInsets.all(8),
                          itemCount: widget.kampaniya.products!.length,
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 2,
                                mainAxisSpacing: 8,
                                crossAxisSpacing: 8,
                                childAspectRatio: 0.52,
                              ),
                          itemBuilder: (context, index) {
                            final product = widget.kampaniya.products![index];
                            return Percentproductitem(product: product);
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
