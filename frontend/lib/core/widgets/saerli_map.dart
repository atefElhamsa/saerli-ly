import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart' as gmaps;
import 'package:latlong2/latlong.dart';
import '../config/app_config.dart';
import '../theme/app_colors.dart';

/// خريطة موحدة تدعم Google Maps عند توفر المفتاح أو OpenStreetMap تفاعلية مجانية في جميع المنصات
class SaerliMap extends StatefulWidget {
  final double lat;
  final double lng;
  final double zoom;
  final String? markerTitle;
  final ValueChanged<({double lat, double lng})>? onLocationSelected;

  const SaerliMap({
    super.key,
    required this.lat,
    required this.lng,
    this.zoom = 14.0,
    this.markerTitle,
    this.onLocationSelected,
  });

  @override
  State<SaerliMap> createState() => _SaerliMapState();
}

class _SaerliMapState extends State<SaerliMap> {
  final MapController _osmController = MapController();
  gmaps.GoogleMapController? _googleController;

  @override
  void didUpdateWidget(covariant SaerliMap oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.lat != widget.lat || oldWidget.lng != widget.lng) {
      if (!kIsWeb && AppConfig.hasGoogleMapsKey) {
        _googleController?.animateCamera(
          gmaps.CameraUpdate.newLatLng(gmaps.LatLng(widget.lat, widget.lng)),
        );
      } else {
        _osmController.move(LatLng(widget.lat, widget.lng), widget.zoom);
      }
    }
  }

  @override
  void dispose() {
    _osmController.dispose();
    _googleController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!kIsWeb && AppConfig.hasGoogleMapsKey) {
      final pos = gmaps.LatLng(widget.lat, widget.lng);
      return gmaps.GoogleMap(
        initialCameraPosition: gmaps.CameraPosition(
          target: pos,
          zoom: widget.zoom,
        ),
        onMapCreated: (c) => _googleController = c,
        onTap: widget.onLocationSelected == null
            ? null
            : (p) => widget.onLocationSelected!((lat: p.latitude, lng: p.longitude)),
        markers: {
          gmaps.Marker(
            markerId: const gmaps.MarkerId('saerli-pin'),
            position: pos,
            draggable: widget.onLocationSelected != null,
            infoWindow: widget.markerTitle != null
                ? gmaps.InfoWindow(title: widget.markerTitle)
                : gmaps.InfoWindow.noText,
            onDragEnd: widget.onLocationSelected == null
                ? null
                : (p) => widget.onLocationSelected!(
                      (lat: p.latitude, lng: p.longitude),
                    ),
          ),
        },
        myLocationButtonEnabled: false,
        zoomControlsEnabled: true,
      );
    }

    final center = LatLng(widget.lat, widget.lng);
    return Stack(
      children: [
        FlutterMap(
          mapController: _osmController,
          options: MapOptions(
            initialCenter: center,
            initialZoom: widget.zoom,
            onTap: widget.onLocationSelected == null
                ? null
                : (_, point) => widget.onLocationSelected!(
                      (lat: point.latitude, lng: point.longitude),
                    ),
          ),
          children: [
            TileLayer(
              urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
              userAgentPackageName: 'com.saerli.ly',
            ),
            MarkerLayer(
              markers: [
                Marker(
                  point: center,
                  width: 48,
                  height: 48,
                  alignment: Alignment.topCenter,
                  child: const Icon(
                    Icons.location_on_rounded,
                    size: 46,
                    color: AppColors.error,
                  ),
                ),
              ],
            ),
          ],
        ),
        Positioned(
          bottom: 8,
          left: 8,
          child: Column(
            children: [
              _ZoomBtn(
                icon: Icons.add,
                onTap: () => _osmController.move(
                  _osmController.camera.center,
                  _osmController.camera.zoom + 1,
                ),
              ),
              const SizedBox(height: 4),
              _ZoomBtn(
                icon: Icons.remove,
                onTap: () => _osmController.move(
                  _osmController.camera.center,
                  _osmController.camera.zoom - 1,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ZoomBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _ZoomBtn({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white.withValues(alpha: 0.92),
      elevation: 2,
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: SizedBox(
          width: 36,
          height: 36,
          child: Icon(icon, size: 20, color: AppColors.textPrimary),
        ),
      ),
    );
  }
}
