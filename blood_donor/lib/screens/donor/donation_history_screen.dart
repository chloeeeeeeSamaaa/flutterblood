import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../models/blood_request_model.dart';
import '../../models/user_model.dart';
import '../../services/firestore_service.dart';
import '../../utils/app_colors.dart';
import '../../widgets/loading_skeleton.dart';

class DonationHistoryScreen extends StatelessWidget {
  final String donorId;

  const DonationHistoryScreen({super.key, required this.donorId});

  @override
  Widget build(BuildContext context) {
    final service = FirestoreService();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Donation History',
            style: TextStyle(
                color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: AppColors.primary,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      backgroundColor: AppColors.background,
      body: StreamBuilder<List<BloodRequestModel>>(
        stream: service.getDonationHistory(donorId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Padding(
              padding: EdgeInsets.all(20),
              child: LoadingSkeletonList(),
            );
          }

          final history = snapshot.data ?? [];

          if (history.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 90,
                    height: 90,
                    decoration: BoxDecoration(
                      color: AppColors.primary.withOpacity(0.08),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.volunteer_activism_rounded,
                        size: 44, color: AppColors.primary),
                  ),
                  const SizedBox(height: 16),
                  const Text('No donation history yet',
                      style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          color: Colors.black87)),
                  const SizedBox(height: 6),
                  Text('Your accepted donations will appear here',
                      style: TextStyle(
                          color: Colors.grey.shade500, fontSize: 13)),
                ],
              ),
            );
          }

          // Stats banner
          final fulfilled =
              history.where((h) => h.status == 'Fulfilled').length;
          final ongoing =
              history.where((h) => h.status == 'Matched').length;

          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 100),
            itemCount: history.length + 1, // +1 for stats banner
            itemBuilder: (context, i) {
              if (i == 0) {
                // Stats banner
                return Container(
                  margin: const EdgeInsets.only(bottom: 20),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    gradient: AppColors.gradientPrimary,
                    borderRadius: BorderRadius.circular(18),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primary.withOpacity(0.3),
                        blurRadius: 12,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      _StatItem(
                          label: 'Total',
                          value: '${history.length}',
                          icon: Icons.favorite_rounded),
                      _Divider(),
                      _StatItem(
                          label: 'Fulfilled',
                          value: '$fulfilled',
                          icon: Icons.check_circle_rounded),
                      _Divider(),
                      _StatItem(
                          label: 'Ongoing',
                          value: '$ongoing',
                          icon: Icons.handshake_rounded),
                    ],
                  ),
                );
              }

              final item = history[i - 1];
              return _HistoryCard(request: item, service: service);
            },
          );
        },
      ),
    );
  }
}

class _HistoryCard extends StatefulWidget {
  final BloodRequestModel request;
  final FirestoreService service;

  const _HistoryCard({required this.request, required this.service});

  @override
  State<_HistoryCard> createState() => _HistoryCardState();
}

class _HistoryCardState extends State<_HistoryCard> {
  Future<UserModel?>? _requesterFuture;

  @override
  void initState() {
    super.initState();
    _requesterFuture =
        widget.service.getUserById(widget.request.requesterId);
  }

  @override
  Widget build(BuildContext context) {
    final isFulfilled = widget.request.status == 'Fulfilled';

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            // ✅ Requester avatar
            FutureBuilder<UserModel?>(
              future: _requesterFuture,
              builder: (context, snap) {
                final u = snap.data;
                return Stack(
                  children: [
                    CircleAvatar(
                      radius: 28,
                      backgroundColor:
                          AppColors.primary.withOpacity(0.1),
                      backgroundImage: u?.photoUrl != null
                          ? CachedNetworkImageProvider(u!.photoUrl!)
                          : null,
                      child: u?.photoUrl == null
                          ? Text(
                              u?.name.isNotEmpty == true
                                  ? u!.name[0].toUpperCase()
                                  : '?',
                              style: const TextStyle(
                                color: AppColors.primary,
                                fontWeight: FontWeight.bold,
                                fontSize: 18,
                              ),
                            )
                          : null,
                    ),
                    // Blood type overlay
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 4, vertical: 2),
                        decoration: BoxDecoration(
                          gradient: AppColors.gradientPrimary,
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(
                              color: Colors.white, width: 1.5),
                        ),
                        child: Text(
                          widget.request.bloodTypeNeeded,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 8,
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
            const SizedBox(width: 14),
            Expanded(
              child: FutureBuilder<UserModel?>(
                future: _requesterFuture,
                builder: (context, snap) {
                  final u = snap.data;
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        u?.name ?? 'Loading...',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                          color: Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Row(
                        children: [
                          const Icon(Icons.location_on_rounded,
                              size: 12, color: Colors.grey),
                          const SizedBox(width: 3),
                          Expanded(
                            child: Text(
                              widget.request.location,
                              style: TextStyle(
                                  color: Colors.grey.shade500,
                                  fontSize: 12),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          const Icon(Icons.access_time_rounded,
                              size: 12, color: Colors.grey),
                          const SizedBox(width: 3),
                          Text(
                            DateFormat('MMM dd, yyyy')
                                .format(widget.request.createdAt),
                            style: TextStyle(
                                color: Colors.grey.shade400,
                                fontSize: 11),
                          ),
                        ],
                      ),
                    ],
                  );
                },
              ),
            ),
            // Status badge
            Container(
              padding: const EdgeInsets.symmetric(
                  horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: isFulfilled
                    ? AppColors.available.withOpacity(0.1)
                    : AppColors.matched.withOpacity(0.1),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                    color: isFulfilled
                        ? AppColors.available
                        : AppColors.matched),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    isFulfilled
                        ? Icons.check_circle_rounded
                        : Icons.handshake_rounded,
                    color: isFulfilled
                        ? AppColors.available
                        : AppColors.matched,
                    size: 12,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    isFulfilled ? 'Fulfilled' : 'Ongoing',
                    style: TextStyle(
                      color: isFulfilled
                          ? AppColors.available
                          : AppColors.matched,
                      fontWeight: FontWeight.bold,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;

  const _StatItem({
    required this.label,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Icon(icon, color: Colors.white.withOpacity(0.8), size: 20),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 20,
            ),
          ),
          Text(
            label,
            style: TextStyle(
              color: Colors.white.withOpacity(0.8),
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }
}

class _Divider extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      height: 40,
      width: 1,
      color: Colors.white.withOpacity(0.3),
    );
  }
}