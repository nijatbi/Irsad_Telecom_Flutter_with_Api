import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:my_irsad_template_last/contant.dart';
import 'package:my_irsad_template_last/models/Tienda.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:webview_flutter/webview_flutter.dart';

class Tiendadetail extends StatefulWidget {
  final Tienda tienda;
  const Tiendadetail({required this.tienda, super.key});

  @override
  State<Tiendadetail> createState() => _TiendadetailState();
}

class _TiendadetailState extends State<Tiendadetail> {
  late final GoogleMapController _googleMapController;
  LatLng? _center;

  LatLng _returnLatAndLong() {
    try {
      final parts = widget.tienda.langandLong.split(',');
      if (parts.length < 2) {
        // Əgər data düzgün formatda deyilsə default qaytar
        return LatLng(61.4093, 49.8671);
      }

      final lat = double.tryParse(parts[0].trim());
      final lng = double.tryParse(parts[1].trim());

      if (lat == null || lng == null) {
        return LatLng(40.4093, 49.8671);
      }

      return LatLng(lat, lng);
    } catch (e) {
      return LatLng(40.4093, 49.8671);
    }
  }

  @override
  void initState() {
    super.initState();
    _center = _returnLatAndLong();
  }

  Future<void> _openAppleMaps(String latLong) async {
    final parts = latLong.split(',');
    final url = Uri.parse(
      'https://maps.apple.com/?daddr=${parts[0].trim()},${parts[1].trim()}',
    );
    if (await canLaunchUrl(url)) {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    }
  }

  Future<void> _openWaze(String latLong) async {
    final url = Uri.parse(
      'waze://?ll=${latLong.replaceAll(' ', '')}&navigate=yes',
    );
    if (await canLaunchUrl(url)) {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    }
  }

  void _onMapContoller(GoogleMapController controller) {
    _googleMapController = controller;
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        body: Column(
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.all(10),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: ConstantData.baseColor,
                      ),
                      child: Icon(Icons.arrow_back_ios_new, size: 17),
                    ),
                  ),
                  Expanded(
                    child: Center(
                      child: Text(
                        widget.tienda.Name,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Google Maps WebView
            Expanded(
              child: _center == null
                  ? Center(child: CircularProgressIndicator())
                  : GoogleMap(
                      onMapCreated: _onMapContoller,
                      initialCameraPosition: CameraPosition(
                        target: _center!,
                        zoom: 16,
                      ),
                      markers: {
                        Marker(
                          markerId: MarkerId(widget.tienda.id.toString()),
                          position: _center!,
                          infoWindow: InfoWindow(title: widget.tienda.Name),
                        ),
                      },
                    ),
            ),

            // Alt panel
            Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(35)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black26,
                    blurRadius: 5,
                    offset: Offset(0, -2),
                  ),
                ],
              ),
              padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 50,
                      height: 5,
                      decoration: BoxDecoration(
                        color: Colors.black26,
                        borderRadius: BorderRadius.circular(5),
                      ),
                    ),
                  ),
                  SizedBox(height: 10),
                  Text(
                    widget.tienda.Name,
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 10),
                  Text(widget.tienda.Location),
                  SizedBox(height: 15),
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () =>
                              _openAppleMaps(widget.tienda.langandLong),
                          icon: Icon(Icons.map),
                          label: Text('Apple Maps'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green,
                            foregroundColor: Colors.white,
                          ),
                        ),
                      ),
                      SizedBox(width: 10),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () => _openWaze(widget.tienda.langandLong),
                          icon: Icon(Icons.navigation),
                          label: Text('Waze'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.blueAccent,
                            foregroundColor: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
