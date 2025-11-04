import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:my_irsad_template_last/models/Tienda.dart';

class Tiendaitem extends StatefulWidget {
  final Tienda tienda;
  const Tiendaitem({required this.tienda, super.key});

  @override
  State<Tiendaitem> createState() => _TiendaitemState();
}

class _TiendaitemState extends State<Tiendaitem> {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: MediaQuery.of(context).size.width,
      padding: EdgeInsets.all(10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            flex: 1,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${widget.tienda.Name}',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                Text(
                  '${widget.tienda.Location}',
                  style: TextStyle(fontSize: 15),
                ),
              ],
            ),
          ),
          Expanded(
            flex: 1,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,

              children: [
                Text('2.76 km', style: TextStyle(fontSize: 15)),
                Text(
                  '${widget.tienda.workTime}',
                  style: TextStyle(color: Colors.green, fontSize: 16),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
