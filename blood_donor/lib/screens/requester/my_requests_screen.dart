import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../models/blood_request_model.dart';
import '../../models/donor_model.dart';
import '../../models/user_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/request_provider.dart';
import '../../services/firestore_service.dart';
import '../../utils/app_colors.dart';
import '../../widgets/loading_skeleton.dart';
import 'matched_donor_screen.dart';

class MyRequestsScreen extends StatefulWidget {
  const MyRequestsScreen({super.key});

  @override
  State<MyRequestsScreen> createState() => _MyRequestsScreenState();
}

class _MyRequestsScreenState extends State<MyRequestsScreen> {
  late final String uid;
  late final FirestoreService _service;
  final Set<String> _deletedIds = {};

  @override
  void initState() {
    super.initState();
    uid = context.read<AuthProvider>().currentUser?.uid ?? '';
    _service = FirestoreService();
  }

  Future<bool?> _showDeleteDialog(
      BuildContext context, BloodRequestModel req) {
    return showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20)),
        title: const Row(
          children: [
            Icon(Icons.delete_rounded, color: Colors.red),
            SizedBox(width: 8),
            Text('Delete Request',
                style: TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Are you sure you want to delete this request?'),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey.shade50,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      req.bloodTypeNeeded,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(req.location,
                            style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 13)),
                        Text(req.status,
                            style: TextStyle(
                                color: Colors.grey.shade500,
                                fontSize: 12)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('Cancel',
                style: TextStyle(color: Colors.grey.shade600)),
          ),
          ElevatedButton.icon(
            onPressed: () => Navigator.pop(context, true),
            icon: const Icon(Icons.delete_rounded,
                size: 16, color: Colors.white),
            label: const Text('Delete',
                style: TextStyle(color: Colors.white)),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red.shade600,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().userModel;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('My Requests',
            style: TextStyle(
                color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: AppColors.primary,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: CircleAvatar(
              radius: 18,
              backgroundColor: Colors.white.withOpacity(0.2),
              backgroundImage: user?.photoUrl != null
                  ? CachedNetworkImageProvider(user!.photoUrl!)
                  : null,
              child: user?.photoUrl == null
                  ? Text(
                      user?.name.isNotEmpty == true
                          ? user!.name[0].toUpperCase()
                          : '?',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    )
                  : null,
            ),
          ),
        ],
      ),
      body: uid.isEmpty
          ? const Center(child: Text('Not logged in'))
          : StreamBuilder<List<BloodRequestModel>>(
              stream: _service.getRequesterRequests(uid),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: 80,
                          height: 80,
                          decoration: BoxDecoration(
                            color: Colors.red.withOpacity(0.1),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.error_outline,
                              size: 40, color: Colors.red),
                        ),
                        const SizedBox(height: 16),
                        const Text('Something went wrong',
                            style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16)),
                        const SizedBox(height: 6),
                        Text('${snapshot.error}',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                                color: Colors.grey.shade500,
                                fontSize: 12)),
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

                final requests = (snapshot.data ?? [])
                    .where((r) => !_deletedIds.contains(r.requestId))
                    .toList();

                if (requests.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: 100,
                          height: 100,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                AppColors.primary.withOpacity(0.1),
                                AppColors.primary.withOpacity(0.05),
                              ],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.inbox_rounded,
                              size: 48, color: AppColors.primary),
                        ),
                        const SizedBox(height: 20),
                        const Text(
                          'No requests yet',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Your blood requests will appear here.\nTap + to create one.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                              color: Colors.grey.shade500,
                              fontSize: 13,
                              height: 1.5),
                        ),
                      ],
                    ),
                  );
                }

                return RefreshIndicator(
                  onRefresh: () async => setState(() {}),
                  color: AppColors.primary,
                  child: ListView.builder(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 100),
                    itemCount: requests.length,
                    itemBuilder: (context, i) {
                      final req = requests[i];
                      final canDelete = req.status == 'Pending' ||
                          req.status == 'Cancelled' ||
                          req.status == 'Fulfilled';

                      return Dismissible(
                        key: Key(req.requestId),
                        direction: canDelete
                            ? DismissDirection.endToStart
                            : DismissDirection.none,
                        confirmDismiss: (_) async {
                          HapticFeedback.mediumImpact();
                          return await _showDeleteDialog(context, req);
                        },
                        onDismissed: (_) async {
                          final requestProvider =
                              context.read<RequestProvider>();
                          final messenger = ScaffoldMessenger.of(context);
                          setState(() => _deletedIds.add(req.requestId));
                          final success = await requestProvider
                              .deleteRequest(req.requestId);
                          messenger.showSnackBar(
                            SnackBar(
                              content: Row(
                                children: [
                                  Icon(
                                    success
                                        ? Icons.delete_rounded
                                        : Icons.error_rounded,
                                    color: Colors.white,
                                    size: 18,
                                  ),
                                  const SizedBox(width: 8),
                                  Text(success
                                      ? 'Request deleted'
                                      : 'Delete failed!'),
                                ],
                              ),
                              backgroundColor: success
                                  ? Colors.red.shade700
                                  : Colors.orange,
                              behavior: SnackBarBehavior.floating,
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12)),
                            ),
                          );
                          if (!success) {
                            setState(
                                () => _deletedIds.remove(req.requestId));
                          }
                        },
                        background: Container(
                          margin: const EdgeInsets.only(bottom: 20),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                Colors.red.shade700,
                                Colors.red.shade500
                              ],
                            ),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          alignment: Alignment.centerRight,
                          padding: const EdgeInsets.only(right: 24),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.delete_rounded,
                                  color: Colors.white, size: 28),
                              const SizedBox(height: 4),
                              Text(
                                'Delete',
                                style: TextStyle(
                                  color: Colors.white.withOpacity(0.9),
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                        child: _RequestCard(
                          request: req,
                          service: _service,
                          requesterUser: user,
                          onViewDonor: req.status == 'Matched' &&
                                  req.matchedDonorId != null
                              ? () => Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => MatchedDonorScreen(
                                          donorId: req.matchedDonorId!),
                                    ),
                                  )
                              : null,
                          onFulfill: req.status == 'Matched'
                              ? () async {
                                  final requestProvider =
                                      context.read<RequestProvider>();
                                  final messenger =
                                      ScaffoldMessenger.of(context);
                                  final success = await requestProvider
                                      .fulfillRequest(req.requestId);
                                  if (success) {
                                    messenger.showSnackBar(
                                      SnackBar(
                                        content: const Row(
                                          children: [
                                            Icon(Icons.check_circle_rounded,
                                                color: Colors.white,
                                                size: 18),
                                            SizedBox(width: 8),
                                            Text('Marked as fulfilled!'),
                                          ],
                                        ),
                                        backgroundColor: AppColors.available,
                                        behavior: SnackBarBehavior.floating,
                                        shape: RoundedRectangleBorder(
                                            borderRadius:
                                                BorderRadius.circular(12)),
                                      ),
                                    );
                                  }
                                }
                              : null,
                          onCancel: req.status == 'Pending'
                              ? () async {
                                  final requestProvider =
                                      context.read<RequestProvider>();
                                  final messenger =
                                      ScaffoldMessenger.of(context);
                                  final success = await requestProvider
                                      .cancelRequest(req.requestId);
                                  if (success) {
                                    messenger.showSnackBar(
                                      SnackBar(
                                        content: const Text(
                                            'Request cancelled.'),
                                        behavior: SnackBarBehavior.floating,
                                        shape: RoundedRectangleBorder(
                                            borderRadius:
                                                BorderRadius.circular(12)),
                                      ),
                                    );
                                  }
                                }
                              : null,
                        ),
                      );
                    },
                  ),
                );
              },
            ),
    );
  }
}

// ── File-level helper ─────────────────────────────────────────────
void _showDonorSheet(BuildContext context, DonorModel donor) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 40,
            height: 4,
            margin: const EdgeInsets.only(bottom: 20),
            decoration: BoxDecoration(
              color: Colors.grey.shade300,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          CircleAvatar(
            radius: 50,
            backgroundColor: AppColors.primary.withOpacity(0.1),
            backgroundImage: donor.photoUrl != null
                ? CachedNetworkImageProvider(donor.photoUrl!)
                : null,
            child: donor.photoUrl == null
                ? Text(
                    donor.name.isNotEmpty
                        ? donor.name[0].toUpperCase()
                        : '?',
                    style: const TextStyle(
                      color: AppColors.primary,
                      fontSize: 36,
                      fontWeight: FontWeight.bold,
                    ),
                  )
                : null,
          ),
          const SizedBox(height: 14),
          Text(
            donor.name,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 14, vertical: 6),
                decoration: BoxDecoration(
                  gradient: AppColors.gradientPrimary,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.bloodtype_rounded,
                        color: Colors.white, size: 14),
                    const SizedBox(width: 4),
                    Text(
                      donor.bloodType,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.matched.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                      color: AppColors.matched.withOpacity(0.3)),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.handshake_rounded,
                        color: AppColors.matched, size: 13),
                    SizedBox(width: 4),
                    Text(
                      'Matched',
                      style: TextStyle(
                        color: AppColors.matched,
                        fontWeight: FontWeight.bold,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          const Divider(),
          const SizedBox(height: 12),
          _InfoTileSheet(
            icon: Icons.location_on_rounded,
            label: 'Location',
            value: donor.location,
            color: AppColors.matched,
          ),
          const SizedBox(height: 12),
          _InfoTileSheet(
            icon: Icons.phone_rounded,
            label: 'Contact Number',
            value: donor.contactNumber,
            color: AppColors.available,
          ),
          const SizedBox(height: 30),
        ],
      ),
    ),
  );
}

// ── Request Card ──────────────────────────────────────────────────
class _RequestCard extends StatefulWidget {
  final BloodRequestModel request;
  final FirestoreService service;
  final UserModel? requesterUser;
  final VoidCallback? onViewDonor;
  final VoidCallback? onFulfill;
  final VoidCallback? onCancel;

  const _RequestCard({
    required this.request,
    required this.service,
    this.requesterUser,
    this.onViewDonor,
    this.onFulfill,
    this.onCancel,
  });

  @override
  State<_RequestCard> createState() => _RequestCardState();
}

class _RequestCardState extends State<_RequestCard> {
  Future<DonorModel?>? _donorFuture;

  @override
  void initState() {
    super.initState();
    // ✅ Fetch donor if matchedDonorId exists (direct request or matched)
    if (widget.request.matchedDonorId != null) {
      _donorFuture =
          widget.service.getDonorById(widget.request.matchedDonorId!);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isUrgent = widget.request.urgencyLevel == 'Urgent';
    final statusColor = _statusColor(widget.request.status);
    final statusIcon = _statusIcon(widget.request.status);

    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: isUrgent
            ? Border.all(color: AppColors.urgent, width: 2)
            : Border.all(color: Colors.transparent),
        boxShadow: [
          BoxShadow(
            color: isUrgent
                ? AppColors.urgent.withOpacity(0.15)
                : Colors.black.withOpacity(0.06),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        children: [
          // ── Header ────────────────────────────────────────
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: statusColor.withOpacity(0.04),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(22),
                topRight: Radius.circular(22),
              ),
            ),
            child: Row(
              children: [
                // ✅ Show donor avatar if matchedDonorId exists
                // (direct request pending or matched)
                // else show requester avatar
                if (_donorFuture != null)
                  FutureBuilder<DonorModel?>(
                    future: _donorFuture,
                    builder: (context, snap) {
                      final donor = snap.data;
                      final isMatched =
                          widget.request.status == 'Matched';
                      return SizedBox(
                        width: 66,
                        height: 66,
                        child: Stack(
                          children: [
                            // Donor big avatar
                            CircleAvatar(
                              radius: 30,
                              backgroundColor: isMatched
                                  ? AppColors.matched.withOpacity(0.15)
                                  : AppColors.primary.withOpacity(0.1),
                              backgroundImage: donor?.photoUrl != null
                                  ? CachedNetworkImageProvider(
                                      donor!.photoUrl!)
                                  : null,
                              child: donor?.photoUrl == null
                                  ? Text(
                                      donor?.name.isNotEmpty == true
                                          ? donor!.name[0].toUpperCase()
                                          : '?',
                                      style: TextStyle(
                                        color: isMatched
                                            ? AppColors.matched
                                            : AppColors.primary,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 20,
                                      ),
                                    )
                                  : null,
                            ),
                            // Requester small overlay only when Matched
                            if (isMatched)
                              Positioned(
                                bottom: 0,
                                right: 0,
                                child: CircleAvatar(
                                  radius: 13,
                                  backgroundColor: Colors.white,
                                  child: CircleAvatar(
                                    radius: 11,
                                    backgroundColor: AppColors.primary
                                        .withOpacity(0.15),
                                    backgroundImage: widget.requesterUser
                                                ?.photoUrl !=
                                            null
                                        ? CachedNetworkImageProvider(
                                            widget.requesterUser!.photoUrl!)
                                        : null,
                                    child: widget.requesterUser?.photoUrl ==
                                            null
                                        ? Text(
                                            widget.requesterUser?.name
                                                        .isNotEmpty ==
                                                    true
                                                ? widget.requesterUser!
                                                    .name[0]
                                                    .toUpperCase()
                                                : '?',
                                            style: const TextStyle(
                                              color: AppColors.primary,
                                              fontWeight: FontWeight.bold,
                                              fontSize: 9,
                                            ),
                                          )
                                        : null,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      );
                    },
                  )
                else
                  // Requester avatar — general pending request
                  CircleAvatar(
                    radius: 30,
                    backgroundColor: AppColors.primary.withOpacity(0.1),
                    backgroundImage: widget.requesterUser?.photoUrl != null
                        ? CachedNetworkImageProvider(
                            widget.requesterUser!.photoUrl!)
                        : null,
                    child: widget.requesterUser?.photoUrl == null
                        ? Text(
                            widget.requesterUser?.name.isNotEmpty == true
                                ? widget.requesterUser!.name[0]
                                    .toUpperCase()
                                : '?',
                            style: const TextStyle(
                              color: AppColors.primary,
                              fontWeight: FontWeight.bold,
                              fontSize: 20,
                            ),
                          )
                        : null,
                  ),

                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: 6,
                        runSpacing: 4,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: statusColor.withOpacity(0.12),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(statusIcon,
                                    color: statusColor, size: 12),
                                const SizedBox(width: 4),
                                Text(
                                  widget.request.status.toUpperCase(),
                                  style: TextStyle(
                                    color: statusColor,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 10,
                                    letterSpacing: 0.5,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              gradient: AppColors.gradientPrimary,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.bloodtype_rounded,
                                    color: Colors.white, size: 10),
                                const SizedBox(width: 3),
                                Text(
                                  widget.request.bloodTypeNeeded,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 10,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (isUrgent)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: AppColors.urgent.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: const Text(
                                '🚨 URGENT',
                                style: TextStyle(
                                  color: AppColors.urgent,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 10,
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Icon(Icons.location_on_rounded,
                              size: 13, color: Colors.grey.shade400),
                          const SizedBox(width: 3),
                          Expanded(
                            child: Text(
                              widget.request.location,
                              style: const TextStyle(
                                fontSize: 13,
                                color: Colors.black87,
                                fontWeight: FontWeight.w600,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          Icon(Icons.access_time_rounded,
                              size: 12, color: Colors.grey.shade400),
                          const SizedBox(width: 3),
                          Text(
                            DateFormat('MMM dd, yyyy • hh:mm a')
                                .format(widget.request.createdAt),
                            style: TextStyle(
                                fontSize: 11,
                                color: Colors.grey.shade400),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // ── Matched donor banner ───────────────────────────
          if (widget.request.status == 'Matched' &&
              _donorFuture != null) ...[
            const SizedBox(height: 8),
            FutureBuilder<DonorModel?>(
              future: _donorFuture,
              builder: (context, snap) {
                if (snap.connectionState == ConnectionState.waiting) {
                  return Container(
                    margin: const EdgeInsets.fromLTRB(16, 0, 16, 0),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.matched.withOpacity(0.06),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                          color: AppColors.matched.withOpacity(0.2)),
                    ),
                    child: const Row(
                      children: [
                        CircleAvatar(
                          radius: 22,
                          backgroundColor: Colors.grey,
                          child: CircularProgressIndicator(
                              strokeWidth: 2, color: Colors.white),
                        ),
                        SizedBox(width: 12),
                        Text('Loading donor info...',
                            style: TextStyle(color: Colors.grey)),
                      ],
                    ),
                  );
                }

                final donor = snap.data;
                if (donor == null) return const SizedBox.shrink();

                return GestureDetector(
                  onTap: () => _showDonorSheet(context, donor),
                  child: Container(
                    margin: const EdgeInsets.fromLTRB(16, 0, 16, 0),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.matched.withOpacity(0.06),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                          color: AppColors.matched.withOpacity(0.25)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            CircleAvatar(
                              radius: 26,
                              backgroundColor:
                                  AppColors.matched.withOpacity(0.15),
                              backgroundImage: donor.photoUrl != null
                                  ? CachedNetworkImageProvider(
                                      donor.photoUrl!)
                                  : null,
                              child: donor.photoUrl == null
                                  ? Text(
                                      donor.name.isNotEmpty
                                          ? donor.name[0].toUpperCase()
                                          : '?',
                                      style: const TextStyle(
                                        color: AppColors.matched,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 18,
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
                                  const Text(
                                    'Matched Donor 🤝',
                                    style: TextStyle(
                                      color: AppColors.matched,
                                      fontSize: 10,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  Text(
                                    donor.name,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 15,
                                      color: Colors.black87,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 10, vertical: 5),
                                  decoration: BoxDecoration(
                                    gradient: AppColors.gradientPrimary,
                                    borderRadius:
                                        BorderRadius.circular(10),
                                  ),
                                  child: Text(
                                    donor.bloodType,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 13,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Tap for details',
                                  style: TextStyle(
                                      color: Colors.grey.shade400,
                                      fontSize: 9),
                                ),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        const Divider(height: 1),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            _DonorDetailChip(
                              icon: Icons.location_on_rounded,
                              value: donor.location,
                              color: AppColors.matched,
                            ),
                            const SizedBox(width: 16),
                            _DonorDetailChip(
                              icon: Icons.phone_rounded,
                              value: donor.contactNumber,
                              color: AppColors.available,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ],

          // ── Timeline ──────────────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: _Timeline(status: widget.request.status),
          ),

          if (widget.onViewDonor != null ||
              widget.onFulfill != null ||
              widget.onCancel != null)
            Divider(
                height: 1,
                color: Colors.grey.shade100,
                indent: 16,
                endIndent: 16),

          if (widget.onViewDonor != null ||
              widget.onFulfill != null ||
              widget.onCancel != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
              child: Column(
                children: [
                  if (widget.onViewDonor != null)
                    SizedBox(
                      width: double.infinity,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [
                              Color(0xFF1565C0),
                              Color(0xFF1976D2)
                            ],
                          ),
                          borderRadius: BorderRadius.circular(14),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.blue.withOpacity(0.3),
                              blurRadius: 8,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: ElevatedButton.icon(
                          onPressed: widget.onViewDonor,
                          icon: const Icon(Icons.person_pin_rounded,
                              size: 18, color: Colors.white),
                          label: const Text(
                            'View Matched Donor',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.transparent,
                            shadowColor: Colors.transparent,
                            shape: RoundedRectangleBorder(
                                borderRadius:
                                    BorderRadius.circular(14)),
                            padding: const EdgeInsets.symmetric(
                                vertical: 14),
                          ),
                        ),
                      ),
                    ),
                  if (widget.onFulfill != null) ...[
                    const SizedBox(height: 8),
                    SizedBox(
                      width: double.infinity,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [
                              Color(0xFF2E7D32),
                              Color(0xFF43A047)
                            ],
                          ),
                          borderRadius: BorderRadius.circular(14),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.green.withOpacity(0.3),
                              blurRadius: 8,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: ElevatedButton.icon(
                          onPressed: widget.onFulfill,
                          icon: const Icon(Icons.check_circle_rounded,
                              size: 16, color: Colors.white),
                          label: const Text('Mark as Fulfilled',
                              style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold)),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.transparent,
                            shadowColor: Colors.transparent,
                            shape: RoundedRectangleBorder(
                                borderRadius:
                                    BorderRadius.circular(14)),
                            padding: const EdgeInsets.symmetric(
                                vertical: 13),
                          ),
                        ),
                      ),
                    ),
                  ],
                  if (widget.onCancel != null) ...[
                    const SizedBox(height: 8),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: widget.onCancel,
                        icon: const Icon(Icons.cancel_outlined,
                            size: 16),
                        label: const Text('Cancel Request',
                            style: TextStyle(
                                fontWeight: FontWeight.bold)),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.urgent,
                          side: const BorderSide(
                              color: AppColors.urgent, width: 1.5),
                          shape: RoundedRectangleBorder(
                              borderRadius:
                                  BorderRadius.circular(14)),
                          padding: const EdgeInsets.symmetric(
                              vertical: 13),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
        ],
      ),
    );
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'Pending': return AppColors.pending;
      case 'Matched': return AppColors.matched;
      case 'Fulfilled': return AppColors.fulfilled;
      case 'Cancelled': return AppColors.cancelled;
      default: return Colors.grey;
    }
  }

  IconData _statusIcon(String status) {
    switch (status) {
      case 'Pending': return Icons.hourglass_empty_rounded;
      case 'Matched': return Icons.handshake_rounded;
      case 'Fulfilled': return Icons.check_circle_rounded;
      case 'Cancelled': return Icons.cancel_rounded;
      default: return Icons.circle;
    }
  }
}

class _InfoTileSheet extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const _InfoTileSheet({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: 0.15)),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 20,
            backgroundColor: color.withValues(alpha: 0.12),
            child: Icon(icon, color: color, size: 18),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    style: TextStyle(
                        fontSize: 11,
                        color: Colors.grey.shade600,
                        fontWeight: FontWeight.w500)),
                const SizedBox(height: 3),
                Text(value,
                    style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DonorDetailChip extends StatelessWidget {
  final IconData icon;
  final String value;
  final Color color;

  const _DonorDetailChip({
    required this.icon,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Icon(icon, color: color, size: 16),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                value,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                    fontSize: 12, fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Timeline extends StatelessWidget {
  final String status;
  const _Timeline({required this.status});

  @override
  Widget build(BuildContext context) {
    final steps = ['Pending', 'Matched', 'Fulfilled'];
    int currentIndex = steps.indexOf(status);
    if (status == 'Cancelled') currentIndex = -1;

    return Row(
      children: List.generate(steps.length, (index) {
        final active = index <= currentIndex;
        return Expanded(
          child: Row(
            children: [
              Expanded(
                child: Container(
                  height: 4,
                  decoration: BoxDecoration(
                    color: active
                        ? AppColors.primary
                        : Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
              if (index != steps.length - 1) const SizedBox(width: 6),
            ],
          ),
        );
      }),
    );
  }
}