import 'package:flutter/material.dart';
import '../../utils/app_colors.dart';
import '../../utils/blood_type_compatibility.dart';

class BloodCompatibilityScreen extends StatefulWidget {
  const BloodCompatibilityScreen({super.key});

  @override
  State<BloodCompatibilityScreen> createState() =>
      _BloodCompatibilityScreenState();
}

class _BloodCompatibilityScreenState
    extends State<BloodCompatibilityScreen> {
  String? _selectedType;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Blood Compatibility',
            style: TextStyle(
                color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: AppColors.primary,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(18),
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
              child: const Column(
                children: [
                  Icon(Icons.bloodtype_rounded,
                      color: Colors.white, size: 40),
                  SizedBox(height: 8),
                  Text(
                    'Select your blood type\nto see compatibility',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Blood type selector
            const Text(
              'Select Blood Type',
              style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                  color: Colors.black87),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children:
                  BloodTypeCompatibility.allBloodTypes.map((type) {
                final isSelected = _selectedType == type;
                return GestureDetector(
                  onTap: () => setState(() {
  _selectedType = _selectedType == type ? null : type;
}),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: 72,
                    height: 48,
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppColors.primary
                          : Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: isSelected
                            ? AppColors.primary
                            : Colors.grey.shade200,
                        width: isSelected ? 2 : 1,
                      ),
                      boxShadow: isSelected
                          ? [
                              BoxShadow(
                                color: AppColors.primary
                                    .withOpacity(0.3),
                                blurRadius: 8,
                                offset: const Offset(0, 4),
                              )
                            ]
                          : [],
                    ),
                    child: Center(
                      child: Text(
                        type,
                        style: TextStyle(
                          color: isSelected
                              ? Colors.white
                              : Colors.black87,
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),

            // ── Selected type view ──────────────────────────
            if (_selectedType != null) ...[
              const SizedBox(height: 28),
              _CompatibilityCard(
                title: 'Can Donate To',
                icon: Icons.favorite_rounded,
                color: AppColors.available,
                bloodTypes:
                    BloodTypeCompatibility.canDonateTo[_selectedType] ??
                        [],
                description:
                    '$_selectedType can donate blood to these types:',
              ),
              const SizedBox(height: 16),
              _CompatibilityCard(
                title: 'Can Receive From',
                icon: Icons.download_rounded,
                color: AppColors.matched,
                bloodTypes: BloodTypeCompatibility
                    .getCompatibleDonors(_selectedType!),
                description:
                    '$_selectedType can receive blood from these types:',
              ),
              const SizedBox(height: 16),
              _FactCard(bloodType: _selectedType!),
            ],

            // ── Full table view ─────────────────────────────
            if (_selectedType == null) ...[
              const SizedBox(height: 28),
              const Text(
                'Full Compatibility Table',
                style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                    color: Colors.black87),
              ),
              const SizedBox(height: 12),
              ...BloodTypeCompatibility.canDonateTo.entries.map(
                (e) => Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.04),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  // ✅ Column instead of Row — no overflow
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              gradient: AppColors.gradientPrimary,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Center(
                              child: Text(
                                e.key,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          const Text(
                            'Can donate to:',
                            style: TextStyle(
                              color: Colors.grey,
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      // ✅ Wrap has full width now
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: e.value
                            .map((t) => Container(
                                  padding:
                                      const EdgeInsets.symmetric(
                                          horizontal: 10,
                                          vertical: 4),
                                  decoration: BoxDecoration(
                                    color: AppColors.available
                                        .withOpacity(0.1),
                                    borderRadius:
                                        BorderRadius.circular(8),
                                    border: Border.all(
                                        color: AppColors.available
                                            .withOpacity(0.3)),
                                  ),
                                  child: Text(
                                    t,
                                    style: const TextStyle(
                                      color: AppColors.available,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12,
                                    ),
                                  ),
                                ))
                            .toList(),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _CompatibilityCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color color;
  final List<String> bloodTypes;
  final String description;

  const _CompatibilityCard({
    required this.title,
    required this.icon,
    required this.color,
    required this.bloodTypes,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: color, size: 20),
              ),
              const SizedBox(width: 10),
              Text(
                title,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                  color: color,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(description,
              style:
                  TextStyle(color: Colors.grey.shade600, fontSize: 12)),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: bloodTypes
                .map((t) => Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 8),
                      decoration: BoxDecoration(
                        color: color.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(10),
                        border:
                            Border.all(color: color.withOpacity(0.3)),
                      ),
                      child: Text(
                        t,
                        style: TextStyle(
                          color: color,
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                    ))
                .toList(),
          ),
        ],
      ),
    );
  }
}

class _FactCard extends StatelessWidget {
  final String bloodType;

  const _FactCard({required this.bloodType});

  String _getFact(String type) {
    const facts = {
      'O-': '🌟 Universal donor! Your blood can save anyone.',
      'O+': '💪 Most common blood type. Always in high demand.',
      'A+': '❤️ Second most common. Great for A+ and AB+ patients.',
      'A-': '🦸 Rare and valuable — especially for A- and O- patients.',
      'B+': '✨ Can donate to B+ and AB+ recipients.',
      'B-': '💎 Rare type — your donation is especially precious.',
      'AB+': '🎯 Universal recipient! You can receive from anyone.',
      'AB-': '🔬 Rarest type. Only ~1% of people have AB-.',
    };
    return facts[type] ?? 'Every blood type is unique and valuable!';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.primary.withOpacity(0.06),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.primary.withOpacity(0.2)),
      ),
      child: Row(
        children: [
          const Text('💡', style: TextStyle(fontSize: 24)),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              _getFact(bloodType),
              style: const TextStyle(
                color: AppColors.primary,
                fontSize: 13,
                fontWeight: FontWeight.w500,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}