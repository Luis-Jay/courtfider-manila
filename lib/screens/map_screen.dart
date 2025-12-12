import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:provider/provider.dart';
import '../providers/court_provider.dart';
import '../models/court.dart';
import 'court_details_screen.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  GoogleMapController? _mapController;
  final Set<Marker> _markers = {};
  bool _isMapInitialized = false;

  // Default location: Manila, Philippines
  static const LatLng _defaultLocation = LatLng(14.5995, 120.9842);

  @override
  void initState() {
    super.initState();
    _initializeMap();
  }

  Future<void> _initializeMap() async {
    final courtProvider = Provider.of<CourtProvider>(context, listen: false);

    // Get current location
    try {
      await courtProvider.getCurrentLocation();
      final position = courtProvider.currentPosition;
      if (position != null && _mapController != null) {
        _mapController!.animateCamera(
          CameraUpdate.newLatLngZoom(
            LatLng(position.latitude, position.longitude),
            14.0,
          ),
        );
      }
    } catch (e) {
      // Error getting location: $e
    }

    // Load courts and create markers
    _loadCourtMarkers();
  }

  void _loadCourtMarkers() {
    final courtProvider = Provider.of<CourtProvider>(context, listen: false);
    final courts = courtProvider.courts;

    _markers.clear();

    for (final court in courts) {
      final marker = Marker(
        markerId: MarkerId(court.id),
        position: LatLng(court.latitude, court.longitude),
        infoWindow: InfoWindow(
          title: court.name,
          snippet: court.address,
          onTap: () => _onMarkerTapped(court),
        ),
        icon: BitmapDescriptor.defaultMarkerWithHue(
          _getMarkerColor(court.type),
        ),
      );
      _markers.add(marker);
    }

    if (_isMapInitialized) {
      setState(() {});
    }
  }

  double _getMarkerColor(CourtType type) {
    switch (type) {
      case CourtType.indoor:
        return BitmapDescriptor.hueBlue;
      case CourtType.outdoor:
        return BitmapDescriptor.hueGreen;
      case CourtType.barangay:
        return BitmapDescriptor.hueOrange;
      case CourtType.private:
        return BitmapDescriptor.hueRed;
    }
  }

  void _onMarkerTapped(Court court) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => CourtDetailsScreen(court: court),
      ),
    );
  }

  void _onMapCreated(GoogleMapController controller) {
    _mapController = controller;
    setState(() => _isMapInitialized = true);
    _loadCourtMarkers();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Reload markers when courts change
    _loadCourtMarkers();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<CourtProvider>(
      builder: (context, courtProvider, _) {
        return Scaffold(
          appBar: AppBar(
            title: const Text('Map View'),
            backgroundColor: Colors.orange,
          ),
          body: Stack(
            children: [
              // Check if Google Maps is available
              FutureBuilder<bool>(
                future: _checkMapsAvailability(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (snapshot.hasData && snapshot.data == true) {
                    return GoogleMap(
                      onMapCreated: _onMapCreated,
                      initialCameraPosition: CameraPosition(
                        target: courtProvider.currentPosition != null
                            ? LatLng(
                                courtProvider.currentPosition!.latitude,
                                courtProvider.currentPosition!.longitude,
                              )
                            : _defaultLocation,
                        zoom: 14.0,
                      ),
                      markers: _markers,
                      myLocationEnabled: true,
                      myLocationButtonEnabled: true,
                      zoomControlsEnabled: true,
                      mapType: MapType.normal,
                    );
                  } else {
                    return _buildMapsUnavailableView();
                  }
                },
              ),
              if (courtProvider.isLoading)
                const Center(
                  child: CircularProgressIndicator(),
                ),
              // Search bar overlay
              Positioned(
                top: 16,
                left: 16,
                right: 16,
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.1),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: TextField(
                    decoration: const InputDecoration(
                      hintText: 'Search courts...',
                      prefixIcon: Icon(Icons.search),
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    ),
                    onChanged: (value) {
                      courtProvider.searchCourts(value);
                    },
                  ),
                ),
              ),
              // Filter buttons
              Positioned(
                top: 80,
                left: 16,
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _buildFilterChip('All', null),
                      const SizedBox(width: 8),
                      _buildFilterChip('Indoor', CourtType.indoor),
                      const SizedBox(width: 8),
                      _buildFilterChip('Outdoor', CourtType.outdoor),
                      const SizedBox(width: 8),
                      _buildFilterChip('Barangay', CourtType.barangay),
                      const SizedBox(width: 8),
                      _buildFilterChip('Private', CourtType.private),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildFilterChip(String label, CourtType? type) {
    return Consumer<CourtProvider>(
      builder: (context, courtProvider, _) {
        final isSelected = courtProvider.filterType == type;
        return FilterChip(
          label: Text(label),
          selected: isSelected,
          onSelected: (selected) {
            courtProvider.filterByType(selected ? type : null);
          },
          backgroundColor: Colors.white,
          selectedColor: Colors.orange.withValues(alpha: 0.2),
          checkmarkColor: Colors.orange,
        );
      },
    );
  }

  // Check if Google Maps is available (basic check for API key)
  Future<bool> _checkMapsAvailability() async {
    // Simple check - in a real app, you'd check for API key validity
    // For now, we'll assume it's available and handle errors gracefully
    await Future.delayed(const Duration(milliseconds: 500));
    return true; // Return true for now, errors will be caught by the map widget
  }

  // Show a fallback view when maps are not available
  Widget _buildMapsUnavailableView() {
    return Container(
      color: Colors.grey.shade100,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.map_outlined,
              size: 80,
              color: Colors.grey.shade400,
            ),
            const SizedBox(height: 16),
            Text(
              'Map Unavailable',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32),
              child: Text(
                'Google Maps requires proper API configuration. Please check your Firebase setup and Google Maps API key.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey.shade600),
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () {
                // Navigate back to home screen
                Navigator.of(context).pop();
              },
              icon: const Icon(Icons.arrow_back),
              label: const Text('Back to Courts'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.orange,
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _mapController?.dispose();
    super.dispose();
  }
}
