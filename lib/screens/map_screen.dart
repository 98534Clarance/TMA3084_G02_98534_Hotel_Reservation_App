import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:free_map/free_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:hotel_reservation_app/models/hotel.dart';
import 'package:hotel_reservation_app/services/firestore_service.dart';
import 'package:material_ui/material_ui.dart';

final mapTilerKey = dotenv.env['MAPTILER_KEY'] ?? '';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key, this.hotelsStream, this.hotelsStreamFactory});

  final Stream<List<Hotel>>? hotelsStream;
  final Stream<List<Hotel>> Function()? hotelsStreamFactory;

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  static const _fcSit = LatLng(1.46829, 110.42905);

  late final MapController _map;
  late Stream<List<Hotel>> _hotelsStream;
  final _searchController = TextEditingController();
  LatLng? _userLocation;
  bool _isWorking = false;

  @override
  void initState() {
    super.initState();
    _map = MapController();
    _hotelsStream = _createHotelsStream();
  }

  @override
  void dispose() {
    _map.dispose();
    _searchController.dispose();
    super.dispose();
  }

  Future<Position?> _getPosition() async {
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      _showMessage('Turn on location services and try again.');
      return null;
    }

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.deniedForever) {
      _showMessage(
        'Location permission is denied. Allow it in Settings to find the nearest hotel.',
      );
      return null;
    }
    if (permission == LocationPermission.denied) {
      _showMessage(
        'Location permission was denied. Allow access to find the nearest hotel.',
      );
      return null;
    }

    return Geolocator.getCurrentPosition();
  }

  Future<void> _searchPlace() async {
    if (_isWorking) return;

    final placeName = _searchController.text.trim();
    if (placeName.isEmpty) {
      _showMessage('Enter a place name to search.');
      return;
    }

    setState(() => _isWorking = true);
    try {
      final place = await FmService().getGeocode(address: placeName);
      if (!mounted) return;
      if (place == null) {
        _showMessage('No place found for "$placeName".');
        return;
      }

      final address = await FmService().getAddress(
        lat: place.lat,
        lng: place.lng,
      );
      if (!mounted) return;

      final location = address ?? place;
      _map.move(LatLng(location.lat, location.lng), _map.camera.zoom);
      _showMessage('Found: ${location.address}');
    } on Exception catch (error) {
      if (mounted) _showMessage('Could not search for "$placeName": $error');
    } finally {
      if (mounted) setState(() => _isWorking = false);
    }
  }

  Future<void> _locateMe(List<Hotel> hotels) async {
    setState(() => _isWorking = true);
    try {
      final position = await _getPosition();
      if (!mounted || position == null) return;

      final here = await FmService().getAddress(
        lat: position.latitude,
        lng: position.longitude,
      );
      if (!mounted) return;

      final location = LatLng(position.latitude, position.longitude);
      setState(() => _userLocation = location);
      _map.move(location, 16);
      debugPrint('You are at ${here?.address}');

      final nearestHotel = findNearestHotel(
        hotels: hotels,
        latitude: position.latitude,
        longitude: position.longitude,
      );
      if (nearestHotel == null) {
        _showMessage(
          'Your location is shown, but no hotels were found in Firestore.',
        );
        return;
      }

      final distance = Geolocator.distanceBetween(
        position.latitude,
        position.longitude,
        nearestHotel.latitude,
        nearestHotel.longitude,
      );
      final distanceText = distance < 1000
          ? '${distance.round()} m'
          : '${(distance / 1000).toStringAsFixed(1)} km';
      _showMessage('Nearest hotel: ${nearestHotel.name} ($distanceText away).');
    } on Exception catch (error) {
      if (mounted) _showMessage('Could not get your location: $error');
    } finally {
      if (mounted) setState(() => _isWorking = false);
    }
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  String _hotelStatus(AsyncSnapshot<List<Hotel>> snapshot) {
    if (snapshot.hasError) return 'Could not load hotels: ${snapshot.error}';
    if (!snapshot.hasData) return 'Loading hotels...';
    if (snapshot.data!.isEmpty) {
      return 'No hotel markers yet. Add hotels to Firestore.';
    }
    return '${snapshot.data!.length} hotel markers loaded.';
  }

  Stream<List<Hotel>> _createHotelsStream() {
    return widget.hotelsStreamFactory?.call() ??
        widget.hotelsStream ??
        FirestoreService().watchHotels();
  }

  void _retryHotels() {
    setState(() => _hotelsStream = _createHotelsStream());
  }

  Widget _mapButton(String label, String tooltip, VoidCallback? action) {
    return Tooltip(
      message: tooltip,
      child: ElevatedButton(onPressed: action, child: Text(label)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final hasMapTilerKey =
        mapTilerKey.isNotEmpty && mapTilerKey != 'YOUR_API_KEY';

    return StreamBuilder<List<Hotel>>(
      stream: _hotelsStream,
      builder: (context, snapshot) {
        final hotels = snapshot.data ?? const <Hotel>[];

        return Scaffold(
          appBar: AppBar(title: const Text('Lab 8 Map')),
          body: Column(
            children: [
              Expanded(
                child: FlutterMap(
                  mapController: _map,
                  options: const MapOptions(
                    initialCenter: _fcSit,
                    initialZoom: 15,
                    minZoom: 10,
                    maxZoom: 20,
                  ),
                  children: [
                    TileLayer(
                      urlTemplate:
                          'https://api.maptiler.com/maps/openstreetmap/{z}/{x}/{y}.jpg'
                          '?key=$mapTilerKey',
                      userAgentPackageName: 'com.example.lesson_08_widgets',
                    ),
                    MarkerLayer(
                      rotate: true,
                      markers: [
                        for (final hotel in hotels)
                          Marker(
                            point: LatLng(hotel.latitude, hotel.longitude),
                            child: Tooltip(
                              message:
                                  '${hotel.name}\n'
                                  'Latitude: ${hotel.latitude}\n'
                                  'Longitude: ${hotel.longitude}',
                              child: const Icon(
                                Icons.location_pin,
                                color: Colors.red,
                                size: 40,
                              ),
                            ),
                          ),
                        if (_userLocation != null)
                          Marker(
                            point: _userLocation!,
                            child: const Tooltip(
                              message: 'Your location',
                              child: Icon(
                                Icons.my_location,
                                color: Colors.blue,
                                size: 36,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              if (!hasMapTilerKey)
                const Padding(
                  padding: EdgeInsets.all(8),
                  child: Text('Add your MapTiler key to the root .env file.'),
                ),
              Padding(
                padding: const EdgeInsets.all(8),
                child: Column(
                  children: [
                    TextField(
                      key: const ValueKey('place-search-input'),
                      controller: _searchController,
                      enabled: !_isWorking,
                      textInputAction: TextInputAction.search,
                      onSubmitted: (_) => _searchPlace(),
                      decoration: InputDecoration(
                        labelText: 'Search for a place',
                        hintText: 'Enter a place name',
                        border: const OutlineInputBorder(),
                        suffixIcon: IconButton(
                          key: const ValueKey('place-search-button'),
                          tooltip: 'Search place',
                          onPressed: _isWorking ? null : _searchPlace,
                          icon: const Icon(Icons.search),
                        ),
                      ),
                    ),
                    Text(_hotelStatus(snapshot)),
                    if (snapshot.hasError)
                      ElevatedButton(
                        onPressed: _retryHotels,
                        child: const Text('Retry'),
                      ),
                    Wrap(
                      alignment: WrapAlignment.center,
                      spacing: 4,
                      children: [
                        _mapButton(
                          'Go to FCSIT',
                          'Center the map on FCSIT',
                          _isWorking ? null : () => _map.move(_fcSit, 15),
                        ),
                        _mapButton(
                          'Zoom in',
                          'Zoom in one level',
                          _isWorking
                              ? null
                              : () => _map.move(
                                  _map.camera.center,
                                  _map.camera.zoom + 1,
                                ),
                        ),
                        _mapButton(
                          'Rotate 45° clockwise',
                          'Rotate the map 45 degrees clockwise',
                          _isWorking
                              ? null
                              : () => _map.rotate(_map.camera.rotation + 45),
                        ),
                        _mapButton(
                          _isWorking ? 'Working...' : 'Locate me',
                          'Show your location and nearest hotel',
                          _isWorking ? null : () => _locateMe(hotels),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
