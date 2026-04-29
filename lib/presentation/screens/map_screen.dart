import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart' as gmap ;
// import 'package:google_maps_cluster_manager/google_maps_cluster_manager.dart'; 
import '../../models/university.dart';
import '../../services/location/location_service.dart';

// final gmap.ClusterManagerId _clusterManagerId = gmap.ClusterManagerId('universities');

class MapScreen extends StatefulWidget {
  const MapScreen({super.key, required this.universities});
  final List<University> universities;

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  static const gmap.LatLng _jakartaFallback = gmap.LatLng(-6.2, 106.816666);

  final _locationService = LocationService();
  final _dio = Dio();

  gmap.GoogleMapController? _controller;
  gmap.LatLng _userLocation = _jakartaFallback;

  Set<gmap.Marker> _markers = {};
  // Set<gmap.ClusterManager> _clusterManagers = {
  //   gmap.ClusterManager(clusterManagerId: _clusterManagerId),
  // };

  bool _myLocationEnabled = false;
  bool _isLoadingMarkers = false;

  @override
  void initState() {
    super.initState();
    _initializeMap();
  }

  Future<void> _initializeMap() async {
    setState(() => _isLoadingMarkers = true);

    // ambil lokasi user
    try {
      final position = await _locationService.getCurrentLocation();
      _userLocation = gmap.LatLng(position.latitude, position.longitude);
      _myLocationEnabled = true;
    } catch (_) {
      _userLocation = _jakartaFallback;
    }

    // buat markers universitas
    final markers = <gmap.Marker>{};

    for (final uni in widget.universities) {
      final marker = await _createMarkerFromUniversity(uni);
      if (marker != null) markers.add(marker);
    }

    setState(() {
      _markers = markers;
      _isLoadingMarkers = false;
    });
  }

  Future<gmap.Marker?> _createMarkerFromUniversity(University university) async {
    try {
      final response = await _dio.get(
        'https://nominatim.openstreetmap.org/search',
        queryParameters: {
          'q': '${university.name}, ${university.country}',
          'format': 'json',
          'limit': 1,
        },
        options: Options(headers: const {
          'User-Agent': 'study-abroad-companion/1.0',
        }),
      );

      final data = response.data as List;
      if (data.isEmpty) return null;

      final lat = double.parse(data.first['lat']);
      final lon = double.parse(data.first['lon']);

      return gmap.Marker(
        markerId: gmap.MarkerId(university.name),
        position: gmap.LatLng(lat, lon),
        // clusterManagerId: _clusterManagerId, // ⭐ penting!
        infoWindow: gmap.InfoWindow(
          title: university.name,
          snippet: university.country,
        ),
      );
    } catch (_) {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('University Map')),
      body: gmap.GoogleMap(
        initialCameraPosition: gmap.CameraPosition(
          target: _userLocation,
          zoom: 5,
        ),
        myLocationEnabled: _myLocationEnabled,
        myLocationButtonEnabled: true,
        markers: _markers,
        // clusterManagers: _clusterManagers, // ⭐ built-in clustering
        onMapCreated: (controller) => _controller = controller,
      ),
    );
  }
}