import 'package:flutter/material.dart';
import '../../models/donor_model.dart';
import '../../models/blood_request_model.dart';
import '../../models/notification_model.dart';
import '../../models/user_model.dart';
import '../../services/firestore_service.dart';
import '../../utils/app_colors.dart';
import '../../widgets/loading_skeleton.dart';
import 'package:intl/intl.dart';
import 'package:cached_network_image/cached_network_image.dart';

class IncomingRequestsScreen extends StatefulWidget {
  final DonorModel donor;

  const IncomingRequestsScreen({super.key, required this.donor});

  @override
  State<IncomingRequestsScreen> createState() =>
      _IncomingRequestsScreenState();
}

class _IncomingRequestsScreenState
    extends State<IncomingRequestsScreen> {
  late final FirestoreService _service;

  @override
  void initState() {
    super.initState();
    _service = FirestoreService();
  }

  Future<void> _acceptRequest(BloodRequestModel request) async {
    await _service.updateRequestStatus(
      request.requestId,
      'Matched',
      matchedDonorId: widget.donor.donorId,
    );

    await _service.createNotification(NotificationModel(
      notificationId: '',
      userId: request.requesterId,
      title: 'Donor Found! 🎉',
      message:
          '${widget.donor.name} (${widget.donor.bloodType}) accepted your blood request.',
      isRead: false,
      createdAt: DateTime.now(),
    ));

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Row(
            children: [
              Icon(Icons.check_circle, color: Colors.white, size: 18),
              SizedBox(width: 8),
              Text('Request accepted! Requester notified.'),
            ],
          ),
          backgroundColor: AppColors.available,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12)),
        ),
      );
    }
  }

  Future<void> _declineRequest(BloodRequestModel request) async {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Request declined.'),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12)),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: StreamBuilder<List<BloodRequestModel>>(
        stream: _service.getIncomingRequestsForDonor(
  widget.donor.bloodType,
  donorId: widget.donor.donorId, // ✅ pass donor ID
),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline,
                      size: 48, color: Colors.red),
                  const SizedBox(height: 12),
                  Text('${snapshot.error}',
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.red)),
                ],
              ),
            );
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Padding(
              padding: EdgeInsets.all(20),
              child: LoadingSkeletonList(),
            );
          }

          final requests = snapshot.data ?? [];

          if (requests.isEmpty) {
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
                    child: const Icon(Icons.inbox_rounded,
                        size: 44, color: AppColors.primary),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'No incoming requests',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Compatible requests for ${widget.donor.bloodType} will appear here',
                    style: TextStyle(
                        color: Colors.grey.shade500, fontSize: 13),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: () async => setState(() {}),
            color: AppColors.primary,
           child: ListView.builder(
  padding: const EdgeInsets.fromLTRB(20, 40, 20, 20), // ✅ more top space
              itemCount: requests.length,
              itemBuilder: (context, i) => _RequestCard(
                request: requests[i],
                service: _service,
                onAccept: () => _acceptRequest(requests[i]),
                onDecline: () => _declineRequest(requests[i]),
              ),
            ),
          );
        },
      ),
    );
  }
}

// ✅ StatefulWidget to cache requester future
class _RequestCard extends StatefulWidget {
  final BloodRequestModel request;
  final FirestoreService service;
  final VoidCallback onAccept;
  final VoidCallback onDecline;

  const _RequestCard({
    required this.request,
    required this.service,
    required this.onAccept,
    required this.onDecline,
  });

  @override
  State<_RequestCard> createState() => _RequestCardState();
}

class _RequestCardState extends State<_RequestCard> {
  Future<UserModel?>? _requesterFuture;

  @override
  void initState() {
    super.initState();
    _requesterFuture =
        widget.service.getUserById(widget.request.requesterId);
  }

  @override
  Widget build(BuildContext context) {
    final isUrgent = widget.request.urgencyLevel == 'Urgent';

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: isUrgent
            ? Border.all(color: AppColors.urgent, width: 2)
            : Border.all(color: Colors.grey.shade100),
        boxShadow: [
          BoxShadow(
            color: isUrgent
                ? AppColors.urgent.withOpacity(0.1)
                : Colors.black.withOpacity(0.05),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          // ── Header ──────────────────────────────────────
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
            // Replace the FutureBuilder avatar Stack with this:
FutureBuilder<UserModel?>(
  future: _requesterFuture,
  builder: (context, snap) {
    final u = snap.data;
    return SizedBox(
      width: 64,
      height: 64,
      child: Stack(
        clipBehavior: Clip.none,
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
          // ✅ Blood type badge — bottom right, properly anchored
          Positioned(
            bottom: 2,
            right: 2,
            child: Container(
              padding: const EdgeInsets.symmetric(
                  horizontal: 5, vertical: 2),
              decoration: BoxDecoration(
                gradient: AppColors.gradientPrimary,
                borderRadius: BorderRadius.circular(6),
                border:
                    Border.all(color: Colors.white, width: 1.5),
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
      ),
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
                          // Name + urgency
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  u?.name ?? 'Loading...',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
                                    color: Colors.black87,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              if (isUrgent)
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 7, vertical: 3),
                                  decoration: BoxDecoration(
                                    color:
                                        AppColors.urgent.withOpacity(0.1),
                                    borderRadius:
                                        BorderRadius.circular(6),
                                  ),
                                  child: const Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(Icons.priority_high_rounded,
                                          color: AppColors.urgent,
                                          size: 11),
                                      SizedBox(width: 2),
                                      Text(
                                        'URGENT',
                                        style: TextStyle(
                                          color: AppColors.urgent,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 9,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              const Icon(Icons.local_hospital_rounded,
                                  size: 12,
                                  color: AppColors.primary),
                              const SizedBox(width: 3),
                              Text(
                                'Needs ${widget.request.bloodTypeNeeded} blood',
                                style: const TextStyle(
                                  color: AppColors.primary,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 2),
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
                                DateFormat('MMM dd, yyyy • hh:mm a')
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
              ],
            ),
          ),

          // Notes
          if (widget.request.additionalNotes.isNotEmpty)
            Container(
              margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey.shade50,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.grey.shade100),
              ),
              child: Row(
                children: [
                  const Icon(Icons.notes_rounded,
                      size: 14, color: Colors.grey),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      widget.request.additionalNotes,
                      style: TextStyle(
                          color: Colors.grey.shade600, fontSize: 12),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),

          // Action buttons
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: widget.onDecline,
                    icon: const Icon(Icons.close_rounded, size: 16),
                    label: const Text('Decline'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.grey,
                      side: BorderSide(color: Colors.grey.shade300),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                      padding:
                          const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: AppColors.gradientPrimary,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primary.withOpacity(0.3),
                          blurRadius: 8,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: ElevatedButton.icon(
                      onPressed: widget.onAccept,
                      icon: const Icon(Icons.check_rounded,
                          size: 16, color: Colors.white),
                      label: const Text('Accept',
                          style: TextStyle(color: Colors.white)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        shadowColor: Colors.transparent,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                        padding:
                            const EdgeInsets.symmetric(vertical: 12),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}