import 'package:flutter/material.dart';
import 'package:geocoding/geocoding.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '/cores.dart';

class LocalEscolhido {
  final String nome;
  final LatLng posicao;
  LocalEscolhido(this.nome, this.posicao);
}

class EscolherLocalPage extends StatefulWidget {
  const EscolherLocalPage({super.key});

  @override
  State<EscolherLocalPage> createState() => _EscolherLocalPageState();
}

class _EscolherLocalPageState extends State<EscolherLocalPage> {
  final _enderecoC = TextEditingController();
  final _nomeC = TextEditingController();
  GoogleMapController? _mapController;
  LatLng? _escolhido;
  bool _buscando = false;

  static const LatLng _inicio = LatLng(-9.745411162105748, -36.631326404465156);

  @override
  void dispose() {
    _enderecoC.dispose();
    _nomeC.dispose();
    super.dispose();
  }

  Future<void> _buscarEndereco() async {
    FocusScope.of(context).unfocus();
    final endereco = _enderecoC.text.trim();
    if (endereco.isEmpty) return;

    setState(() => _buscando = true);
    try {
      final Geocoding geocoding = Geocoding();
      List<Location> locations = await geocoding.locationFromAddress(endereco);
      final ponto = LatLng(locations[0].latitude, locations[0].longitude);

      if (!mounted) return;
      setState(() => _escolhido = ponto);
      await _mapController?.animateCamera(
        CameraUpdate.newLatLngZoom(ponto, 17),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erro na busca: $e')),
      );
    } finally {
      if (mounted) setState(() => _buscando = false);
    }
  }

  void _confirmar() {
    if (_escolhido == null) return;
    final nome = _nomeC.text.trim().isNotEmpty
        ? _nomeC.text.trim()
        : (_enderecoC.text.trim().isNotEmpty
        ? _enderecoC.text.trim()
        : 'Local selecionado');
    Navigator.pop(context, LocalEscolhido(nome, _escolhido!));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        iconTheme: const IconThemeData(color: Colors.white),
        backgroundColor: Cores.verde,
        title: const Text('Escolher local',
            style: TextStyle(color: Colors.white)),
        actions: [
          TextButton(
            onPressed: _escolhido == null ? null : _confirmar,
            child: Text(
              'Confirmar',
              style: TextStyle(
                color: _escolhido == null ? Colors.white54 : Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
            child: TextField(
              controller: _enderecoC,
              textInputAction: TextInputAction.search,
              onSubmitted: (_) => _buscarEndereco(),
              decoration: InputDecoration(
                hintText: 'Endereço (ex: IFAL, Arapiraca, Alagoas)',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _buscando
                    ? const Padding(
                  padding: EdgeInsets.all(12),
                  child: SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                )
                    : IconButton(
                  icon: const Icon(Icons.arrow_forward),
                  onPressed: _buscarEndereco,
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 4, 12, 4),
            child: TextField(
              controller: _nomeC,
              decoration: const InputDecoration(
                hintText: 'Nome exibido no post (opcional)',
                prefixIcon: Icon(Icons.location_on_outlined),
              ),
            ),
          ),
          const Padding(
            padding: EdgeInsets.only(bottom: 8),
            child: Text('Busque o endereço ou toque no mapa'),
          ),
          Expanded(
            child: GoogleMap(
              initialCameraPosition:
              const CameraPosition(target: _inicio, zoom: 16),
              onMapCreated: (c) => _mapController = c,
              onTap: (ponto) => setState(() => _escolhido = ponto),
              markers: {
                if (_escolhido != null)
                  Marker(
                    markerId: const MarkerId('escolhido'),
                    position: _escolhido!,
                  ),
              },
            ),
          ),
        ],
      ),
    );
  }
}