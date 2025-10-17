import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';
import 'package:provider/provider.dart';
import 'dart:math';
import '../services/firestore_service.dart';
import '../models/post_model.dart';
import '../config/mapbox_config.dart';
import '../providers/theme_provider.dart';

class MapWidget extends StatefulWidget {
  const MapWidget({super.key});

  @override
  State<MapWidget> createState() => _MapWidgetState();
}

class _MapWidgetState extends State<MapWidget> {
  final MapController _mapController = MapController();
  final FirestoreService _firestoreService = FirestoreService();
  List<PostMarker> _postMarkers = [];
  bool _isLoading = true;
  String _currentMapStyle = MapboxConfig.defaultStyle;
  LatLng? _currentLocation;
  bool _isLoadingLocation = false;

  @override
  void initState() {
    super.initState();
    _loadPostsWithLocation();
    _getCurrentLocationOnInit();
  }

  Future<void> _getCurrentLocationOnInit() async {
    try {
      // Check if location services are enabled
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        print('Location services are disabled');
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        print('Location permission not granted');
        return; // Don't auto-request, user can tap button
      }

      print('Getting current location...');
      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      ).timeout(const Duration(seconds: 10));

      print('Location obtained: ${position.latitude}, ${position.longitude}');

      if (mounted) {
        setState(() {
          _currentLocation = LatLng(position.latitude, position.longitude);
        });
        print('Current location set: $_currentLocation');

        // Trigger a rebuild to ensure marker shows
        Future.delayed(const Duration(milliseconds: 100), () {
          if (mounted) {
            setState(() {});
          }
        });
      }
    } catch (e) {
      // Silently fail - user can manually request location
      print('Auto location failed: $e');
    }
  }

  Future<void> _loadPostsWithLocation() async {
    try {
      final snapshot = await _firestoreService.getPostsStream(limit: 100).first;
      final posts =
          snapshot.docs
              .map((doc) => PostModel.fromFirestore(doc))
              .where(
                (post) =>
                    post.location.isNotEmpty &&
                    post.location.toLowerCase() != 'unknown',
              )
              .toList();

      print('Found ${posts.length} posts with location data');

      final markers = <PostMarker>[];
      final locationGroups = <String, List<PostModel>>{};

      // Group posts by location
      for (var post in posts) {
        print('Processing post location: "${post.location}"');
        final coords = _parseLocation(post.location);
        if (coords != null) {
          final locationKey =
              '${coords.latitude.toStringAsFixed(6)},${coords.longitude.toStringAsFixed(6)}';
          locationGroups.putIfAbsent(locationKey, () => []).add(post);
        }
      }

      // Create markers with offsets for overlapping locations
      for (var entry in locationGroups.entries) {
        final locationKey = entry.key;
        final postsAtLocation = entry.value;
        final coords = _parseLocationKey(locationKey);

        if (coords != null) {
          for (int i = 0; i < postsAtLocation.length; i++) {
            final post = postsAtLocation[i];
            LatLng markerPosition = coords;

            // Apply offset if multiple posts at same location
            if (postsAtLocation.length > 1) {
              markerPosition = _applyMarkerOffset(
                coords,
                i,
                postsAtLocation.length,
              );
            }

            markers.add(
              PostMarker(
                position: markerPosition,
                post: post,
                isGrouped: postsAtLocation.length > 1,
                groupIndex: i,
                groupSize: postsAtLocation.length,
              ),
            );
            print(
              'Added marker at ${markerPosition.latitude}, ${markerPosition.longitude}',
            );
          }
        }
      }

      print('Total markers created: ${markers.length}');

      if (mounted) {
        setState(() {
          _postMarkers = markers;
          _isLoading = false;
        });

        // Auto-fit bounds to show all markers
        if (markers.isNotEmpty) {
          _fitMapToMarkers();
        }
      }
    } catch (e) {
      print('Error loading posts with location: $e');
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  LatLng? _parseLocationKey(String locationKey) {
    try {
      final parts = locationKey.split(',');
      if (parts.length == 2) {
        final lat = double.parse(parts[0]);
        final lng = double.parse(parts[1]);
        return LatLng(lat, lng);
      }
    } catch (e) {
      print('Error parsing location key: $e');
    }
    return null;
  }

  LatLng _applyMarkerOffset(LatLng basePosition, int index, int totalCount) {
    // Create a small circular offset pattern for overlapping markers
    const double offsetDistance = 0.0002; // Small offset in degrees
    final double angle =
        (2 * pi * index) / totalCount; // Distribute evenly in circle

    final double latOffset = offsetDistance * cos(angle);
    final double lngOffset = offsetDistance * sin(angle);

    return LatLng(
      basePosition.latitude + latOffset,
      basePosition.longitude + lngOffset,
    );
  }

  String _getShortLocation(String location) {
    // If it's coordinates format, extract just the first part
    if (location.contains('Lat:') && location.contains('Lng:')) {
      return 'Location';
    }

    // If it's an address, get the first part (street or area)
    if (location.contains(',')) {
      final parts = location.split(',');
      return parts.first.trim();
    }

    // Return as is if short enough
    if (location.length <= 20) {
      return location;
    }

    // Truncate if too long
    return '${location.substring(0, 17)}...';
  }

  LatLng? _parseLocation(String location) {
    try {
      // Remove any whitespace
      final cleanLocation = location.trim();

      // Try to parse "Lat: XX.XXXX, Lng: YY.YYYY" format
      if (cleanLocation.contains('Lat:') && cleanLocation.contains('Lng:')) {
        final parts = cleanLocation.split(',');
        if (parts.length >= 2) {
          final latStr = parts[0].replaceAll('Lat:', '').trim();
          final lngStr = parts[1].replaceAll('Lng:', '').trim();

          final lat = double.parse(latStr);
          final lng = double.parse(lngStr);

          // Validate coordinates
          if (lat >= -90 && lat <= 90 && lng >= -180 && lng <= 180) {
            print('Parsed location: $lat, $lng from "$location"');
            return LatLng(lat, lng);
          }
        }
      }

      // Try to parse "lat,lng" format
      if (cleanLocation.contains(',') && !cleanLocation.contains('Lat:')) {
        final parts = cleanLocation.split(',');
        if (parts.length >= 2) {
          final lat = double.parse(parts[0].trim());
          final lng = double.parse(parts[1].trim());

          if (lat >= -90 && lat <= 90 && lng >= -180 && lng <= 180) {
            print('Parsed location: $lat, $lng from "$location"');
            return LatLng(lat, lng);
          }
        }
      }
    } catch (e) {
      print('Error parsing location "$location": $e');
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDark = themeProvider.isDarkMode;

    return Container(
      height: 400,
      margin: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.5 : 0.2),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Stack(
          children: [
            FlutterMap(
              mapController: _mapController,
              options: MapOptions(
                initialCenter: const LatLng(
                  40.7128,
                  -74.0060,
                ), // Default: New York
                initialZoom: 12.0,
                minZoom: 3.0,
                maxZoom: 18.0,
              ),
              children: [
                TileLayer(
                  urlTemplate: MapboxConfig.getTileUrl(_currentMapStyle),
                  additionalOptions: const {
                    'accessToken': MapboxConfig.accessToken,
                    'id': 'mapbox.streets',
                  },
                  userAgentPackageName: 'com.example.metro_mind',
                  maxZoom: 19,
                ),
                MarkerLayer(
                  markers: [
                    // Post markers with labels
                    ..._postMarkers.map((postMarker) {
                      final bool isReport = postMarker.post.tags.contains(
                        '#report',
                      );

                      final Color markerColor =
                          isReport ? Colors.red : const Color(0xFF3B82F6);
                      final IconData markerIcon =
                          isReport ? Icons.report_problem : Icons.push_pin;

                      return Marker(
                        point: postMarker.position,
                        width: 120,
                        height: 80,
                        child: GestureDetector(
                          onTap: () => _showPostPreview(postMarker.post),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              // Marker pin with grouping indicator
                              Stack(
                                clipBehavior: Clip.none,
                                children: [
                                  Container(
                                    width: 45,
                                    height: 45,
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(
                                        colors: [
                                          markerColor,
                                          markerColor.withOpacity(0.8),
                                        ],
                                        begin: Alignment.topLeft,
                                        end: Alignment.bottomRight,
                                      ),
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color:
                                            postMarker.isGrouped
                                                ? Colors.yellow
                                                : Colors.white,
                                        width: postMarker.isGrouped ? 2 : 3,
                                      ),
                                      boxShadow: [
                                        BoxShadow(
                                          color: markerColor.withOpacity(0.5),
                                          blurRadius: 8,
                                          offset: const Offset(0, 3),
                                        ),
                                      ],
                                    ),
                                    child: Icon(
                                      markerIcon,
                                      color: Colors.white,
                                      size: 24,
                                    ),
                                  ),
                                  // Group indicator badge
                                  if (postMarker.isGrouped)
                                    Positioned(
                                      top: -5,
                                      right: -5,
                                      child: Container(
                                        width: 20,
                                        height: 20,
                                        decoration: BoxDecoration(
                                          color: Colors.orange,
                                          shape: BoxShape.circle,
                                          border: Border.all(
                                            color: Colors.white,
                                            width: 2,
                                          ),
                                          boxShadow: [
                                            BoxShadow(
                                              color: Colors.black.withOpacity(
                                                0.3,
                                              ),
                                              blurRadius: 4,
                                              offset: const Offset(0, 2),
                                            ),
                                          ],
                                        ),
                                        child: Center(
                                          child: Text(
                                            '${postMarker.groupIndex + 1}',
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontSize: 10,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              // Label with group info
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color:
                                      postMarker.isGrouped
                                          ? Colors.orange.withOpacity(0.9)
                                          : Colors.white,
                                  borderRadius: BorderRadius.circular(12),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withValues(
                                        alpha: 0.2,
                                      ),
                                      blurRadius: 4,
                                      offset: const Offset(0, 2),
                                    ),
                                  ],
                                ),
                                child: Text(
                                  postMarker.isGrouped
                                      ? '${postMarker.groupIndex + 1}/${postMarker.groupSize} - ${_getShortLocation(postMarker.post.location)}'
                                      : _getShortLocation(
                                        postMarker.post.location,
                                      ),
                                  style: TextStyle(
                                    color:
                                        postMarker.isGrouped
                                            ? Colors.white
                                            : const Color(0xFF1E293B),
                                    fontSize: 10,
                                    fontWeight: FontWeight.w600,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }),
                    // Current location marker with label
                    if (_currentLocation != null)
                      Marker(
                        point: _currentLocation!,
                        width: 120,
                        height: 80,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            // Marker pin
                            Container(
                              width: 50,
                              height: 50,
                              decoration: BoxDecoration(
                                color: Colors.green.withValues(alpha: 0.3),
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: Colors.green,
                                  width: 3,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.green.withValues(alpha: 0.5),
                                    blurRadius: 8,
                                    offset: const Offset(0, 3),
                                  ),
                                ],
                              ),
                              child: const Icon(
                                Icons.my_location,
                                color: Colors.green,
                                size: 28,
                              ),
                            ),
                            const SizedBox(height: 4),
                            // Label
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.green,
                                borderRadius: BorderRadius.circular(12),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.2),
                                    blurRadius: 4,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: const Text(
                                'You are here',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ],
            ),

            // Loading overlay
            if (_isLoading)
              Container(
                color: Colors.black.withValues(alpha: 0.5),
                child: const Center(
                  child: CircularProgressIndicator(color: Color(0xFF3B82F6)),
                ),
              ),

            // Map controls
            Positioned(
              top: 16,
              right: 16,
              child: Column(
                children: [
                  _MapButton(
                    icon: Icons.add,
                    onPressed: () {
                      _mapController.move(
                        _mapController.camera.center,
                        _mapController.camera.zoom + 1,
                      );
                    },
                  ),
                  const SizedBox(height: 8),
                  _MapButton(
                    icon: Icons.remove,
                    onPressed: () {
                      _mapController.move(
                        _mapController.camera.center,
                        _mapController.camera.zoom - 1,
                      );
                    },
                  ),
                  const SizedBox(height: 8),
                  _isLoadingLocation
                      ? Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color:
                              isDark ? const Color(0xFF2A2A2A) : Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color:
                                isDark
                                    ? const Color(
                                      0xFF3B82F6,
                                    ).withValues(alpha: 0.3)
                                    : const Color(0xFFE2E8F0),
                            width: 1.5,
                          ),
                        ),
                        child: const Center(
                          child: SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Color(0xFF3B82F6),
                            ),
                          ),
                        ),
                      )
                      : _MapButton(
                        icon: Icons.my_location,
                        onPressed: _centerOnUserLocation,
                      ),
                  const SizedBox(height: 8),
                  _MapButton(
                    icon: Icons.refresh,
                    onPressed: () {
                      setState(() => _isLoading = true);
                      _loadPostsWithLocation();
                    },
                  ),
                  const SizedBox(height: 8),
                  _MapButton(
                    icon: Icons.layers,
                    onPressed: _showMapStyleSelector,
                  ),
                ],
              ),
            ),

            // Enhanced info badges
            Positioned(
              top: 16,
              left: 16,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Post count badge - clickable
                  GestureDetector(
                    onTap: _showAllPostsAndReports,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFF3B82F6), Color(0xFF2563EB)],
                        ),
                        borderRadius: BorderRadius.circular(25),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(
                              0xFF3B82F6,
                            ).withValues(alpha: 0.4),
                            blurRadius: 8,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.map, color: Colors.white, size: 18),
                          const SizedBox(width: 6),
                          Text(
                            '${_postMarkers.length}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            _postMarkers.length == 1 ? 'Post' : 'Posts',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  // Current location indicator
                  if (_currentLocation != null) ...[
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.green,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.green.withValues(alpha: 0.4),
                            blurRadius: 6,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.my_location,
                            color: Colors.white,
                            size: 14,
                          ),
                          SizedBox(width: 4),
                          Text(
                            'Your Location',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _fitMapToMarkers() {
    if (_postMarkers.isEmpty) return;

    // Calculate bounds
    double minLat = _postMarkers.first.position.latitude;
    double maxLat = _postMarkers.first.position.latitude;
    double minLng = _postMarkers.first.position.longitude;
    double maxLng = _postMarkers.first.position.longitude;

    for (var marker in _postMarkers) {
      if (marker.position.latitude < minLat) {
        minLat = marker.position.latitude;
      }
      if (marker.position.latitude > maxLat) {
        maxLat = marker.position.latitude;
      }
      if (marker.position.longitude < minLng) {
        minLng = marker.position.longitude;
      }
      if (marker.position.longitude > maxLng) {
        maxLng = marker.position.longitude;
      }
    }

    // Include current location in bounds if available
    if (_currentLocation != null) {
      if (_currentLocation!.latitude < minLat) {
        minLat = _currentLocation!.latitude;
      }
      if (_currentLocation!.latitude > maxLat) {
        maxLat = _currentLocation!.latitude;
      }
      if (_currentLocation!.longitude < minLng) {
        minLng = _currentLocation!.longitude;
      }
      if (_currentLocation!.longitude > maxLng) {
        maxLng = _currentLocation!.longitude;
      }
    }

    // Calculate center and zoom
    final centerLat = (minLat + maxLat) / 2;
    final centerLng = (minLng + maxLng) / 2;
    final center = LatLng(centerLat, centerLng);

    // Calculate appropriate zoom level
    final latDiff = maxLat - minLat;
    final lngDiff = maxLng - minLng;
    final maxDiff = latDiff > lngDiff ? latDiff : lngDiff;

    double zoom = 13.0;
    if (maxDiff > 0.1) {
      zoom = 10.0;
    } else if (maxDiff > 0.05) {
      zoom = 11.0;
    } else if (maxDiff > 0.01) {
      zoom = 12.0;
    } else if (maxDiff > 0.005) {
      zoom = 13.0;
    } else {
      zoom = 14.0;
    }

    _mapController.move(center, zoom);
  }

  Future<void> _centerOnUserLocation() async {
    if (!mounted) return;

    setState(() => _isLoadingLocation = true);

    try {
      // Check if location services are enabled
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        throw Exception('Location services are disabled. Please enable GPS.');
      }

      // Check permissions
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          throw Exception('Location permission denied');
        }
      }

      if (permission == LocationPermission.deniedForever) {
        throw Exception(
          'Location permission permanently denied. Please enable in settings.',
        );
      }

      print('Getting current position for centering...');

      // Get current position with timeout
      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      ).timeout(
        const Duration(seconds: 10),
        onTimeout: () {
          throw Exception('Location request timed out');
        },
      );

      print('Position obtained: ${position.latitude}, ${position.longitude}');

      if (mounted) {
        setState(() {
          _currentLocation = LatLng(position.latitude, position.longitude);
        });

        print('Moving map to: $_currentLocation');
        _mapController.move(_currentLocation!, 15.0);

        // Force a rebuild to show the marker
        Future.delayed(const Duration(milliseconds: 100), () {
          if (mounted) setState(() {});
        });

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.check_circle, color: Colors.white, size: 16),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Location: ${position.latitude.toStringAsFixed(4)}, ${position.longitude.toStringAsFixed(4)}',
                  ),
                ),
              ],
            ),
            backgroundColor: Colors.green,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    } catch (e) {
      print('Error getting location: $e');
      if (mounted) {
        // Fallback to first marker if available
        if (_postMarkers.isNotEmpty) {
          _mapController.move(_postMarkers.first.position, 14.0);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Centered on nearest post'),
              duration: Duration(seconds: 2),
            ),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Error: ${e.toString()}'),
              backgroundColor: Colors.orange,
              duration: const Duration(seconds: 4),
            ),
          );
        }
      }
    } finally {
      if (mounted) {
        setState(() => _isLoadingLocation = false);
      }
    }
  }

  void _showMapStyleSelector() {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF2A2A2A),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Map Style',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),
                _MapStyleOption(
                  title: 'Streets',
                  subtitle: 'Default street map',
                  icon: Icons.map,
                  isSelected: _currentMapStyle == MapboxConfig.streetsStyle,
                  onTap: () {
                    setState(
                      () => _currentMapStyle = MapboxConfig.streetsStyle,
                    );
                    Navigator.pop(context);
                  },
                ),
                _MapStyleOption(
                  title: 'Dark',
                  subtitle: 'Dark theme map',
                  icon: Icons.dark_mode,
                  isSelected: _currentMapStyle == MapboxConfig.darkStyle,
                  onTap: () {
                    setState(() => _currentMapStyle = MapboxConfig.darkStyle);
                    Navigator.pop(context);
                  },
                ),
                _MapStyleOption(
                  title: 'Satellite',
                  subtitle: 'Satellite imagery',
                  icon: Icons.satellite,
                  isSelected: _currentMapStyle == MapboxConfig.satelliteStyle,
                  onTap: () {
                    setState(
                      () => _currentMapStyle = MapboxConfig.satelliteStyle,
                    );
                    Navigator.pop(context);
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showAllPostsAndReports() {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1E1E1E),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      isScrollControlled: true,
      builder: (context) {
        return _PostsAndReportsModal(
          postMarkers: _postMarkers,
          mapController: _mapController,
        );
      },
    );
  }

  void _showPostPreview(PostModel post) {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF2A2A2A),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      radius: 20,
                      backgroundColor: const Color(0xFF3B82F6),
                      child: Text(
                        post.authorName[0].toUpperCase(),
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            post.authorName,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Row(
                            children: [
                              const Icon(
                                Icons.location_on,
                                size: 12,
                                color: Color(0xFF3B82F6),
                              ),
                              const SizedBox(width: 4),
                              Expanded(
                                child: Text(
                                  post.location,
                                  style: const TextStyle(
                                    color: Color(0xFF3B82F6),
                                    fontSize: 12,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  post.content,
                  style: const TextStyle(color: Colors.white),
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Icon(
                      Icons.favorite,
                      size: 16,
                      color: Colors.red.withValues(alpha: 0.7),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '${post.likesCount}',
                      style: const TextStyle(color: Colors.grey),
                    ),
                    const SizedBox(width: 16),
                    Icon(
                      Icons.comment,
                      size: 16,
                      color: Colors.grey.withValues(alpha: 0.7),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '${post.commentsCount}',
                      style: const TextStyle(color: Colors.grey),
                    ),
                    const Spacer(),
                    TextButton(
                      onPressed: () {
                        Navigator.pop(context);
                        // Navigate to post detail
                      },
                      child: const Text('View Post'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _MapButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onPressed;

  const _MapButton({required this.icon, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDark = themeProvider.isDarkMode;

    return Container(
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF2A2A2A) : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color:
              isDark
                  ? const Color(0xFF3B82F6).withValues(alpha: 0.3)
                  : const Color(0xFFE2E8F0),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.4 : 0.1),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: IconButton(
        icon: Icon(icon, color: const Color(0xFF3B82F6)),
        onPressed: onPressed,
        iconSize: 22,
        padding: const EdgeInsets.all(10),
        constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
      ),
    );
  }
}

class PostMarker {
  final LatLng position;
  final PostModel post;
  final bool isGrouped;
  final int groupIndex;
  final int groupSize;

  PostMarker({
    required this.position,
    required this.post,
    this.isGrouped = false,
    this.groupIndex = 0,
    this.groupSize = 1,
  });
}

class _PostsAndReportsModal extends StatefulWidget {
  final List<PostMarker> postMarkers;
  final MapController mapController;

  const _PostsAndReportsModal({
    required this.postMarkers,
    required this.mapController,
  });

  @override
  State<_PostsAndReportsModal> createState() => _PostsAndReportsModalState();
}

class _PostsAndReportsModalState extends State<_PostsAndReportsModal> {
  String selectedFilter = 'all'; // 'all', 'posts', 'reports'

  @override
  Widget build(BuildContext context) {
    // Separate posts and reports
    final allPosts = widget.postMarkers.map((marker) => marker.post).toList();
    final reports =
        allPosts.where((post) => post.tags.contains('#report')).toList();
    final regularPosts =
        allPosts.where((post) => !post.tags.contains('#report')).toList();

    List<PostModel> displayedPosts = allPosts;
    if (selectedFilter == 'posts') {
      displayedPosts = regularPosts;
    } else if (selectedFilter == 'reports') {
      displayedPosts = reports;
    }

    return DraggableScrollableSheet(
      initialChildSize: 0.7,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      builder: (context, scrollController) {
        return Container(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              // Handle bar
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey[600],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 16),

              // Header
              Row(
                children: [
                  const Icon(Icons.map, color: Color(0xFF3B82F6), size: 24),
                  const SizedBox(width: 8),
                  const Text(
                    'Map Posts & Reports',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close, color: Colors.grey),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Filter tabs
              Container(
                decoration: BoxDecoration(
                  color: const Color(0xFF2A2A2A),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: _FilterTab(
                        title: 'All (${allPosts.length})',
                        isSelected: selectedFilter == 'all',
                        onTap: () => setState(() => selectedFilter = 'all'),
                      ),
                    ),
                    Expanded(
                      child: _FilterTab(
                        title: 'Posts (${regularPosts.length})',
                        isSelected: selectedFilter == 'posts',
                        onTap: () => setState(() => selectedFilter = 'posts'),
                      ),
                    ),
                    Expanded(
                      child: _FilterTab(
                        title: 'Reports (${reports.length})',
                        isSelected: selectedFilter == 'reports',
                        onTap: () => setState(() => selectedFilter = 'reports'),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Posts list
              Expanded(
                child:
                    displayedPosts.isEmpty
                        ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                selectedFilter == 'reports'
                                    ? Icons.report_problem_outlined
                                    : Icons.post_add_outlined,
                                size: 64,
                                color: Colors.grey[600],
                              ),
                              const SizedBox(height: 16),
                              Text(
                                selectedFilter == 'reports'
                                    ? 'No reports found'
                                    : selectedFilter == 'posts'
                                    ? 'No posts found'
                                    : 'No posts or reports found',
                                style: TextStyle(
                                  color: Colors.grey[400],
                                  fontSize: 16,
                                ),
                              ),
                            ],
                          ),
                        )
                        : ListView.builder(
                          controller: scrollController,
                          itemCount: displayedPosts.length,
                          itemBuilder: (context, index) {
                            final post = displayedPosts[index];
                            final isReport = post.tags.contains('#report');

                            return Container(
                              margin: const EdgeInsets.only(bottom: 12),
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: const Color(0xFF2A2A2A),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color:
                                      isReport
                                          ? Colors.red.withOpacity(0.3)
                                          : const Color(
                                            0xFF3B82F6,
                                          ).withOpacity(0.3),
                                  width: 1,
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // Header
                                  Row(
                                    children: [
                                      CircleAvatar(
                                        radius: 16,
                                        backgroundColor:
                                            isReport
                                                ? Colors.red
                                                : const Color(0xFF3B82F6),
                                        backgroundImage:
                                            post.authorPhotoURL.isNotEmpty
                                                ? NetworkImage(
                                                  post.authorPhotoURL,
                                                )
                                                : null,
                                        child:
                                            post.authorPhotoURL.isEmpty
                                                ? Text(
                                                  post.authorName.isNotEmpty
                                                      ? post.authorName[0]
                                                          .toUpperCase()
                                                      : 'U',
                                                  style: const TextStyle(
                                                    color: Colors.white,
                                                    fontSize: 12,
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                                )
                                                : null,
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Row(
                                              children: [
                                                Text(
                                                  post.authorName,
                                                  style: const TextStyle(
                                                    color: Colors.white,
                                                    fontWeight: FontWeight.bold,
                                                    fontSize: 14,
                                                  ),
                                                ),
                                                if (isReport) ...[
                                                  const SizedBox(width: 8),
                                                  Container(
                                                    padding:
                                                        const EdgeInsets.symmetric(
                                                          horizontal: 6,
                                                          vertical: 2,
                                                        ),
                                                    decoration: BoxDecoration(
                                                      color: Colors.red,
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                            8,
                                                          ),
                                                    ),
                                                    child: const Text(
                                                      'REPORT',
                                                      style: TextStyle(
                                                        color: Colors.white,
                                                        fontSize: 10,
                                                        fontWeight:
                                                            FontWeight.bold,
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ],
                                            ),
                                            Row(
                                              children: [
                                                Icon(
                                                  Icons.location_on,
                                                  size: 12,
                                                  color:
                                                      isReport
                                                          ? Colors.red
                                                          : const Color(
                                                            0xFF3B82F6,
                                                          ),
                                                ),
                                                const SizedBox(width: 4),
                                                Expanded(
                                                  child: Text(
                                                    post.location,
                                                    style: TextStyle(
                                                      color:
                                                          isReport
                                                              ? Colors.red
                                                              : const Color(
                                                                0xFF3B82F6,
                                                              ),
                                                      fontSize: 11,
                                                    ),
                                                    maxLines: 1,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                      ),
                                      Text(
                                        post.formattedDate,
                                        style: TextStyle(
                                          color: Colors.grey[500],
                                          fontSize: 11,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 12),

                                  // Content
                                  Text(
                                    post.content,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 14,
                                    ),
                                    maxLines: 3,
                                    overflow: TextOverflow.ellipsis,
                                  ),

                                  // Image if available
                                  if (post.imageUrl.isNotEmpty) ...[
                                    const SizedBox(height: 12),
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(8),
                                      child: Image.network(
                                        post.imageUrl,
                                        height: 120,
                                        width: double.infinity,
                                        fit: BoxFit.cover,
                                        errorBuilder: (
                                          context,
                                          error,
                                          stackTrace,
                                        ) {
                                          return Container(
                                            height: 120,
                                            color: Colors.grey[800],
                                            child: const Center(
                                              child: Icon(
                                                Icons.image_not_supported,
                                                color: Colors.grey,
                                              ),
                                            ),
                                          );
                                        },
                                      ),
                                    ),
                                  ],

                                  const SizedBox(height: 12),

                                  // Actions
                                  Row(
                                    children: [
                                      Icon(
                                        Icons.favorite,
                                        size: 16,
                                        color: Colors.red.withOpacity(0.7),
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        post.formattedLikesCount,
                                        style: const TextStyle(
                                          color: Colors.grey,
                                          fontSize: 12,
                                        ),
                                      ),
                                      const SizedBox(width: 16),
                                      Icon(
                                        Icons.comment,
                                        size: 16,
                                        color: Colors.grey.withOpacity(0.7),
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        post.formattedCommentsCount,
                                        style: const TextStyle(
                                          color: Colors.grey,
                                          fontSize: 12,
                                        ),
                                      ),
                                      const Spacer(),
                                      GestureDetector(
                                        onTap: () {
                                          // Find the marker for this post and center map on it
                                          final marker = widget.postMarkers
                                              .firstWhere(
                                                (m) => m.post.id == post.id,
                                              );
                                          widget.mapController.move(
                                            marker.position,
                                            15.0,
                                          );
                                          Navigator.pop(context);
                                        },
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 12,
                                            vertical: 6,
                                          ),
                                          decoration: BoxDecoration(
                                            color:
                                                isReport
                                                    ? Colors.red.withOpacity(
                                                      0.2,
                                                    )
                                                    : const Color(
                                                      0xFF3B82F6,
                                                    ).withOpacity(0.2),
                                            borderRadius: BorderRadius.circular(
                                              16,
                                            ),
                                          ),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Icon(
                                                Icons.location_on,
                                                size: 14,
                                                color:
                                                    isReport
                                                        ? Colors.red
                                                        : const Color(
                                                          0xFF3B82F6,
                                                        ),
                                              ),
                                              const SizedBox(width: 4),
                                              Text(
                                                'Show on Map',
                                                style: TextStyle(
                                                  color:
                                                      isReport
                                                          ? Colors.red
                                                          : const Color(
                                                            0xFF3B82F6,
                                                          ),
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.w600,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _FilterTab extends StatelessWidget {
  final String title;
  final bool isSelected;
  final VoidCallback onTap;

  const _FilterTab({
    required this.title,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF3B82F6) : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          title,
          style: TextStyle(
            color: isSelected ? Colors.white : Colors.grey[400],
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
            fontSize: 12,
          ),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}

class _MapStyleOption extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  const _MapStyleOption({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color:
              isSelected
                  ? const Color(0xFF3B82F6)
                  : const Color(0xFF3B82F6).withValues(alpha: 0.2),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(
          icon,
          color: isSelected ? Colors.white : const Color(0xFF3B82F6),
          size: 24,
        ),
      ),
      title: Text(
        title,
        style: TextStyle(
          color: isSelected ? Colors.white : Colors.grey[300],
          fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: const TextStyle(color: Colors.grey, fontSize: 12),
      ),
      trailing:
          isSelected
              ? const Icon(Icons.check_circle, color: Color(0xFF3B82F6))
              : null,
      onTap: onTap,
    );
  }
}
