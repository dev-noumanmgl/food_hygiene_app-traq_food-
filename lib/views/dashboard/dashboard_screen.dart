import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:food_hygiene_app/core/colors/app_colors.dart';
import 'package:food_hygiene_app/core/constants/app_assets.dart';
import 'package:food_hygiene_app/data/models/archive_model.dart';
import 'package:food_hygiene_app/data/repositories/archive_repository.dart';
import 'package:food_hygiene_app/views/cooling/cooling_screen.dart';
import 'package:food_hygiene_app/views/oil_tracking/oil_tracking_screen.dart';
import 'package:food_hygiene_app/views/reception/reception_screen.dart';
import 'package:food_hygiene_app/views/settings/settings_screen.dart';
import 'package:food_hygiene_app/views/temperature/temperature_screen.dart';
import 'package:food_hygiene_app/views/traceability/traceability_screen.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

class DashboardContent extends StatefulWidget {
  final bool enableControls;
  const DashboardContent({super.key, required this.enableControls});

  @override
  State<DashboardContent> createState() => _DashboardContentState();
}

class _DashboardContentState extends State<DashboardContent> {
  final List<Map<String, dynamic>> controlSections = [
    {
      'icon': AppAssets.receptionIcon,
      'title': 'Reception Control',
      'route': '/reception',
      'dummy': false,
    },
    {
      'icon': AppAssets.temperatureIcon,
      'title': 'Temperature Control',
      'route': '/temperature',
      'dummy': false,
    },
    {
      'icon': AppAssets.oilIcon,
      'title': 'Oil Tracking',
      'route': '/oil',
      'dummy': false,
    },
    {
      'icon': AppAssets.traceabilityIcon,
      'title': 'Traceability',
      'route': '/traceability',
      'dummy': false,
    },
    {
      'icon': AppAssets.coolingIcon,
      'title': 'Cooling Process',
      'route': '/cooling',
      'dummy': false,
    },
    {
      'icon': Icons.settings,
      'title': 'Configure Units',
      'route': '/configure',
      'dummy': false,
    },
  ];

  late Future<List<ArchiveRecord>> _todayRecords;
  late Future<List<ArchiveRecord>> _pendingRecords;
  late Future<List<ArchiveRecord>> _recentRecords;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  void _loadData() {
    final archiveRepo = Provider.of<ArchiveRepository>(context, listen: false);
    final now = DateTime.now();
    final todayStart = DateTime(now.year, now.month, now.day);

    setState(() {
      _todayRecords = archiveRepo.getAllRecords(startDate: todayStart);
      _pendingRecords = archiveRepo.getAllRecords().then(
        (records) => records.where((r) => !r.isCompliant).toList(),
      );
      _recentRecords = archiveRepo.getAllRecords();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.only(top: 16, right: 8, left: 8),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Greeting Card
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8.0),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [AppColors.primaryBlue, AppColors.gradientStart],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "Good Morning!",
                      style: TextStyle(
                        fontSize: 20,
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      "Stay on top of your food hygiene standards",
                      style: TextStyle(color: Colors.white70),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        _buildQuickAction(
                          Icons.add,
                          "New Record",
                          onTap: () {
                            if (!widget.enableControls) return;
                            _showNewRecordOptions(context);
                          },
                        ),
                        const SizedBox(width: 12),
                        _buildQuickAction(
                          Icons.history,
                          "Recent",
                          onTap: () {
                            if (!widget.enableControls) return;
                            _showRecentRecords(context);
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Stats Row
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8.0),
              child: Row(
                children: [
                  Expanded(
                    child: FutureBuilder<List<ArchiveRecord>>(
                      future: _todayRecords,
                      builder: (context, snapshot) {
                        final count = snapshot.hasData
                            ? snapshot.data!.length.toString()
                            : '0';
                        return GestureDetector(
                          onTap: () => _showRecordsDialog(
                            context,
                            "Today's Records",
                            _todayRecords,
                          ),
                          child: _buildStatCard(
                            title: "Today's Records",
                            count: count,
                            color: Colors.green,
                            icon: Icons.check_circle,
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FutureBuilder<List<ArchiveRecord>>(
                      future: _pendingRecords,
                      builder: (context, snapshot) {
                        final count = snapshot.hasData
                            ? snapshot.data!.length.toString()
                            : '0';
                        return GestureDetector(
                          onTap: () => _showRecordsDialog(
                            context,
                            "Pending Items",
                            _pendingRecords,
                          ),
                          child: _buildStatCard(
                            title: "Pending Items",
                            count: count,
                            color: Colors.orange,
                            icon: Icons.pending_actions,
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Control Sections Title
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    "Control Sections",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primaryBlue,
                    ),
                  ),
                  TextButton(
                    onPressed: widget.enableControls
                        ? () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text("Showing all control sections"),
                              ),
                            );
                          }
                        : null,
                    child: const Text(
                      "View All",
                      style: TextStyle(color: AppColors.primaryBlue),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // Control Section Grid
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8.0),
              child: GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 1.2,
                children: controlSections.map((section) {
                  return _buildControlCard(
                    section['icon'],
                    section['title'],
                    onTap: widget.enableControls
                        ? () {
                            if (section['dummy']) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    "${section['title']} (Demo only)",
                                  ),
                                ),
                              );
                            } else {
                              switch (section['route']) {
                                case '/configure':
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) =>
                                          const SettingsScreen(),
                                    ),
                                  );
                                  break;
                                case '/cooling':
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) =>
                                          const CoolingScreen(),
                                    ),
                                  );
                                  break;
                                case '/traceability':
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) =>
                                          const TraceabilityScreen(),
                                    ),
                                  );
                                  break;
                                case '/reception':
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) =>
                                          const ReceptionScreen(),
                                    ),
                                  );
                                  break;
                                case '/temperature':
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) =>
                                          const TemperatureScreen(),
                                    ),
                                  );
                                  break;
                                case '/oil':
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => const OilScreen(),
                                    ),
                                  );
                                  break;
                                default:
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        "${section['title']} (Coming soon)",
                                      ),
                                    ),
                                  );
                              }
                            }
                          }
                        : null,
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  void _showNewRecordOptions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                "Create New Record",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              GridView.count(
                shrinkWrap: true,
                crossAxisCount: 3,
                children: [
                  _buildRecordTypeOption(
                    context,
                    AppAssets.receptionIcon,
                    "Reception",
                    () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const ReceptionScreen(),
                      ),
                    ),
                  ),
                  _buildRecordTypeOption(
                    context,
                    AppAssets.temperatureIcon,
                    "Temperature",
                    () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const TemperatureScreen(),
                      ),
                    ),
                  ),
                  _buildRecordTypeOption(
                    context,
                    AppAssets.oilIcon,
                    "Oil",
                    () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const OilScreen(),
                      ),
                    ),
                  ),
                  _buildRecordTypeOption(
                    context,
                    AppAssets.traceabilityIcon,
                    "Traceability",
                    () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const TraceabilityScreen(),
                      ),
                    ),
                  ),
                  _buildRecordTypeOption(
                    context,
                    AppAssets.coolingIcon,
                    "Cooling",
                    () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const CoolingScreen(),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
            ],
          ),
        );
      },
    );
  }

  Widget _buildRecordTypeOption(
    BuildContext context,
    String icon,
    String title,
    VoidCallback onTap,
  ) {
    return InkWell(
      onTap: () {
        Navigator.pop(context); // Close the bottom sheet
        onTap();
      },
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.primaryBlue.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Image.asset(icon, height: 24, width: 24),
          ),
          const SizedBox(height: 8),
          Text(
            title,
            style: const TextStyle(fontSize: 12),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Future<void> _showRecentRecords(BuildContext context) async {
    final records = await _recentRecords;
    _showRecordsDialog(context, "Recent Records", Future.value(records));
  }

  Future<void> _showRecordsDialog(
    BuildContext context,
    String title,
    Future<List<ArchiveRecord>> recordsFuture,
  ) async {
    final records = await recordsFuture;

    showDialog(
      context: context,
      builder: (context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          elevation: 0,
          backgroundColor: Colors.transparent,
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.2),
                  blurRadius: 20,
                  spreadRadius: 2,
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Header with gradient
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [AppColors.primaryBlue, AppColors.gradientStart],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(20),
                      topRight: Radius.circular(20),
                    ),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.history, color: Colors.white),
                      const SizedBox(width: 12),
                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),

                // Records list
                if (records.isEmpty)
                  Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      children: [
                        Icon(
                          Icons.info_outline,
                          size: 48,
                          color: Colors.grey.shade400,
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          "No records found",
                          style: TextStyle(fontSize: 16, color: Colors.grey),
                        ),
                      ],
                    ),
                  )
                else
                  SizedBox(
                    height: MediaQuery.of(context).size.height * 0.5,
                    width: double.infinity,
                    child: ListView.builder(
                      padding: const EdgeInsets.only(top: 8),
                      itemCount: records.length,
                      itemBuilder: (context, index) {
                        final record = records[index];
                        return _buildRecordListItem(context, record);
                      },
                    ),
                  ),

                // Footer with close button
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    border: Border(
                      top: BorderSide(color: Colors.grey.shade200),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      TextButton(
                        style: TextButton.styleFrom(
                          foregroundColor: AppColors.primaryBlue,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 24,
                            vertical: 8,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onPressed: () => Navigator.pop(context),
                        child: const Text("Close"),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildRecordListItem(BuildContext context, ArchiveRecord record) {
    IconData icon;
    Color color;

    switch (record.type) {
      case ArchiveRecordType.temperature:
        icon = Icons.thermostat;
        color = Colors.blue;
        break;
      case ArchiveRecordType.oil:
        icon = Icons.oil_barrel;
        color = Colors.orange;
        break;
      case ArchiveRecordType.reception:
        icon = Icons.receipt;
        color = Colors.green;
        break;
      case ArchiveRecordType.traceability:
        icon = Icons.track_changes;
        color = Colors.purple;
        break;
      case ArchiveRecordType.cooling:
        icon = Icons.ac_unit;
        color = Colors.cyan;
        break;
    }

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 2,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => _showRecordDetails(context, record),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: color, size: 24),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      record.title,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      record.details,
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.grey.shade600,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      DateFormat(
                        'dd MMM yyyy - hh:mm a',
                      ).format(record.recordDate),
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade500,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                record.isCompliant ? Icons.check_circle : Icons.warning,
                color: record.isCompliant ? Colors.green : Colors.orange,
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showRecordDetails(BuildContext context, ArchiveRecord record) {
    Navigator.pop(context); // Close the records list dialog

    showDialog(
      context: context,
      builder: (context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          elevation: 0,
          backgroundColor: Colors.transparent,
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.2),
                  blurRadius: 20,
                  spreadRadius: 2,
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header with status indicator
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        record.isCompliant ? Colors.green : Colors.orange,
                        record.isCompliant
                            ? Colors.green.shade300
                            : Colors.orange.shade300,
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(20),
                      topRight: Radius.circular(20),
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        record.isCompliant ? Icons.check_circle : Icons.warning,
                        color: Colors.white,
                        size: 28,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          record.title,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Content
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Record type chip
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.primaryBlue.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          record.type.toString().split('.').last,
                          style: TextStyle(
                            color: AppColors.primaryBlue,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Details section
                      const Text(
                        "Details:",
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        record.details,
                        style: const TextStyle(fontSize: 15),
                      ),
                      const SizedBox(height: 16),

                      // Date section
                      const Text(
                        "Record Date:",
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        DateFormat(
                          'dd MMM yyyy - hh:mm a',
                        ).format(record.recordDate),
                        style: const TextStyle(fontSize: 15),
                      ),

                      // Photo attachment if available
                      if (record.photoPath != null) ...[
                        const SizedBox(height: 16),
                        const Text(
                          "Attached Photo:",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Container(
                          height: 150,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12),
                            color: Colors.grey.shade100,
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: Image.file(
                              File(record.photoPath!), // Load actual image
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) =>
                                  Center(
                                    child: Icon(
                                      Icons.broken_image,
                                      size: 48,
                                      color: Colors.grey.shade400,
                                    ),
                                  ),
                            ),
                          ),
                        ),
                      ],

                      // Signature if available
                      if (record.signaturePath != null) ...[
                        const SizedBox(height: 16),
                        const Text(
                          "Signature:",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Container(
                          height: 80,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12),
                            color: Colors.grey.shade100,
                          ),
                          child: record.signaturePath!.endsWith('.svg')
                              ? SvgPicture.file(
                                  // For SVG signatures
                                  File(record.signaturePath!),
                                  height: 70,
                                )
                              : Image.file(
                                  // For PNG signatures
                                  File(record.signaturePath!),
                                  fit: BoxFit.contain,
                                  errorBuilder: (context, error, stackTrace) =>
                                      Center(
                                        child: Icon(
                                          Icons.broken_image,
                                          size: 48,
                                          color: Colors.grey.shade400,
                                        ),
                                      ),
                                ),
                        ),
                      ],
                    ],
                  ),
                ),

                // Footer with close button
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    border: Border(
                      top: BorderSide(color: Colors.grey.shade200),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      TextButton(
                        style: TextButton.styleFrom(
                          foregroundColor: AppColors.primaryBlue,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 24,
                            vertical: 8,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onPressed: () => Navigator.pop(context),
                        child: const Text("Close"),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildQuickAction(IconData icon, String label, {VoidCallback? onTap}) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.2),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 18, color: Colors.white),
              const SizedBox(width: 6),
              Text(
                label,
                style: const TextStyle(color: Colors.white, fontSize: 12),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatCard({
    required String title,
    required String count,
    required Color color,
    required IconData icon,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 4)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Icon(icon, color: color, size: 28),
              Text(
                count,
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: const TextStyle(fontSize: 14, color: Colors.black87),
          ),
        ],
      ),
    );
  }

  Widget _buildControlCard(dynamic icon, String title, {VoidCallback? onTap}) {
    return Opacity(
      opacity: onTap != null ? 1.0 : 0.6,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 4)],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                height: 60,
                width: 60,
                decoration: const BoxDecoration(
                  color: Color(0xFFE8F1FC),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: icon is String
                      ? Image.asset(icon, height: 30, width: 30)
                      : Icon(
                          icon as IconData,
                          size: 30,
                          color: AppColors.primaryBlue,
                        ),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                title,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: onTap != null ? Colors.black : Colors.grey,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
