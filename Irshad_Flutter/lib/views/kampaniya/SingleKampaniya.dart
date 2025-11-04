import 'dart:async';

import 'package:flutter/material.dart';
import 'package:my_irsad_template_last/contant.dart';
import 'package:my_irsad_template_last/models/Kampaniya.dart';

class Singlekampaniya extends StatefulWidget {
  final Kampaniya kampaniya;
  const Singlekampaniya({required this.kampaniya, super.key});

  @override
  State<Singlekampaniya> createState() => _SinglekampaniyaState();
}

class _SinglekampaniyaState extends State<Singlekampaniya> {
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
  Widget build(BuildContext context) {
    return Container(
      width: MediaQuery.of(context).size.width,
      height: MediaQuery.of(context).size.height / 3,

      decoration: BoxDecoration(
        border: BoxBorder.all(width: 2, color: ConstantData.baseColor),
        borderRadius: BorderRadius.all(Radius.circular(10)),
      ),
      child: GestureDetector(
        onTap: () {
          Navigator.pushNamed(
            context,
            '/kampaniyaDetail',
            arguments: widget.kampaniya,
          );
        },
        child: ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: Column(
            children: [
              Expanded(
                flex: 1,
                child: Hero(
                  tag: widget.kampaniya.id,
                  child: Container(
                    width: double.infinity,
                    height: double.infinity,
                    decoration: BoxDecoration(
                      image: DecorationImage(
                        image: NetworkImage(
                          'http://10.0.2.2:5126/img/${widget.kampaniya.imageUrl}',
                        ),
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                ),
              ),
              Expanded(
                child: Padding(
                  padding: EdgeInsetsGeometry.only(
                    left: 15,
                    right: 15,
                    top: 20,
                  ),
                  child: Container(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${DateTime.parse(widget.kampaniya.startTime!).day} ${months[DateTime.parse(widget.kampaniya.startTime!).month]} - ${DateTime.parse(widget.kampaniya.dateTime).day} ${months[DateTime.parse(widget.kampaniya.dateTime).month]}',

                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                        Text(
                          '${widget.kampaniya.title}',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 17,
                          ),
                        ),
                        SizedBox(height: 10),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Container(
                              padding: EdgeInsets.all(8),
                              child: Text(
                                '${formatDuration(_remaining)}',
                                style: TextStyle(
                                  fontWeight: FontWeight.w500,
                                  color: Colors.orangeAccent,
                                ),
                              ),
                              decoration: BoxDecoration(
                                border: BoxBorder.all(
                                  width: 2,
                                  color: Colors.orangeAccent,
                                ),
                                borderRadius: BorderRadius.circular(5),
                              ),
                            ),
                            Container(
                              padding: EdgeInsets.all(8),

                              child: Row(
                                children: [
                                  Text('Ətraflı '),
                                  Icon(Icons.chevron_right_sharp),
                                ],
                              ),
                              decoration: BoxDecoration(
                                border: BoxBorder.all(
                                  width: 2,
                                  color: Colors.black,
                                ),
                                borderRadius: BorderRadius.circular(5),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                flex: 1,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
