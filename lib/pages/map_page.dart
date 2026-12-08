import 'dart:async';
import 'dart:math';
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
  GoogleMapController? _controller;
  LatLng? _minhaPosicao;
  double? _distanciaKm;
  String? _aviso;
  bool _carregando = true;

  @override
  void initState() {
    super.initState();
    _carregarLocalizacao();
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  String _formatarDistancia(double km) {
    if (km < 1) return '${(km * 1000).round()} m';
    return '${km.toStringAsFixed(2)} km';
  }

  Future<void> _carregarLocalizacao() async {
    try {
      final pos = await _determinePosition();
      final minha = LatLng(pos.latitude, pos.longitude);
      final metros = Geolocator.distanceBetween(
        minha.latitude,
        minha.longitude,
        widget.location.latitude,
        widget.location.longitude,
      );
      setState(() {
        _minhaPosicao = minha;
        _distanciaKm = metros / 1000;
        _carregando = false;
      });
      await _ajustarCamera();
    } catch (e) {
      setState(() {
        _aviso = e.toString();
        _carregando = false;
      });
    }
  }

  Future<Position> _determinePosition() async {
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      return Future.error('Ative o serviço de localização.');
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        return Future.error('Permissão de localização negada.');
      }
    }
    if (permission == LocationPermission.deniedForever) {
      return Future.error('Permissão de localização negada permanentemente.');
    }

    return Geolocator.getCurrentPosition();
  }

  Future<void> _ajustarCamera() async {
    final c = _controller;
    final minha = _minhaPosicao;
    if (c == null || minha == null) return;

    final destino = widget.location;
    try {
      final bounds = LatLngBounds(
        southwest: LatLng(
          min(minha.latitude, destino.latitude),
          min(minha.longitude, destino.longitude),
        ),
        northeast: LatLng(
          max(minha.latitude, destino.latitude),
          max(minha.longitude, destino.longitude),
        ),
      );
      await c.animateCamera(CameraUpdate.newLatLngBounds(bounds, 110));
    } catch (e) {
      print('erro ao ajustar: $e');
      await c.animateCamera(CameraUpdate.newLatLngZoom(destino, 14));
    }
    await c.showMarkerInfoWindow(const MarkerId('destino'));
  }

  Set<Marker> _montarMarkers() {
    final km = _distanciaKm;
    final markers = <Marker>{
      Marker(
        markerId: const MarkerId('destino'),
        position: widget.location,
        infoWindow: InfoWindow(
          title: widget.titulo,
          snippet: km == null ? null : 'Distância de ${_formatarDistancia(km)}',
        ),
      ),
    };
    final minha = _minhaPosicao;
    if (minha != null) {
      markers.add(
        Marker(
          markerId: const MarkerId('eu'),
          position: minha,
          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueAzure),
          infoWindow: const InfoWindow(title: 'Você está aqui!'),
        ),
      );
    }
    return markers;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: GoogleMap(
              mapType: MapType.normal,
              initialCameraPosition: CameraPosition(
                target: widget.location,
                zoom: 15,
              ),
              markers: _montarMarkers(),
              padding: const EdgeInsets.only(bottom: 200),
              zoomControlsEnabled: false,
              mapToolbarEnabled: false,
              myLocationButtonEnabled: false,
              onMapCreated: (c) {
                _controller = c;
                _ajustarCamera();
              },
            ),
          ),
          Positioned(
            top: MediaQuery.of(context).padding.top + 8,
            left: 12,
            child: Material(
              color: Colors.white,
              shape: const CircleBorder(),
              elevation: 4,
              child: IconButton(
                icon: const Icon(Icons.arrow_back, color: Colors.black87),
                onPressed: () => Navigator.of(context).pop(),
              ),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: _buildInfo(),
          ),
        ],
      ),
    );
  }

  Widget _buildInfo() {
    final km = _distanciaKm;

    Widget distancia;
    if (_carregando) {
      distancia = Row(
        children: [
          const SizedBox(
            width: 16,
            height: 16,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
          const SizedBox(width: 10),
          BuildText('Calculando distância...', color: Cores.textoTerciario),
        ],
      );
    } else if (km != null) {
      distancia = Row(
        children: [
          Icon(Icons.straighten, size: 20, color: Cores.verde),
          const SizedBox(width: 10),
          BuildText(
            'Distância de ${_formatarDistancia(km)}',
            bold: true,
            color: Cores.verde,
          ),
        ],
      );
    } else {
      distancia = Row(
        children: [
          const Icon(Icons.location_off, size: 20, color: Colors.redAccent),
          const SizedBox(width: 10),
          Expanded(
            child: BuildText(
              _aviso ?? 'Localização indisponível.',
              color: Colors.redAccent,
              size: 13,
            ),
          ),
        ],
      );
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.15),
            blurRadius: 12,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            BuildText(
              widget.titulo,
              bold: true,
              size: 20,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            if (widget.descricao.isNotEmpty) ...[
              const SizedBox(height: 4),
              BuildText(
                widget.descricao,
                color: Cores.textoTerciario,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
            const Divider(height: 24),
            distancia,
            const SizedBox(height: 10),
            Row(
              children: [
                Icon(Icons.location_on_outlined,
                    size: 20, color: Cores.textoTerciario),
                const SizedBox(width: 10),
                BuildText(
                  '${widget.location.latitude.toStringAsFixed(5)}, '
                      '${widget.location.longitude.toStringAsFixed(5)}',
                  color: Cores.textoTerciario,
                  size: 13,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}