import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../domain/use_cases/geo_utils.dart';
import '../../../core/theme/app_colors.dart';

/// Seletor interativo de coordenadas no mapa para o Painel Administrativo (US-09.4).
///
/// Suporta toque no mapa para posicionar/mover o marcador, sincronização
/// bidirecional com os campos Latitude/Longitude, modo tela cheia e botão Limpar pin.
class AdminMapPicker extends StatefulWidget {
  const AdminMapPicker({
    super.key,
    required this.selectedPoint,
    required this.onPointChanged,
    this.height = 230,
  });

  final LatLng? selectedPoint;
  final ValueChanged<LatLng?> onPointChanged;
  final double height;

  @override
  State<AdminMapPicker> createState() => _AdminMapPickerState();
}

class _AdminMapPickerState extends State<AdminMapPicker> {
  final MapController _mapController = MapController();

  @override
  void didUpdateWidget(covariant AdminMapPicker oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.selectedPoint != null &&
        widget.selectedPoint != oldWidget.selectedPoint) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        try {
          _mapController.move(widget.selectedPoint!, 15);
        } catch (_) {
          // Ignora caso o MapController ainda não esteja anexado no primeiro frame.
        }
      });
    }
  }

  @override
  void dispose() {
    _mapController.dispose();
    super.dispose();
  }

  Future<void> _openFullscreenPicker() async {
    final LatLng? picked = await Navigator.of(context).push<LatLng?>(
      MaterialPageRoute<LatLng?>(
        builder: (BuildContext context) => _FullscreenMapPickerPage(
          initialPoint: widget.selectedPoint,
        ),
      ),
    );
    if (picked != null) {
      widget.onPointChanged(picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final LatLng initialCenter = widget.selectedPoint ?? GeoUtils.recifeCenter;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: Container(
            height: widget.height,
            decoration: BoxDecoration(
              border: Border.all(color: AppColors.roxoClaro),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Stack(
              children: <Widget>[
                FlutterMap(
                  mapController: _mapController,
                  options: MapOptions(
                    initialCenter: initialCenter,
                    initialZoom: widget.selectedPoint != null ? 15 : 12,
                    maxZoom: 19,
                    minZoom: 6,
                    onTap: (TapPosition tapPosition, LatLng point) {
                      widget.onPointChanged(point);
                    },
                  ),
                  children: <Widget>[
                    TileLayer(
                      urlTemplate:
                          'https://server.arcgisonline.com/ArcGIS/rest/services/World_Street_Map/MapServer/tile/{z}/{y}/{x}',
                      userAgentPackageName:
                          'br.com.redeapoio.elas_por_elas_mobile',
                      maxZoom: 19,
                    ),
                    if (widget.selectedPoint != null)
                      MarkerLayer(
                        markers: <Marker>[
                          Marker(
                            point: widget.selectedPoint!,
                            width: 44,
                            height: 44,
                            alignment: Alignment.topCenter,
                            child: const Icon(
                              Icons.location_pin,
                              size: 42,
                              color: AppColors.coralDark,
                            ),
                          ),
                        ],
                      ),
                  ],
                ),
                Positioned(
                  top: 10,
                  right: 10,
                  child: Material(
                    elevation: 3,
                    color: AppColors.branco,
                    borderRadius: BorderRadius.circular(12),
                    child: IconButton(
                      tooltip: 'Expandir mapa',
                      onPressed: _openFullscreenPicker,
                      icon: const Icon(
                        Icons.open_in_full_rounded,
                        color: AppColors.roxoEscuro,
                        size: 20,
                      ),
                    ),
                  ),
                ),
                Positioned(
                  left: 10,
                  bottom: 10,
                  child: Material(
                    color: AppColors.branco.withAlpha(235),
                    borderRadius: BorderRadius.circular(10),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      child: Text(
                        widget.selectedPoint == null
                            ? 'Toque no mapa para marcar o pin'
                            : 'Toque em outro local para mover o pin',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: AppColors.roxoEscuro,
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _FullscreenMapPickerPage extends StatefulWidget {
  const _FullscreenMapPickerPage({this.initialPoint});

  final LatLng? initialPoint;

  @override
  State<_FullscreenMapPickerPage> createState() =>
      _FullscreenMapPickerPageState();
}

class _FullscreenMapPickerPageState extends State<_FullscreenMapPickerPage> {
  LatLng? _point;

  @override
  void initState() {
    super.initState();
    _point = widget.initialPoint;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Escolher localização no mapa'),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(context).pop(_point),
            child: const Text('Confirmar'),
          ),
        ],
      ),
      body: Stack(
        children: <Widget>[
          FlutterMap(
            options: MapOptions(
              initialCenter: _point ?? GeoUtils.recifeCenter,
              initialZoom: _point != null ? 15 : 12,
              maxZoom: 19,
              minZoom: 6,
              onTap: (TapPosition tapPosition, LatLng latLng) {
                setState(() => _point = latLng);
              },
            ),
            children: <Widget>[
              TileLayer(
                urlTemplate:
                    'https://server.arcgisonline.com/ArcGIS/rest/services/World_Street_Map/MapServer/tile/{z}/{y}/{x}',
                userAgentPackageName: 'br.com.redeapoio.elas_por_elas_mobile',
                maxZoom: 19,
              ),
              if (_point != null)
                MarkerLayer(
                  markers: <Marker>[
                    Marker(
                      point: _point!,
                      width: 48,
                      height: 48,
                      alignment: Alignment.topCenter,
                      child: const Icon(
                        Icons.location_pin,
                        size: 46,
                        color: AppColors.coralDark,
                      ),
                    ),
                  ],
                ),
            ],
          ),
          Positioned(
            left: 16,
            right: 16,
            bottom: 24,
            child: Material(
              elevation: 4,
              color: AppColors.branco,
              borderRadius: BorderRadius.circular(16),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        _point == null
                            ? 'Toque no local exato da unidade.'
                            : 'Lat ${_point!.latitude.toStringAsFixed(6)}, Lng ${_point!.longitude.toStringAsFixed(6)}',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ),
                    ElevatedButton(
                      onPressed: _point == null
                          ? null
                          : () => Navigator.of(context).pop(_point),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.coralDark,
                        foregroundColor: AppColors.branco,
                      ),
                      child: const Text('Usar ponto'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
