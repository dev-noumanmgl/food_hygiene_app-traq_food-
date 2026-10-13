import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:food_hygiene_app/core/colors/app_colors.dart';
import 'package:food_hygiene_app/core/constants/app_assets.dart';
import 'package:food_hygiene_app/core/widgets/app_widgets.dart';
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
  final VoidCallback? onToggleLock;
  final bool isUnlocked;

  const DashboardContent({
    super.key,
    required this.enableControls,
    this.onToggleLock,
    this.isUnlocked = true,
  });

  @override
  State<DashboardContent> createState() => _DashboardContentState();
}

class _DashboardContentState extends State<DashboardContent> {
  final List<Map<String, dynamic>> controlSections = [
    {
      'icon': AppAssets.receptionIcon,
      'title': 'Reception Control',
      'subtitle': 'Goods inward checks',
      'route': '/reception',
      'dummy': false,
    },
    {
      'icon': AppAssets.temperatureIcon,
      'title': 'Temperature Control',
      'subtitle': 'Cold chain logs',
      'route': '/temperature',
      'dummy': false,
    },
    {
      'icon': AppAssets.oilIcon,
      'title': 'Oil Tracking',
      'subtitle': 'Fryer oil quality',
      'route': '/oil',
      'dummy': false,
    },
    {
      'icon': AppAssets.traceabilityIcon,
      'title': 'Traceability',
      'subtitle': 'Batch & lot tracking',
      'route': '/traceability',
      'dummy': false,
    },
    {
      'icon': AppAssets.coolingIcon,
      'title': 'Cooling Process',
      'subtitle': 'Cool-down records',
      'route': '/cooling',
      'dummy': false,
    },
    {
      'icon': Icons.settings_rounded,
      'title': 'Configure Units',
      'subtitle': 'Units & preferences',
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

  String _timeAwareGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return ColoredBox(
      color: AppColors.background,
      child: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildTopHeader(theme),
              const SizedBox(height: 16),
              _buildHeroCard(theme),
              const SizedBox(height: 16),
              _buildStatsRow(),
              const SizedBox(height: 22),
              AppSectionHeader(
                title: 'Modules',
                subtitle: 'Daily hygiene controls',
              ),
              const SizedBox(height: 12),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 10,
                  childAspectRatio: 1.05,
                ),
                itemCount: controlSections.length,
                itemBuilder: (context, index) {
                  final section = controlSections[index];
                  return FeatureTile(
                    icon: section['icon'],
                    title: section['title'] as String,
                    subtitle: section['subtitle'] as String,
                    enabled: widget.enableControls,
                    onTap: widget.enableControls
                        ? () => _onControlSectionTap(section)
                        : null,
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTopHeader(ThemeData theme) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Dashboard',
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  widget.isUnlocked
                      ? 'All modules available'
                      : 'Controls locked',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: widget.onToggleLock,
            style: IconButton.styleFrom(
              backgroundColor: AppColors.surface,
              side: const BorderSide(color: AppColors.cardBorder),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            icon: Icon(
              widget.isUnlocked ? Icons.lock_open_rounded : Icons.lock_rounded,
              color: AppColors.primary,
              size: 20,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeroCard(ThemeData theme) {
    return AppSurfaceCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${_timeAwareGreeting()}',
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Review checks and add records for today.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: widget.enableControls
                      ? () => _showNewRecordOptions(context)
                      : null,
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text('New record'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: widget.enableControls
                      ? () => _showRecentRecords(context)
                      : null,
                  icon: const Icon(Icons.history, size: 18),
                  label: const Text('Recent'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatsRow() {
    return Row(
      children: [
        Expanded(
          child: FutureBuilder<List<ArchiveRecord>>(
            future: _todayRecords,
            builder: (context, snapshot) {
              final count =
                  snapshot.hasData ? snapshot.data!.length.toString() : '0';
              return StatMetricCard(
                title: "Today's Records",
                value: count,
                icon: Icons.check_circle_outline_rounded,
                accent: AppColors.success,
                onTap: () => _showRecordsDialog(
                  context,
                  "Today's Records",
                  _todayRecords,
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
              final count =
                  snapshot.hasData ? snapshot.data!.length.toString() : '0';
              return StatMetricCard(
                title: 'Pending Items',
                value: count,
                icon: Icons.pending_actions_rounded,
                accent: AppColors.warning,
                onTap: () => _showRecordsDialog(
                  context,
                  'Pending Items',
                  _pendingRecords,
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  void _onControlSectionTap(Map<String, dynamic> section) {
    if (section['dummy'] as bool) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${section['title']} (Demo only)')),
      );
      return;
    }

    switch (section['route'] as String) {
      case '/configure':
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const SettingsScreen()),
        );
        break;
      case '/cooling':
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const CoolingScreen()),
        );
        break;
      case '/traceability':
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => const TraceabilityScreen(),
          ),
        );
        break;
      case '/reception':
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const ReceptionScreen()),
        );
        break;
      case '/temperature':
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const TemperatureScreen()),
        );
        break;
      case '/oil':
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const OilScreen()),
        );
        break;
      default:
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${section['title']} (Coming soon)')),
        );
    }
  }

  void _showNewRecordOptions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.cardBorder,
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
              const SizedBox(height: 16),
              const AppSectionHeader(
                title: 'Create New Record',
                subtitle: 'Choose a record type',
              ),
              const SizedBox(height: 16),
              GridView.count(
                shrinkWrap: true,
                crossAxisCount: 3,
                mainAxisSpacing: 8,
                crossAxisSpacing: 8,
                children: [
                  _buildRecordTypeOption(
                    context,
                    AppAssets.receptionIcon,
                    'Reception',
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
                    'Temperature',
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
                    'Oil',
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
                    'Traceability',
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
                    'Cooling',
                    () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const CoolingScreen(),
                      ),
                    ),
                  ),
                ],
              ),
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
      borderRadius: BorderRadius.circular(16),
      onTap: () {
        Navigator.pop(context);
        onTap();
      },
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Image.asset(icon, height: 24, width: 24),
          ),
          const SizedBox(height: 8),
          Text(
            title,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Future<void> _showRecentRecords(BuildContext context) async {
    final records = await _recentRecords;
    if (!context.mounted) return;
    _showRecordsDialog(context, 'Recent Records', Future.value(records));
  }

  Future<void> _showRecordsDialog(
    BuildContext context,
    String title,
    Future<List<ArchiveRecord>> recordsFuture,
  ) async {
    final records = await recordsFuture;
    if (!context.mounted) return;

    showDialog(
      context: context,
      builder: (context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          elevation: 0,
          backgroundColor: Colors.transparent,
          insetPadding: const EdgeInsets.symmetric(horizontal: 20),
          child: AppSurfaceCard(
            padding: EdgeInsets.zero,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(18),
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [AppColors.gradientStart, AppColors.gradientEnd],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(20),
                      topRight: Radius.circular(20),
                    ),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.history_rounded, color: Colors.white),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          title,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                if (records.isEmpty)
                  Padding(
                    padding: const EdgeInsets.all(8),
                    child: EmptyStateView(
                      icon: Icons.inbox_outlined,
                      title: 'No records found',
                      message: 'Records will appear here once you create them.',
                    ),
                  )
                else
                  SizedBox(
                    height: MediaQuery.of(context).size.height * 0.5,
                    width: double.infinity,
                    child: ListView.builder(
                      padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
                      itemCount: records.length,
                      itemBuilder: (context, index) {
                        return _buildRecordListItem(context, records[index]);
                      },
                    ),
                  ),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: const BoxDecoration(
                    border: Border(top: BorderSide(color: AppColors.cardBorder)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text('Close'),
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
        icon = Icons.thermostat_rounded;
        color = AppColors.info;
        break;
      case ArchiveRecordType.oil:
        icon = Icons.oil_barrel_rounded;
        color = AppColors.warning;
        break;
      case ArchiveRecordType.reception:
        icon = Icons.receipt_long_rounded;
        color = AppColors.success;
        break;
      case ArchiveRecordType.traceability:
        icon = Icons.track_changes_rounded;
        color = AppColors.primary;
        break;
      case ArchiveRecordType.cooling:
        icon = Icons.ac_unit_rounded;
        color = AppColors.accent;
        break;
    }

    return AppSurfaceCard(
      margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
      padding: const EdgeInsets.all(12),
      onTap: () => _showRecordDetails(context, record),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  record.title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  record.details,
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.textSecondary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  DateFormat('dd MMM yyyy - hh:mm a').format(record.recordDate),
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textTertiary,
                  ),
                ),
              ],
            ),
          ),
          StatusBadge(
            label: record.isCompliant ? 'OK' : 'Review',
            isSuccess: record.isCompliant,
          ),
        ],
      ),
    );
  }

  void _showRecordDetails(BuildContext context, ArchiveRecord record) {
    Navigator.pop(context);

    showDialog(
      context: context,
      builder: (context) {
        final headerColor =
            record.isCompliant ? AppColors.success : AppColors.warning;

        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          elevation: 0,
          backgroundColor: Colors.transparent,
          insetPadding: const EdgeInsets.symmetric(horizontal: 20),
          child: AppSurfaceCard(
            padding: EdgeInsets.zero,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        headerColor,
                        headerColor.withValues(alpha: 0.75),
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
                        record.isCompliant
                            ? Icons.check_circle_rounded
                            : Icons.warning_amber_rounded,
                        color: Colors.white,
                        size: 28,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          record.title,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      StatusBadge(
                        label: record.type.toString().split('.').last,
                        isSuccess: true,
                        color: AppColors.primary,
                        background: AppColors.primary.withValues(alpha: 0.1),
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'Details',
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 15,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        record.details,
                        style: const TextStyle(
                          fontSize: 15,
                          color: AppColors.textSecondary,
                          height: 1.4,
                        ),
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'Record Date',
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 15,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        DateFormat('dd MMM yyyy - hh:mm a')
                            .format(record.recordDate),
                        style: const TextStyle(fontSize: 15),
                      ),
                      if (record.photoPath != null) ...[
                        const SizedBox(height: 16),
                        const Text(
                          'Attached Photo',
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 15,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 8),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(14),
                          child: Container(
                            height: 160,
                            width: double.infinity,
                            color: AppColors.surfaceMuted,
                            child: Image.file(
                              File(record.photoPath!),
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) =>
                                  Center(
                                child: Icon(
                                  Icons.broken_image_outlined,
                                  size: 48,
                                  color: AppColors.textTertiary,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                      if (record.signaturePath != null) ...[
                        const SizedBox(height: 16),
                        const Text(
                          'Signature',
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 15,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Container(
                          height: 88,
                          width: double.infinity,
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(14),
                            color: AppColors.surfaceMuted,
                            border: Border.all(color: AppColors.cardBorder),
                          ),
                          child: record.signaturePath!.endsWith('.svg')
                              ? SvgPicture.memory(
                                  File(record.signaturePath!)
                                      .readAsBytesSync(),
                                  height: 70,
                                )
                              : Image.file(
                                  File(record.signaturePath!),
                                  fit: BoxFit.contain,
                                  errorBuilder: (context, error, stackTrace) =>
                                      Center(
                                    child: Icon(
                                      Icons.broken_image_outlined,
                                      size: 48,
                                      color: AppColors.textTertiary,
                                    ),
                                  ),
                                ),
                        ),
                      ],
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: const BoxDecoration(
                    border: Border(top: BorderSide(color: AppColors.cardBorder)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text('Close'),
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
}
