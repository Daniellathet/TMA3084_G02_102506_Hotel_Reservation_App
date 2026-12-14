import 'package:flutter/material.dart';
import 'package:free_map/free_map.dart';

import 'hotel.dart';
import 'hotel_repository.dart';
import 'location_service.dart';

const mapTilerKey = String.fromEnvironment('MAPTILER_KEY');
const fcsit = LatLng(1.46829, 110.42905);

class MapPage extends StatefulWidget {
  MapPage({
    super.key,
    HotelRepository? hotels,
    LocationService? location,
    this.showTiles = true,
  }) : hotels = hotels ?? FirestoreHotelRepository(),
       location = location ?? GeolocatorLocationService();

  final HotelRepository hotels;
  final LocationService location;
  final bool showTiles;

  @override
  State<MapPage> createState() => _MapPageState();
}

class _MapPageState extends State<MapPage> {
  final _map = MapController();
  late final Stream<List<Hotel>> _stream;
  Hotel? _selected;
  LatLng? _me;
  String? _message;
  bool _messageIsError = false;

  @override
  void initState() {
    super.initState();
    _stream = widget.hotels.watch();
  }

  @override
  void dispose() {
    _map.dispose();
    super.dispose();
  }

  void _say(String text, {bool error = false}) {
    setState(() {
      _message = text;
      _messageIsError = error;
    });
  }

  Future<void> _showHotelDetails(Hotel hotel) async {
    final selectedHotel = await showModalBottomSheet<Hotel>(
      context: context,
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                hotel.name.isEmpty ? 'Unnamed hotel' : hotel.name,
                style: Theme.of(sheetContext).textTheme.headlineSmall,
              ),
              const SizedBox(height: 12),
              Text('RM ${hotel.price} per night'),
              const SizedBox(height: 8),
              Text(
                'Distance from ${_me == null ? 'FCSIT' : 'your location'}: '
                '${_hotelDistanceMeters(hotel)} m',
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  key: const Key('selectHotelButton'),
                  onPressed: () => Navigator.pop(sheetContext, hotel),
                  child: const Text('Select Hotel'),
                ),
              ),
            ],
          ),
        ),
      ),
    );

    if (!mounted || selectedHotel == null) return;
    setState(() => _selected = selectedHotel);
    final name = selectedHotel.name.isEmpty
        ? 'Unnamed hotel'
        : selectedHotel.name;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('$name selected.')),
    );
  }

  int _hotelDistanceMeters(Hotel hotel) {
    final origin = _me ?? fcsit;
    return (distanceKm(
              origin.latitude,
              origin.longitude,
              hotel.latitude,
              hotel.longitude,
            ) *
            1000)
        .round();
  }

  Future<void> _locate() async {
    final r = await widget.location.current();
    if (!mounted) return;
    switch (r.status) {
      case LocationStatus.serviceOff:
        _say(
          'Location is turned off. Turn on GPS to find the nearest hotel.',
          error: true,
        );
      case LocationStatus.denied:
        _say(
          'Location permission is denied. Allow it to find the nearest '
          'hotel.',
          error: true,
        );
      case LocationStatus.deniedForever:
        _say(
          'Location permission is blocked. Enable it in your device '
          'settings.',
          error: true,
        );
      case LocationStatus.ok:
        final lat = r.latitude!;
        final lng = r.longitude!;
        final hotels = await widget.hotels.watch().first;
        if (!mounted) return;
        final h = nearestHotel(lat, lng, hotels);
        setState(() {
          _me = LatLng(lat, lng);
          _selected = h;
        });
        if (h == null) {
          _say('No hotels found yet.');
        } else {
          final km = distanceKm(lat, lng, h.latitude, h.longitude);
          final name = h.name.isEmpty ? 'Unnamed hotel' : h.name;
          _say('Nearest hotel: $name, ${km.toStringAsFixed(1)} km away');
        }
        _map.move(LatLng(lat, lng), 14);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Hotels near FCSIT')),
      body: StreamBuilder<List<Hotel>>(
        stream: _stream,
        builder: (context, snapshot) {
          final hotels = snapshot.data ?? const <Hotel>[];
          return Stack(
            children: [
              FlutterMap(
                mapController: _map,
                options: const MapOptions(
                  initialCenter: fcsit,
                  initialZoom: 15.0,
                  minZoom: 5.0,
                  maxZoom: 19.0,
                ),
                children: [
                  if (widget.showTiles)
                    TileLayer(
                      urlTemplate:
                          'https://api.maptiler.com/maps/openstreetmap/{z}/{x}/{y}.jpg'
                          '?key=$mapTilerKey',
                      userAgentPackageName: 'com.example.hotel_reservation_app',
                    ),
                  MarkerLayer(
                    rotate: true,
                    markers: [
                      for (final h in hotels)
                        Marker(
                          point: LatLng(h.latitude, h.longitude),
                          width: 44,
                          height: 44,
                          child: Tooltip(
                            message: h.name.isEmpty ? 'Hotel' : h.name,
                            child: GestureDetector(
                              key: Key('hotelMarker-${h.id}'),
                              onTap: () => _showHotelDetails(h),
                              child: const Icon(
                                Icons.location_on,
                                size: 44,
                                color: Color(0xFF740001),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                  if (_me != null)
                    MarkerLayer(
                      rotate: true,
                      markers: [
                        Marker(
                          point: _me!,
                          width: 36,
                          height: 36,
                          child: const Icon(
                            Icons.my_location,
                            size: 32,
                            color: Colors.blue,
                          ),
                        ),
                      ],
                    ),
                ],
              ),
              if (snapshot.connectionState == ConnectionState.waiting)
                const Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  child: LinearProgressIndicator(),
                ),
              if (snapshot.hasError)
                const Positioned(
                  top: 8,
                  left: 8,
                  right: 8,
                  child: Card(
                    child: ListTile(
                      leading: Icon(Icons.error_outline),
                      title: Text('Could not load hotels.'),
                    ),
                  ),
                )
              else if (_message != null)
                Positioned(
                  top: 8,
                  left: 8,
                  right: 8,
                  child: Card(
                    color: _messageIsError
                        ? Theme.of(context).colorScheme.errorContainer
                        : const Color(0xFFFFF9EA),
                    child: ListTile(
                      leading: Icon(
                        _messageIsError ? Icons.location_off : Icons.hotel,
                      ),
                      title: Text(_message!),
                    ),
                  ),
                ),
              Positioned(
                right: 12,
                bottom: _selected == null ? 16 : 110,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    FloatingActionButton.small(
                      heroTag: 'zoomIn',
                      tooltip: 'Zoom in',
                      onPressed: () =>
                          _map.move(_map.camera.center, _map.camera.zoom + 1.0),
                      child: const Icon(Icons.add),
                    ),
                    const SizedBox(height: 8),
                    FloatingActionButton.small(
                      heroTag: 'zoomOut',
                      tooltip: 'Zoom out',
                      onPressed: () =>
                          _map.move(_map.camera.center, _map.camera.zoom - 1.0),
                      child: const Icon(Icons.remove),
                    ),
                    const SizedBox(height: 8),
                    FloatingActionButton.small(
                      heroTag: 'fcsit',
                      tooltip: 'Centre on FCSIT',
                      onPressed: () => _map.move(fcsit, 15),
                      child: const Icon(Icons.school),
                    ),
                    const SizedBox(height: 8),
                    FloatingActionButton.extended(
                      key: const Key('locateButton'),
                      heroTag: 'locate',
                      tooltip: 'Locate me',
                      onPressed: _locate,
                      icon: const Icon(Icons.my_location),
                      label: const Text('Locate me'),
                    ),
                  ],
                ),
              ),
              if (_selected != null)
                Positioned(
                  left: 8,
                  right: 8,
                  bottom: 8,
                  child: Card(
                    child: ListTile(
                      leading: const Icon(Icons.hotel),
                      title: Text(
                        _selected!.name.isEmpty
                            ? 'Unnamed hotel'
                            : _selected!.name,
                      ),
                      subtitle: Text(
                        '${_selected!.address}\nRM ${_selected!.price} per night',
                      ),
                      isThreeLine: true,
                      trailing: IconButton(
                        tooltip: 'Close',
                        icon: const Icon(Icons.close),
                        onPressed: () => setState(() => _selected = null),
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
