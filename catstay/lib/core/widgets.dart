import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../models.dart';
import 'theme.dart';

/// Card with layered shadows. With [tilt] it gets a fixed (non-moving) 3D perspective.
class DepthCard extends StatelessWidget {
  final Widget child;
  final Color? color;
  final bool tilt;
  final VoidCallback? onTap;
  final EdgeInsets margin;
  const DepthCard(
      {super.key,
      required this.child,
      this.color,
      this.tilt = false,
      this.onTap,
      this.margin = EdgeInsets.zero});

  @override
  Widget build(BuildContext context) {
    final card = Container(
      margin: margin,
      decoration: BoxDecoration(
        color: color ?? Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: const [
          BoxShadow(color: Color(0x14000000), blurRadius: 4, offset: Offset(0, 2)),
          BoxShadow(color: Color(0x1F10302F), blurRadius: 26, offset: Offset(0, 16)),
        ],
      ),
      child: ClipRRect(borderRadius: BorderRadius.circular(24), child: child),
    );
    final tapped = onTap == null ? card : GestureDetector(onTap: onTap, child: card);
    if (!tilt) return tapped;
    return Transform(
      alignment: Alignment.center,
      transform: Matrix4.identity()
        ..setEntry(3, 2, 0.0012)
        ..rotateX(-0.045),
      child: tapped,
    );
  }
}

class NetImage extends StatelessWidget {
  final String? url;
  final BoxFit fit;
  const NetImage(this.url, {super.key, this.fit = BoxFit.cover});
  static const _bg = Color(0xFFD3E6E1);

  @override
  Widget build(BuildContext context) {
    if (url == null || url!.isEmpty) {
      return Container(
          color: _bg,
          child: const Center(
              child: Icon(Icons.home_work_outlined, size: 48, color: Color(0xFF6FA596))));
    }
    return CachedNetworkImage(
      imageUrl: url!,
      fit: fit,
      placeholder: (_, __) => Container(color: _bg),
      errorWidget: (_, __, ___) => Container(
          color: _bg, child: const Center(child: Icon(Icons.broken_image_outlined))),
    );
  }
}

/// Green "N rooms left" or red "Full" with an icon.
class AvailBadge extends StatelessWidget {
  final Listing l;
  const AvailBadge(this.l, {super.key});
  @override
  Widget build(BuildContext context) {
    final ok = l.availableRooms > 0;
    final c = ok ? AppColors.available : AppColors.full;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(color: c, borderRadius: BorderRadius.circular(20)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(ok ? Icons.check_circle : Icons.cancel, color: Colors.white, size: 16),
        const SizedBox(width: 5),
        Text(ok ? '${l.availableRooms} room${l.availableRooms == 1 ? '' : 's'} left' : 'Full',
            style: const TextStyle(
                color: Colors.white, fontWeight: FontWeight.w700, fontSize: 12)),
      ]),
    );
  }
}

Color statusColor(String s) => switch (s) {
      'confirmed' || 'approved' => AppColors.available,
      'declined' || 'hidden' => AppColors.full,
      'cancelled' => Colors.grey,
      _ => Colors.orange,
    };

class StatusChip extends StatelessWidget {
  final String status;
  const StatusChip(this.status, {super.key});
  @override
  Widget build(BuildContext context) {
    final c = statusColor(status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration:
          BoxDecoration(color: c.withAlpha(36), borderRadius: BorderRadius.circular(20)),
      child: Text(status[0].toUpperCase() + status.substring(1),
          style: TextStyle(color: c, fontWeight: FontWeight.w700, fontSize: 12)),
    );
  }
}

class LockedView extends StatelessWidget {
  final String message;
  final VoidCallback onLogin;
  const LockedView({super.key, required this.message, required this.onLogin});
  @override
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            const Icon(Icons.lock_outline, size: 56, color: AppColors.lagoon),
            const SizedBox(height: 12),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            FilledButton(onPressed: onLogin, child: const Text('Log in or sign up')),
          ]),
        ),
      );
}
