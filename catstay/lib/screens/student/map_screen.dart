import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';

import '../../core/geo.dart';
import '../../core/theme.dart';
import '../../models.dart';
import '../../services/data_service.dart';
import 'explore_screen.dart';

/// Map centred on CatSU. Pin colours: red = full, gray = already viewed, green = not viewed.
/// Uses OpenStreetMap tiles (Google Maps tiles cannot legally be saved for offline use).
class MapScreen extends StatelessWidget {
  final AppUser? user;
  const MapScreen({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    final f = context.watch<ListingFilter>();
    return StreamBuilder<List<Listing>>(
      stream: DataService.approvedListings(),
      builder: (context, s) => StreamBuilder<Set<String>>(
        stream: DataService.viewedIds(user?.uid),
        builder: (context, v) {
          final viewed = v.data ?? <String>{};
          final list = (s.data ?? []).where(f.matches);
          return FlutterMap(
            options: const MapOptions(initialCenter: catsuLatLng, initialZoom: 14.5),
            children: [
              TileLayer(
                  urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  userAgentPackageName: 'com.catstay.app'),
              MarkerLayer(markers: [
                const Marker(
                    point: catsuLatLng,
                    width: 48,
                    height: 48,
                    child: Icon(Icons.school, color: AppColors.sunrise, size: 40)),
                for (final l in list)
                  Marker(
                    point: LatLng(l.lat, l.lng),
                    width: 44,
                    height: 44,
                    child: GestureDetector(
                      onTap: () => openListing(context, l, user),
                      child: Icon(Icons.location_on,
                          size: 44,
                          color: l.availableRooms == 0
                              ? AppColors.full
                              : viewed.contains(l.id)
                                  ? Colors.grey
                                  : AppColors.available),
                    ),
                  ),
              ]),
              const SimpleAttributionWidget(source: Text('© OpenStreetMap contributors')),
            ],
          );
        },
      ),
    );
  }
}
