import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/geo.dart';
import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../../models.dart';
import '../../services/auth_service.dart';
import '../../services/data_service.dart';
import '../auth/login_screen.dart';
import 'listing_detail_screen.dart';

/// Search + filter state shared by the Explore and Map tabs.
class ListingFilter extends ChangeNotifier {
  String query = '';
  String? roomType, gender;
  double maxRent = 10000;

  void update(void Function() fn) {
    fn();
    notifyListeners();
  }

  bool matches(Listing l) {
    if (query.isNotEmpty &&
        !('${l.name} ${l.address}').toLowerCase().contains(query.toLowerCase())) {
      return false;
    }
    if (roomType != null && !l.roomTypes.contains(roomType)) return false;
    if (gender != null && l.gender != gender && l.gender != 'both') return false;
    if (l.monthlyRent > maxRent) return false;
    return true;
  }
}

void openListing(BuildContext context, Listing l, AppUser? user) => Navigator.push(
    context, MaterialPageRoute(builder: (_) => ListingDetailScreen(listing: l, user: user)));

class ExploreScreen extends StatelessWidget {
  final AppUser? user;
  const ExploreScreen({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    final f = context.watch<ListingFilter>();
    return StreamBuilder<List<Listing>>(
      stream: DataService.approvedListings(),
      builder: (context, s) {
        final all = s.data ?? [];
        final list = all.where(f.matches).toList();
        return StreamBuilder<Set<String>>(
          stream: DataService.viewedIds(user?.uid),
          builder: (context, v) {
            final viewed = v.data ?? <String>{};
            return CustomScrollView(slivers: [
              SliverToBoxAdapter(
                  child: _Hero(user: user, cover: all.isEmpty ? null : all.first.cover)),
              const SliverToBoxAdapter(child: _FilterBar()),
              if (s.connectionState == ConnectionState.waiting && all.isEmpty)
                const SliverFillRemaining(
                    hasScrollBody: false,
                    child: Center(child: CircularProgressIndicator()))
              else if (list.isEmpty)
                const SliverFillRemaining(
                    hasScrollBody: false,
                    child: Center(
                        child: Padding(
                            padding: EdgeInsets.all(32),
                            child: Text('No boarding houses match your filters yet.'))))
              else
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
                  sliver: SliverGrid.builder(
                    gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                        maxCrossAxisExtent: 420,
                        mainAxisExtent: 350,
                        crossAxisSpacing: 18,
                        mainAxisSpacing: 22),
                    itemCount: list.length,
                    itemBuilder: (_, i) => ListingCard(
                        l: list[i],
                        viewed: viewed.contains(list[i].id),
                        onTap: () => openListing(context, list[i], user)),
                  ),
                ),
            ]);
          },
        );
      },
    );
  }
}

class _Hero extends StatelessWidget {
  final AppUser? user;
  final String? cover;
  const _Hero({required this.user, this.cover});

  @override
  Widget build(BuildContext context) {
    final f = context.read<ListingFilter>();
    return SizedBox(
      height: 270,
      child: ClipRRect(
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(36)),
        child: Stack(fit: StackFit.expand, children: [
          NetImage(cover),
          const DecoratedBox(
              decoration: BoxDecoration(
                  gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Color(0x66000000), Color(0xCC0A3B3B)]))),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  const Icon(Icons.home_rounded, color: Colors.white),
                  const SizedBox(width: 6),
                  const Text('CatStay',
                      style: TextStyle(
                          color: Colors.white, fontWeight: FontWeight.w800, fontSize: 18)),
                  const Spacer(),
                  if (user == null)
                    FilledButton.tonal(
                        onPressed: () => Navigator.push(context,
                            MaterialPageRoute(builder: (_) => const LoginScreen())),
                        child: const Text('Log in'))
                  else
                    IconButton(
                        tooltip: 'Sign out',
                        color: Colors.white,
                        onPressed: AuthService.signOut,
                        icon: const Icon(Icons.logout)),
                ]),
                const Spacer(),
                Text(
                    user == null
                        ? 'Find your home near CatSU'
                        : 'Hi ${user!.name.split(' ').first}, find your home near CatSU',
                    style: Theme.of(context)
                        .textTheme
                        .headlineMedium
                        ?.copyWith(color: Colors.white)),
                const SizedBox(height: 12),
                TextField(
                  onChanged: (v) => f.update(() => f.query = v),
                  decoration: const InputDecoration(
                      hintText: 'Search by name or place',
                      prefixIcon: Icon(Icons.search),
                      contentPadding: EdgeInsets.symmetric(vertical: 14)),
                ),
              ]),
            ),
          ),
        ]),
      ),
    );
  }
}

class _FilterBar extends StatelessWidget {
  const _FilterBar();
  @override
  Widget build(BuildContext context) {
    final f = context.watch<ListingFilter>();
    return SizedBox(
      height: 64,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        children: [
          ActionChip(
            avatar: const Icon(Icons.tune, size: 18),
            label: const Text('Price & gender'),
            onPressed: () => showModalBottomSheet(
                context: context,
                showDragHandle: true,
                builder: (_) =>
                    ChangeNotifierProvider.value(value: f, child: const _FilterSheet())),
          ),
          const SizedBox(width: 8),
          for (final t in [null, ...roomTypeOptions])
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ChoiceChip(
                label: Text(t ?? 'All rooms'),
                selected: f.roomType == t,
                onSelected: (_) => f.update(() => f.roomType = t),
              ),
            ),
        ],
      ),
    );
  }
}

class _FilterSheet extends StatelessWidget {
  const _FilterSheet();
  @override
  Widget build(BuildContext context) {
    final f = context.watch<ListingFilter>();
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Max monthly rent: ₱${f.maxRent.round()}',
            style: Theme.of(context).textTheme.titleMedium),
        Slider(
            value: f.maxRent,
            min: 500,
            max: 10000,
            divisions: 19,
            onChanged: (v) => f.update(() => f.maxRent = v)),
        const SizedBox(height: 8),
        Text('Who can stay', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 8),
        Wrap(spacing: 8, children: [
          ChoiceChip(
              label: const Text('Any'),
              selected: f.gender == null,
              onSelected: (_) => f.update(() => f.gender = null)),
          ChoiceChip(
              label: const Text('Female'),
              selected: f.gender == 'female',
              onSelected: (_) => f.update(() => f.gender = 'female')),
          ChoiceChip(
              label: const Text('Male'),
              selected: f.gender == 'male',
              onSelected: (_) => f.update(() => f.gender = 'male')),
        ]),
      ]),
    );
  }
}

class ListingCard extends StatelessWidget {
  final Listing l;
  final bool viewed;
  final VoidCallback onTap;
  const ListingCard({super.key, required this.l, required this.viewed, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final t = travelFor(l.lat, l.lng);
    return DepthCard(
      onTap: onTap,
      color: viewed ? AppColors.viewedTint : AppColors.unviewedTint,
      child: Column(children: [
        Expanded(
          child: Stack(fit: StackFit.expand, children: [
            NetImage(l.cover),
            Positioned(top: 12, left: 12, child: AvailBadge(l)),
            if (viewed)
              const Positioned(
                  top: 12,
                  right: 12,
                  child: CircleAvatar(
                      radius: 14,
                      backgroundColor: Colors.white,
                      child: Icon(Icons.visibility, size: 16, color: Colors.grey))),
          ]),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(l.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 4),
            Row(children: [
              Text('₱${l.monthlyRent.toStringAsFixed(0)}/mo',
                  style: const TextStyle(
                      fontWeight: FontWeight.w800, color: AppColors.lagoon)),
              const Spacer(),
              const Icon(Icons.directions_walk, size: 16),
              Text(' ${t.minutes['walk']} min · ${t.straightKm.toStringAsFixed(1)} km'),
            ]),
            const SizedBox(height: 4),
            Text(
                '${l.roomTypes.join(', ')}  •  ${genderLabels[l.gender]}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 12)),
          ]),
        ),
      ]),
    );
  }
}
