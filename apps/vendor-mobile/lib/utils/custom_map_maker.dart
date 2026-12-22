import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

class CustomMapMarker extends StatefulWidget {
  final LatLng sourceLocation;
  final LatLng destinationLocation;

  const CustomMapMarker({
    Key? key,
    required this.sourceLocation,
    required this.destinationLocation,
  }) : super(key: key);

  @override
  State<CustomMapMarker> createState() => _CustomMapMarkerState();
}

class _CustomMapMarkerState extends State<CustomMapMarker> {
  late GoogleMapController _mapController;
  final Set<Marker> _markers = {};

  @override
  void initState() {
    super.initState();
    _addCustomMarkers();
  }

  void _addCustomMarkers() {
    _markers.addAll([
      Marker(
        markerId: const MarkerId('source'),
        position: widget.sourceLocation,
        infoWindow: const InfoWindow(title: 'Start Location'),
        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueBlue),
        onTap: () => _openGoogleMaps(widget.sourceLocation, widget.destinationLocation),
      ),
      Marker(
        markerId: const MarkerId('destination'),
        position: widget.destinationLocation,
        infoWindow: const InfoWindow(title: 'Destination Location'),
        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed),
        onTap: () => _openGoogleMaps(widget.sourceLocation, widget.destinationLocation),
      ),
    ]);
    setState(() {});
  }

  Future<void> _openGoogleMaps(LatLng start, LatLng end) async {
    final googleMapsUrl = 'https://www.google.com/maps/dir/?api=1&origin=${start.latitude},${start.longitude}&destination=${end.latitude},${end.longitude}&travelmode=driving';

    if (await canLaunchUrl(Uri.parse(googleMapsUrl))) {
      await launchUrl(Uri.parse(googleMapsUrl), mode: LaunchMode.externalApplication);
    } else {
      throw 'Could not open Google Maps.';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Custom Map Marker')),
      body: GoogleMap(
        initialCameraPosition: CameraPosition(
          target: widget.sourceLocation,
          zoom: 10,
        ),
        markers: _markers,
        onMapCreated: (controller) => _mapController = controller,
      ),
    );
  }
}
