import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geocoding/geocoding.dart';
import '/widget/build_text.dart';
import '/cores.dart';

// Guarda o resultado: nome + ponto no mapa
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
  GoogleMapController? _mapController;
  LatLng? _escolhido;
  bool _buscando = false;

  // Ponto onde o mapa abre (IFAL Arapiraca)
  static const LatLng _inicio = LatLng(-9.745411162105748, -36.631326404465156);

  @override
  void dispose() {
    _enderecoC.dispose();
    _mapController?.dispose();
    super.dispose();
  }

  void _mostrarMensagem(String texto) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(texto)));
  }

  // Converte o texto digitado em coordenadas e marca no mapa
  Future<void> _buscar() async {
    final endereco = _enderecoC.text.trim();
    if (endereco.isEmpty) return;

    FocusScope.of(context).unfocus();
    setState(() => _buscando = true);

    try {
      final resultados = await locationFromAddress(endereco);
      if (!mounted) return;

      if (resultados.isEmpty) {
        _mostrarMensagem('Endereço não encontrado.');
        return;
      }

      final ponto = LatLng(
        resultados.first.latitude,
        resultados.first.longitude,
      );

      setState(() => _escolhido = ponto);
      await _mapController?.animateCamera(
        CameraUpdate.newLatLngZoom(ponto, 17),
      );
    } catch (_) {
      // locationFromAddress lança exceção quando não acha nada ou sem internet
      if (mounted) {
        _mostrarMensagem(
          'Não encontrei esse endereço. Tente ser mais específico.',
        );
      }
    } finally {
      if (mounted) setState(() => _buscando = false);
    }
  }

  void _confirmar() {
    if (_escolhido == null) return;
    final texto = _enderecoC.text.trim();
    final nome = texto.isEmpty ? 'Local selecionado' : texto;
    Navigator.pop(context, LocalEscolhido(nome, _escolhido!));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        iconTheme: const IconThemeData(color: Colors.white),
        backgroundColor: Cores.verde,
        title: BuildText(
          'Escolher local',
          bold: true,
          color: Colors.white,
          size: 20,
        ),
        centerTitle: true,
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
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
            child: TextField(
              controller: _enderecoC,
              textInputAction: TextInputAction.search,
              onSubmitted: (_) => _buscar(),
              decoration: InputDecoration(
                hintText: 'Digite o endereço (ex: Rua X, Arapiraca)',
                prefixIcon: const Icon(Icons.location_on_outlined),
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
                        icon: Icon(Icons.search, color: Cores.verde),
                        onPressed: _buscar,
                      ),
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.symmetric(vertical: 0),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30),
                  borderSide: BorderSide(color: Cores.textoTerciario),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: BuildText(
              'Busque um endereço ou toque no mapa para ajustar o ponto',
              size: 12,
              color: Cores.textoTerciario,
            ),
          ),
          Expanded(
            child: GoogleMap(
              initialCameraPosition: const CameraPosition(
                target: _inicio,
                zoom: 16,
              ),
              onMapCreated: (controller) => _mapController = controller,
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
