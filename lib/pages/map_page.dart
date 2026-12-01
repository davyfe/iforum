import 'dart:async';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '/widget/build_text.dart';
import '/cores.dart';

class MapPage extends StatefulWidget {
  final LatLng location;
  final String titulo;
  final String descricao;

  const MapPage({
    super.key,
    required this.location,
    this.titulo = 'Mapa',
    this.descricao = '',
  });

  @override
  State<MapPage> createState() => MapPageState();
}

class MapPageState extends State<MapPage> {
  final Completer<GoogleMapController> _controller =
  Completer<GoogleMapController>();
  late Future<Set<Marker>> futureMarkers;

  @override
  void initState() {
    super.initState();
    futureMarkers = _criarMarkers();
  }

  Future<Set<Marker>> _criarMarkers() async {
    Set<Marker> markers = {
      Marker(
        markerId: const MarkerId('destino'),
        position: widget.location,
        infoWindow: InfoWindow(
          title: widget.titulo,
          snippet: widget.descricao.isEmpty ? null : widget.descricao,
        ),
      ),
    };

    try {
      var myPosition = await _determinePosition();
      LatLng myLocation = LatLng(myPosition.latitude, myPosition.longitude);

      double distance = Geolocator.distanceBetween(
        myLocation.latitude,
        myLocation.longitude,
        widget.location.latitude,
        widget.location.longitude,
      );
      double distanceInKm = distance / 1000;

      markers = {
        Marker(
          markerId: const MarkerId('eu'),
          position: myLocation,
          infoWindow: const InfoWindow(title: 'Você está aqui!'),
        ),
        Marker(
          markerId: const MarkerId('destino'),
          position: widget.location,
          infoWindow: InfoWindow(
            title: widget.titulo,
            snippet: 'Distância de ${distanceInKm.toStringAsFixed(2)} km',
          ),
        ),
      };
    } catch (_) {}

    return markers;
  }

  Future<Position> _determinePosition() async {
    bool serviceEnabled;
    LocationPermission permission;

    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      return Future.error('Location services are disabled.');
    }

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        return Future.error('Location permissions are denied');
      }
    }

    if (permission == LocationPermission.deniedForever) {
      return Future.error('Location permissions are permanently denied.');
    }

    return await Geolocator.getCurrentPosition();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        iconTheme: const IconThemeData(color: Colors.white),
        backgroundColor: Cores.verde,
        title: BuildText(
          widget.titulo,
          bold: true,
          color: Colors.white,
          size: 20,
        ),
        centerTitle: true,
      ),
      body: FutureBuilder<Set<Marker>>(
        future: futureMarkers,
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          return GoogleMap(
            mapType: MapType.normal,
            initialCameraPosition: CameraPosition(
              target: widget.location,
              zoom: 14,
            ),
            markers: snapshot.requireData,
            onMapCreated: (GoogleMapController c) => _controller.complete(c),
          );
        },
      ),
    );
  }
}