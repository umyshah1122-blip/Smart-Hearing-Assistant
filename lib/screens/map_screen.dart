import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:geolocator/geolocator.dart';
import 'package:url_launcher/url_launcher.dart';
import '../utils/constants.dart';
import '../services/location_service.dart';
import '../widgets/custom_card.dart';
import 'map_registry_stub.dart' if (dart.library.html) 'map_registry_web.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  final LocationService _locationService = LocationService();
  bool _isLoading = false;
  Position? _currentPosition;
  bool _mapRegistered = false;

  final List<Map<String, dynamic>> _clinics = [
    {
      "name": "Medical Hub",
      "subtitle": "Hospital & Emergency Services",
      "rating": 4.8,
      "address": "12 Main St, Medical District",
      "query": "hospital near me"
    },
    {
      "name": "City Audiology",
      "subtitle": "Audiology & Hearing Aid Clinic",
      "rating": 4.5,
      "address": "45 Park Avenue, Downtown",
      "query": "audiology clinic near me"
    },
    {
      "name": "Ear & Nose Lab",
      "subtitle": "ENT Diagnostics & Treatment",
      "rating": 4.7,
      "address": "88 Science Park, Innovation Hub",
      "query": "ENT specialist near me"
    },
    {
      "name": "ENT Specialist",
      "subtitle": "Advanced ENT Consultations",
      "rating": 4.6,
      "address": "102 Health Plaza, West Side",
      "query": "ENT specialist near me"
    },
  ];

  @override
  void initState() {
    super.initState();
    _getUserLocation();
  }

  Future<void> _getUserLocation() async {
    if (!mounted) return;
    setState(() {
      _isLoading = true;
    });

    try {
      final Position? position = await _locationService.getCurrentLocation();
      if (mounted) {
        setState(() {
          _currentPosition = position;
          _isLoading = false;
          if (position != null) {
            final String mapUrl = 'https://maps.google.com/maps?q=${position.latitude},${position.longitude}&z=14&output=embed';
            registerMapWeb(mapUrl);
            _mapRegistered = true;
          }
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
      debugPrint('Error getting location: $e');
    }
  }

  Future<void> _launchMapsSearch(String query) async {
    String urlString = 'https://www.google.com/maps/search/?api=1&query=${Uri.encodeComponent(query)}';
    
    if (_currentPosition != null) {
      urlString += '&center=${_currentPosition!.latitude},${_currentPosition!.longitude}';
    }

    final Uri url = Uri.parse(urlString);

    try {
      if (await canLaunchUrl(url)) {
        await launchUrl(url, mode: LaunchMode.externalApplication);
      } else {
        await launchUrl(url, mode: LaunchMode.platformDefault);
      }
    } catch (e) {
      debugPrint('Could not launch Maps URL: $e');
      try {
        await launchUrl(url, mode: LaunchMode.inAppWebView);
      } catch (innerError) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Could not open map: $innerError'),
              backgroundColor: AppColors.accent,
            ),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Nearby Doctors', style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: AppColors.textPrimary),
      ),
      body: Column(
        children: [
          // Embedded Map Area
          Container(
            height: 300,
            width: double.infinity,
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.05),
              border: Border(bottom: BorderSide(color: Colors.grey.shade200, width: 1)),
            ),
            child: _isLoading
                ? const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        CircularProgressIndicator(color: AppColors.primary),
                        SizedBox(height: 12),
                        Text(
                          'Locating user coordinates...',
                          style: TextStyle(color: AppColors.textSecondary, fontSize: 13, fontWeight: FontWeight.w500),
                        ),
                      ],
                    ),
                  )
                : _currentPosition != null
                    ? (kIsWeb && _mapRegistered
                        ? const HtmlElementView(viewType: 'map-iframe')
                        : _buildMobileMapPlaceholder())
                    : _buildFallbackView(),
          ),
          
          // Clinic Cards Area
          Expanded(
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: const BoxDecoration(
                color: AppColors.background,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Nearby Clinics',
                        style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                      ),
                      if (_currentPosition != null)
                        Text(
                          '${_currentPosition!.latitude.toStringAsFixed(3)}, ${_currentPosition!.longitude.toStringAsFixed(3)}',
                          style: TextStyle(color: AppColors.primary.withOpacity(0.8), fontSize: 12, fontWeight: FontWeight.bold),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Expanded(
                    child: ListView.builder(
                      itemCount: _clinics.length,
                      itemBuilder: (context, index) {
                        final clinic = _clinics[index];
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: CustomCard(
                            padding: const EdgeInsets.all(16),
                            onTap: () => _launchMapsSearch(clinic['query']),
                            child: Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: AppColors.primary.withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: const Icon(Icons.local_hospital, color: AppColors.primary),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        clinic['name'],
                                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: AppColors.textPrimary),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        clinic['subtitle'],
                                        style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
                                      ),
                                      const SizedBox(height: 4),
                                      Row(
                                        children: [
                                          const Icon(Icons.star, color: Colors.amber, size: 14),
                                          const SizedBox(width: 4),
                                          Text(
                                            clinic['rating'].toString(),
                                            style: const TextStyle(color: AppColors.textSecondary, fontSize: 11, fontWeight: FontWeight.bold),
                                          ),
                                          const SizedBox(width: 12),
                                          const Icon(Icons.location_on, color: AppColors.primary, size: 12),
                                          const SizedBox(width: 2),
                                          Expanded(
                                            child: Text(
                                              clinic['address'],
                                              overflow: TextOverflow.ellipsis,
                                              style: const TextStyle(color: AppColors.textSecondary, fontSize: 11),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                                const Icon(Icons.open_in_new, color: AppColors.primary, size: 18),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMobileMapPlaceholder() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.navigation_rounded, size: 48, color: AppColors.primary),
          const SizedBox(height: 12),
          const Text(
            'Interactive Map Loaded',
            style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.bold, fontSize: 15),
          ),
          const SizedBox(height: 4),
          Text(
            'Coordinates: ${_currentPosition!.latitude.toStringAsFixed(4)}, ${_currentPosition!.longitude.toStringAsFixed(4)}',
            style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget _buildFallbackView() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.location_off_rounded, size: 52, color: Colors.orangeAccent),
          const SizedBox(height: 12),
          const Text(
            'Location Access Required',
            style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.bold, fontSize: 15),
          ),
          const SizedBox(height: 6),
          const Text(
            'Location permission is required to show nearby clinics.',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
          ),
          const SizedBox(height: 12),
          ElevatedButton.icon(
            onPressed: _getUserLocation,
            icon: const Icon(Icons.my_location_rounded, size: 14),
            label: const Text('Allow Location & Retry', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              elevation: 0,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            ),
          ),
        ],
      ),
    );
  }
}
