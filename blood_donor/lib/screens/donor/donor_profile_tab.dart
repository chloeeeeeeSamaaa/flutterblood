import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'dart:io';
import '../../providers/auth_provider.dart';
import '../../providers/donor_provider.dart';
import '../../services/firestore_service.dart';
import '../../utils/app_colors.dart';
import '../../utils/blood_type_compatibility.dart';
import '../shared/blood_compatibility_screen.dart';
import 'donor_profile_screen.dart';
import 'donation_history_screen.dart';
import 'package:bloodlink/models/donor_model.dart';
class DonorProfileTab extends StatefulWidget {
  const DonorProfileTab({super.key});

  @override
  State<DonorProfileTab> createState() => _DonorProfileTabState();
}

class _DonorProfileTabState extends State<DonorProfileTab> {
  XFile? _pickedImage;
  bool _isUploading = false;

  Future<void> _pickAndUploadPhoto() async {
    final picker = ImagePicker();
    final file = await picker.pickImage(
        source: ImageSource.gallery, imageQuality: 80);
    if (file == null || !mounted) return;

    setState(() {
      _pickedImage = file;
      _isUploading = true;
    });

    try {
      final uid = context.read<AuthProvider>().currentUser?.uid;
      if (uid == null) return;

      final donorProv = context.read<DonorProvider>();
      final donor = donorProv.donor;
      if (donor == null) return;

      await donorProv.saveDonorProfile(
        userId: uid,
        name: donor.name,
        bloodType: donor.bloodType,
        location: donor.location,
        contactNumber: donor.contactNumber,
        imageFile: file,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Row(
              children: [
                Icon(Icons.check_circle_rounded,
                    color: Colors.white, size: 18),
                SizedBox(width: 8),
                Text('Profile photo updated!'),
              ],
            ),
            backgroundColor: AppColors.available,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12)),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed: $e'),
            backgroundColor: AppColors.urgent,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12)),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isUploading = false);
    }
  }

  Future<void> _editField({
    required BuildContext context,
    required String title,
    required String currentValue,
    required String hint,
    TextInputType? keyboardType,
    required Future<void> Function(String) onSave,
  }) async {
    final ctrl = TextEditingController(text: currentValue);
    final formKey = GlobalKey<FormState>();

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20)),
        title: Text('Edit $title',
            style: const TextStyle(fontWeight: FontWeight.bold)),
        content: Form(
          key: formKey,
          child: TextFormField(
            controller: ctrl,
            keyboardType: keyboardType,
            autofocus: true,
            decoration: InputDecoration(
              hintText: hint,
              prefixIcon: const Icon(Icons.edit_rounded,
                  color: AppColors.primary, size: 18),
              filled: true,
              fillColor: Colors.grey.shade50,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: Colors.grey.shade200),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(
                    color: AppColors.primary, width: 1.5),
              ),
            ),
            validator: (v) =>
                v == null || v.trim().isEmpty ? 'Required' : null,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('Cancel',
                style: TextStyle(color: Colors.grey.shade600)),
          ),
          ElevatedButton(
            onPressed: () {
              if (formKey.currentState!.validate()) {
                Navigator.pop(context, true);
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
            ),
            child: const Text('Save',
                style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      await onSave(ctrl.text.trim());
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final donorProv = context.watch<DonorProvider>();
    final uid = auth.currentUser?.uid;
    final user = auth.userModel;
    final service = FirestoreService();

    // ✅ Guard: no user logged in
    if (uid == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    // ✅ KEY FIX: Wrap everything in StreamBuilder so the UI rebuilds
    // the instant Firestore pushes any change to this donor document.
    return StreamBuilder<DonorModel?>(
      stream: donorProv.watchDonor(uid),
      builder: (context, snapshot) {
        // Use stream data first; fall back to provider cache during first load
        final donor = snapshot.data ?? donorProv.donor;

        return Scaffold(
          backgroundColor: AppColors.background,
          body: CustomScrollView(
            slivers: [
              SliverAppBar(
                expandedHeight: 220,
                pinned: true,
                backgroundColor: AppColors.primary,
                elevation: 0,
                automaticallyImplyLeading: false,
                flexibleSpace: FlexibleSpaceBar(
                  background: Container(
                    decoration: const BoxDecoration(
                        gradient: AppColors.gradientPrimary),
                    child: SafeArea(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const SizedBox(height: 20),
                          GestureDetector(
                            onTap: _isUploading
                                ? null
                                : _pickAndUploadPhoto,
                            child: Stack(
                              alignment: Alignment.bottomRight,
                              children: [
                                Container(
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                        color: Colors.white, width: 2.5),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black
                                            .withOpacity(0.2),
                                        blurRadius: 12,
                                      ),
                                    ],
                                  ),
                                  child: CircleAvatar(
                                    radius: 40,
                                    backgroundColor:
                                        Colors.white.withOpacity(0.2),
                                    // ✅ Show local preview while uploading,
                                    //    else show fresh Firestore photoUrl
                                    backgroundImage: _pickedImage != null
                                        ? FileImage(
                                                File(_pickedImage!.path))
                                            as ImageProvider
                                        : donor?.photoUrl != null
                                            ? CachedNetworkImageProvider(
                                                donor!.photoUrl!)
                                            : null,
                                    child: _pickedImage == null &&
                                            donor?.photoUrl == null
                                        ? const Icon(Icons.person_rounded,
                                            color: Colors.white, size: 44)
                                        : null,
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.all(6),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    shape: BoxShape.circle,
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black
                                            .withOpacity(0.15),
                                        blurRadius: 6,
                                      ),
                                    ],
                                  ),
                                  child: _isUploading
                                      ? const SizedBox(
                                          width: 14,
                                          height: 14,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                            color: AppColors.primary,
                                          ),
                                        )
                                      : const Icon(
                                          Icons.camera_alt_rounded,
                                          color: AppColors.primary,
                                          size: 14,
                                        ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            // ✅ Prefer donor.name (real-time) over userModel.name
                            donor?.name ?? user?.name ?? 'Donor',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          if (donor != null)
                            Container(
                              margin: const EdgeInsets.only(top: 6),
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 14, vertical: 4),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                '${donor.bloodType} • ${donor.isAvailable ? "Available" : "Not Available"}',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),

              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 100),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Your Info',
                        style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                            color: Colors.black87),
                      ),
                      const SizedBox(height: 12),

                      Row(
                        children: [
                          Expanded(
                            child: _StatCard(
                              icon: Icons.bloodtype_rounded,
                              label: 'Blood Type',
                              value: donor?.bloodType ?? '—',
                              color: AppColors.primary,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: donor == null
                                ? const _StatCard(
                                    icon: Icons.favorite_rounded,
                                    label: 'Donations',
                                    value: '0',
                                    color: AppColors.available,
                                  )
                                : StreamBuilder<int>(
                                    stream: service
                                        .getDonationCount(donor.donorId),
                                    builder: (context, snapshot) {
                                      return _StatCard(
                                        icon: Icons.favorite_rounded,
                                        label: 'Donations',
                                        value: '${snapshot.data ?? 0}',
                                        color: AppColors.available,
                                      );
                                    },
                                  ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _StatCard(
                              icon: Icons.location_on_rounded,
                              label: 'Location',
                              value: donor?.location ?? '—',
                              color: AppColors.matched,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 24),

                      const Text(
                        'Features',
                        style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                            color: Colors.black87),
                      ),
                      const SizedBox(height: 12),

                      _MenuCard(
                        icon: Icons.person_rounded,
                        label: 'Edit Profile',
                        subtitle: 'Update your donor information',
                        color: AppColors.primary,
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => const DonorProfileScreen()),
                        ),
                      ),
                      if (donor != null)
                        _MenuCard(
                          icon: Icons.history_rounded,
                          label: 'Donation History',
                          subtitle: 'View your past donations',
                          color: AppColors.available,
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => DonationHistoryScreen(
                                  donorId: donor.donorId),
                            ),
                          ),
                        ),
                      _MenuCard(
                        icon: Icons.bloodtype_rounded,
                        label: 'Blood Compatibility Chart',
                        subtitle: 'See who you can donate to',
                        color: AppColors.secondary,
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) =>
                                  const BloodCompatibilityScreen()),
                        ),
                      ),

                      const SizedBox(height: 24),

                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Account',
                            style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                                color: Colors.black87),
                          ),
                          TextButton.icon(
                            onPressed: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (_) =>
                                      const DonorProfileScreen()),
                            ),
                            icon: const Icon(Icons.edit_rounded,
                                size: 14, color: AppColors.primary),
                            label: const Text('Edit',
                                style: TextStyle(
                                    color: AppColors.primary,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600)),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),

                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.04),
                              blurRadius: 8,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: Column(
                          children: [
                            _EditableInfoRow(
                              icon: Icons.person_outline_rounded,
                              label: 'Name',
                              // ✅ Use donor.name (real-time) as source of truth
                              value: donor?.name ?? user?.name ?? '—',
                              onTap: () => _editField(
                                context: context,
                                title: 'Name',
                                currentValue: donor?.name ?? user?.name ?? '',
                                hint: 'Enter your name',
                                onSave: (val) async {
                                  if (uid == null || donor == null) return;
                                  await donorProv.saveDonorProfile(
                                    userId: uid,
                                    name: val,
                                    bloodType: donor.bloodType,
                                    location: donor.location,
                                    contactNumber: donor.contactNumber,
                                  );
                                  await auth.refreshUserModel();
                                },
                              ),
                            ),
                            const Divider(height: 1, indent: 16, endIndent: 16),
                            _EditableInfoRow(
                              icon: Icons.email_outlined,
                              label: 'Email',
                              value: user?.email ?? '—',
                              editable: false,
                            ),
                            const Divider(height: 1, indent: 16, endIndent: 16),
                            _EditableInfoRow(
                              icon: Icons.phone_outlined,
                              label: 'Contact',
                              value: donor?.contactNumber ?? '—',
                              onTap: () => _editField(
                                context: context,
                                title: 'Contact Number',
                                currentValue: donor?.contactNumber ?? '',
                                hint: 'Enter contact number',
                                keyboardType: TextInputType.phone,
                                onSave: (val) async {
                                  if (uid == null || donor == null) return;
                                  await donorProv.saveDonorProfile(
                                    userId: uid,
                                    name: donor.name,
                                    bloodType: donor.bloodType,
                                    location: donor.location,
                                    contactNumber: val,
                                  );
                                },
                              ),
                            ),
                            const Divider(height: 1, indent: 16, endIndent: 16),
                            _EditableInfoRow(
                              icon: Icons.location_on_outlined,
                              label: 'Location',
                              value: donor?.location ?? '—',
                              onTap: () => _editField(
                                context: context,
                                title: 'Location',
                                currentValue: donor?.location ?? '',
                                hint: 'City / Barangay',
                                onSave: (val) async {
                                  if (uid == null || donor == null) return;
                                  await donorProv.saveDonorProfile(
                                    userId: uid,
                                    name: donor.name,
                                    bloodType: donor.bloodType,
                                    location: val,
                                    contactNumber: donor.contactNumber,
                                  );
                                },
                              ),
                            ),
                            const Divider(height: 1, indent: 16, endIndent: 16),
                            _EditableInfoRow(
                              icon: Icons.bloodtype_outlined,
                              label: 'Blood Type',
                              value: donor?.bloodType ?? '—',
                              onTap: () => _showBloodTypeDialog(
                                  context, auth, donorProv, donor),
                            ),
                            const Divider(height: 1, indent: 16, endIndent: 16),
                            _EditableInfoRow(
                              icon: Icons.badge_outlined,
                              label: 'Role',
                              value: 'Blood Donor',
                              editable: false,
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 24),

                      SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: OutlinedButton.icon(
                          onPressed: () => _showLogoutDialog(context),
                          icon: const Icon(Icons.logout_rounded,
                              color: AppColors.urgent),
                          label: const Text('Sign Out',
                              style: TextStyle(
                                  color: AppColors.urgent,
                                  fontWeight: FontWeight.bold)),
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(color: AppColors.urgent),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14)),
                          ),
                        ),
                      ),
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

  Future<void> _showBloodTypeDialog(
    BuildContext context,
    AuthProvider auth,
    DonorProvider donorProv,
    donor,
  ) async {
    if (donor == null) return;
    String selected = donor.bloodType;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (context, setInnerState) => AlertDialog(
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20)),
          title: const Text('Select Blood Type',
              style: TextStyle(fontWeight: FontWeight.bold)),
          content: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: BloodTypeCompatibility.allBloodTypes.map((type) {
              final isSelected = selected == type;
              return GestureDetector(
                onTap: () => setInnerState(() => selected = type),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  width: 62,
                  height: 40,
                  decoration: BoxDecoration(
                    color: isSelected
                        ? AppColors.primary
                        : Colors.grey.shade50,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: isSelected
                          ? AppColors.primary
                          : Colors.grey.shade200,
                    ),
                  ),
                  child: Center(
                    child: Text(
                      type,
                      style: TextStyle(
                        color: isSelected ? Colors.white : Colors.black87,
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text('Cancel',
                  style: TextStyle(color: Colors.grey.shade600)),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(context, true),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10)),
              ),
              child: const Text('Save',
                  style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );

    if (confirmed == true && mounted) {
      final uid = auth.currentUser?.uid;
      if (uid == null) return;
      await donorProv.saveDonorProfile(
        userId: uid,
        name: donor.name,
        bloodType: selected,
        location: donor.location,
        contactNumber: donor.contactNumber,
      );
    }
  }

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20)),
        title: const Text('Sign Out',
            style: TextStyle(fontWeight: FontWeight.bold)),
        content: const Text('Are you sure you want to sign out?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel',
                style: TextStyle(color: Colors.grey.shade600)),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              context.read<AuthProvider>().signOut();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
            ),
            child: const Text('Sign Out',
                style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}

// ─── Reusable widgets (unchanged) ────────────────────────────────────────────

class _EditableInfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final VoidCallback? onTap;
  final bool editable;

  const _EditableInfoRow({
    required this.icon,
    required this.label,
    required this.value,
    this.onTap,
    this.editable = true,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: editable ? onTap : null,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Icon(icon, color: AppColors.primary, size: 18),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label,
                      style: TextStyle(
                          color: Colors.grey.shade500, fontSize: 11)),
                  Text(value,
                      style: const TextStyle(
                          fontWeight: FontWeight.w600, fontSize: 14),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis),
                ],
              ),
            ),
            if (editable)
              Icon(Icons.edit_rounded,
                  size: 15, color: Colors.grey.shade400),
          ],
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const _StatCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 18),
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
          ),
          Text(
            label,
            style: TextStyle(color: Colors.grey.shade500, fontSize: 10),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class _MenuCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;

  const _MenuCard({
    required this.icon,
    required this.label,
    required this.subtitle,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 22),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label,
                      style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                          color: Colors.black87)),
                  Text(subtitle,
                      style: TextStyle(
                          color: Colors.grey.shade500, fontSize: 12)),
                ],
              ),
            ),
            Icon(Icons.arrow_forward_ios_rounded,
                size: 14, color: Colors.grey.shade400),
          ],
        ),
      ),
    );
  }
}