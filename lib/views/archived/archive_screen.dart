import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:food_hygiene_app/core/colors/app_colors.dart';
import 'package:food_hygiene_app/data/models/archive_model.dart';
import 'package:food_hygiene_app/view_models/archive_view_model.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'dart:io';

class ArchiveScreen extends StatefulWidget {
  const ArchiveScreen({super.key});

  @override
  State<ArchiveScreen> createState() => _ArchiveScreenState();
}

class _ArchiveScreenState extends State<ArchiveScreen> {
  DateTime? _startDate;
  DateTime? _endDate;
  final List<ArchiveRecordType> _selectedTypes = [];
  final ScrollController _scrollController = ScrollController();
  bool _isLoadingMore = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadRecords();
    });
    _scrollController.addListener(_scrollListener);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _loadRecords() async {
    final viewModel = Provider.of<ArchiveViewModel>(context, listen: false);
    await viewModel.loadRecords(
      startDate: _startDate,
      endDate: _endDate,
      types: _selectedTypes.isNotEmpty ? _selectedTypes : null,
    );
  }

  void _scrollListener() {
    if (_scrollController.position.pixels ==
        _scrollController.position.maxScrollExtent) {
      _loadMoreRecords();
    }
  }

  Future<void> _loadMoreRecords() async {
    if (_isLoadingMore) return;
    
    final viewModel = Provider.of<ArchiveViewModel>(context, listen: false);
    if (!viewModel.hasMoreRecords) return;
    
    setState(() => _isLoadingMore = true);
    await viewModel.loadMoreRecords();
    setState(() => _isLoadingMore = false);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final viewModel = context.watch<ArchiveViewModel>();

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Text(
          "Archives",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        elevation: 0,
        backgroundColor: AppColors.primaryBlue,
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_alt, color: Colors.white),
            onPressed: _showFilterDialog,
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => viewModel.refresh(),
        child: Column(
          children: [
            // Filter indicators
            if (_startDate != null || _endDate != null || _selectedTypes.isNotEmpty)
              Container(
                padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                decoration: BoxDecoration(
                  color: AppColors.primaryBlue.withOpacity(0.05),
                  border: Border(
                    bottom: BorderSide(color: Colors.grey.shade200),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (_startDate != null || _endDate != null)
                      Row(
                        children: [
                          const Icon(Icons.calendar_today, size: 16, color: AppColors.mediumGrey),
                          const SizedBox(width: 8),
                          Text(
                            _getDateRangeText(),
                            style: theme.textTheme.bodySmall,
                          ),
                          const Spacer(),
                          TextButton(
                            onPressed: _clearDateFilters,
                            child: const Text('Clear', style: TextStyle(fontSize: 12)),
                          ),
                        ],
                      ),
                    if (_selectedTypes.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Wrap(
                          spacing: 8,
                          runSpacing: 4,
                          children: _selectedTypes.map((type) {
                            return Chip(
                              label: Text(
                                _typeToString(type),
                                style: TextStyle(
                                  fontSize: 12,
                                  color: _getTypeColor(type),
                                ),
                              ),
                              backgroundColor: _getTypeColor(type).withOpacity(0.1),
                              deleteIcon: const Icon(Icons.close, size: 16),
                              onDeleted: () => _removeTypeFilter(type),
                            );
                          }).toList(),
                        ),
                      ),
                  ],
                ),
              ),
            // Records List
            Expanded(
              child: viewModel.isLoading && viewModel.records.isEmpty
                  ? const Center(child: CircularProgressIndicator())
                  : viewModel.records.isEmpty
                      ? _buildEmptyState(theme)
                      : ListView.separated(
                          controller: _scrollController,
                          padding: const EdgeInsets.all(16),
                          itemCount: viewModel.records.length + (_isLoadingMore ? 1 : 0),
                          separatorBuilder: (context, index) =>
                              const SizedBox(height: 12),
                          itemBuilder: (context, index) {
                            if (index >= viewModel.records.length) {
                              return const Center(
                                child: Padding(
                                  padding: EdgeInsets.all(16),
                                  child: CircularProgressIndicator(),
                                ),
                              );
                            }
                            return _ArchiveRecordCard(
                              record: viewModel.records[index],
                              onTap: () => _showRecordDetails(context, viewModel.records[index]),
                            );
                          },
                        ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(ThemeData theme) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 20),
          Icon(
            Icons.archive_outlined,
            size: 60,
            color: AppColors.lightGrey,
          ),
          const SizedBox(height: 16),
          Text(
            'No records found for selected filters',
            style: theme.textTheme.bodyLarge?.copyWith(
              color: AppColors.mediumGrey,
            ),
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryBlue,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              padding: const EdgeInsets.symmetric(
                horizontal: 24,
                vertical: 12),
              ),
            onPressed: _showFilterDialog,
            child: const Text(
              'Adjust Filters',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _showFilterDialog() async {
    final newTypes = List<ArchiveRecordType>.from(_selectedTypes);
    DateTime? newStartDate = _startDate;
    DateTime? newEndDate = _endDate;
    final theme = Theme.of(context);

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom),
              child: Container(
                padding: const EdgeInsets.all(16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Filter Archives',
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close),
                          onPressed: () => Navigator.pop(context),
                        ),
                      ],
                    ),
                    const Divider(),
                    const SizedBox(height: 8),
                    const Text('Record Types:'),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: ArchiveRecordType.values.map((type) {
                        final isSelected = newTypes.contains(type);
                        return FilterChip(
                          label: Text(
                            _typeToString(type),
                            style: TextStyle(
                              color: isSelected ? Colors.white : null,
                            ),
                          ),
                          selected: isSelected,
                          onSelected: (selected) {
                            setState(() {
                              if (selected) {
                                newTypes.add(type);
                              } else {
                                newTypes.remove(type);
                              }
                            });
                          },
                          selectedColor: AppColors.primaryBlue,
                          checkmarkColor: Colors.white,
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 16),
                    const Text('Date Range:'),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: InkWell(
                            onTap: () async {
                              final date = await showDatePicker(
                                context: context,
                                initialDate: newStartDate ?? DateTime.now(),
                                firstDate: DateTime.now().subtract(const Duration(days: 365)),
                                lastDate: DateTime.now(),
                              );
                              if (date != null) {
                                setState(() => newStartDate = date);
                              }
                            },
                            child: InputDecorator(
                              decoration: const InputDecoration(
                                labelText: 'Start Date',
                                border: OutlineInputBorder(),
                                contentPadding: EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 14,
                                ),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    newStartDate == null
                                        ? 'Select date'
                                        : DateFormat('dd/MM/yyyy').format(newStartDate!),
                                  ),
                                  const Icon(Icons.calendar_today, size: 20),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: InkWell(
                            onTap: () async {
                              final date = await showDatePicker(
                                context: context,
                                initialDate: newEndDate ?? DateTime.now(),
                                firstDate: newStartDate ?? DateTime.now().subtract(const Duration(days: 365)),
                                lastDate: DateTime.now(),
                              );
                              if (date != null) {
                                setState(() => newEndDate = date);
                              }
                            },
                            child: InputDecorator(
                              decoration: const InputDecoration(
                                labelText: 'End Date',
                                border: OutlineInputBorder(),
                                contentPadding: EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 14,
                                ),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    newEndDate == null
                                        ? 'Select date'
                                        : DateFormat('dd/MM/yyyy').format(newEndDate!),
                                  ),
                                  const Icon(Icons.calendar_today, size: 20),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primaryBlue,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        onPressed: () {
                          Navigator.pop(context);
                          setState(() {
                            _selectedTypes.clear();
                            _selectedTypes.addAll(newTypes);
                            _startDate = newStartDate;
                            _endDate = newEndDate;
                          });
                          _loadRecords();
                        },
                        child: const Text(
                          'Apply Filters',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _showRecordDetails(BuildContext context, ArchiveRecord record) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.2),
                blurRadius: 20,
                spreadRadius: 2,
              ),
            ],
          ),
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Header
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: record.isCompliant ? Colors.green : Colors.orange,
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(20),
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
                      IconButton(
                        icon: const Icon(Icons.close, color: Colors.white),
                        onPressed: () => Navigator.pop(context),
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
                      // Record type and date
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: _getTypeColor(record.type).withOpacity(0.1),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              _typeToString(record.type),
                              style: TextStyle(
                                color: _getTypeColor(record.type),
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          const Spacer(),
                          Text(
                            DateFormat('dd MMM yyyy - hh:mm a').format(record.recordDate),
                            style: const TextStyle(color: Colors.grey),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      // Status
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: record.isCompliant
                              ? Colors.green.withOpacity(0.1)
                              : Colors.orange.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              record.isCompliant ? Icons.check : Icons.warning,
                              color: record.isCompliant ? Colors.green : Colors.orange,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              record.isCompliant ? 'Compliant' : 'Non-Compliant',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: record.isCompliant ? Colors.green : Colors.orange,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      // Details
                      const Text(
                        'Details',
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
                      // Attachments
                      if (record.photoPath != null || record.signaturePath != null)
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Attachments',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                if (record.photoPath != null)
                                  Expanded(
                                    child: Column(
                                      children: [
                                        const Text('Photo', style: TextStyle(fontSize: 12)),
                                        const SizedBox(height: 4),
                                        Container(
                                          height: 120,
                                          decoration: BoxDecoration(
                                            borderRadius: BorderRadius.circular(12),
                                            color: Colors.grey.shade100,
                                          ),
                                          child: ClipRRect(
                                            borderRadius: BorderRadius.circular(12),
                                            child: Image.file(
                                              File(record.photoPath!),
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
                                    ),
                                  ),
                                if (record.photoPath != null && record.signaturePath != null)
                                  const SizedBox(width: 16),
                                if (record.signaturePath != null)
                                  Expanded(
                                    child: Column(
                                      children: [
                                        const Text('Signature', style: TextStyle(fontSize: 12)),
                                        const SizedBox(height: 4),
                                        Container(
                                          height: 120,
                                          decoration: BoxDecoration(
                                            borderRadius: BorderRadius.circular(12),
                                            color: Colors.grey.shade100,
                                          ),
                                          child: record.signaturePath!.endsWith('.svg')
                                              ? SvgPicture.file(
                                                  File(record.signaturePath!),
                                                  fit: BoxFit.contain,
                                                )
                                              : Image.file(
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
                                    ),
                                  ),
                              ],
                            ),
                          ],
                        ),
                      const SizedBox(height: 24),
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

  String _getDateRangeText() {
    if (_startDate != null && _endDate != null) {
      return '${DateFormat('dd/MM/yyyy').format(_startDate!)} - ${DateFormat('dd/MM/yyyy').format(_endDate!)}';
    } else if (_startDate != null) {
      return 'From ${DateFormat('dd/MM/yyyy').format(_startDate!)}';
    } else if (_endDate != null) {
      return 'To ${DateFormat('dd/MM/yyyy').format(_endDate!)}';
    }
    return '';
  }

  void _clearDateFilters() {
    setState(() {
      _startDate = null;
      _endDate = null;
    });
    _loadRecords();
  }

  void _removeTypeFilter(ArchiveRecordType type) {
    setState(() {
      _selectedTypes.remove(type);
    });
    _loadRecords();
  }

  Color _getTypeColor(ArchiveRecordType type) {
    switch (type) {
      case ArchiveRecordType.temperature:
        return Colors.blue;
      case ArchiveRecordType.oil:
        return Colors.orange;
      case ArchiveRecordType.reception:
        return Colors.green;
      case ArchiveRecordType.traceability:
        return Colors.purple;
      case ArchiveRecordType.cooling:
        return Colors.cyan;
    }
  }

  String _typeToString(ArchiveRecordType type) {
    switch (type) {
      case ArchiveRecordType.temperature:
        return 'Temperature';
      case ArchiveRecordType.oil:
        return 'Oil';
      case ArchiveRecordType.reception:
        return 'Reception';
      case ArchiveRecordType.traceability:
        return 'Traceability';
      case ArchiveRecordType.cooling:
        return 'Cooling';
    }
  }
}

class _ArchiveRecordCard extends StatelessWidget {
  final ArchiveRecord record;
  final VoidCallback? onTap;

  const _ArchiveRecordCard({required this.record, this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: _getTypeColor(record.type).withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      _getTypeIcon(record.type),
                      color: _getTypeColor(record.type),
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          record.title,
                          style: theme.textTheme.bodyLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          DateFormat('dd MMM yyyy - hh:mm a').format(record.recordDate),
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: record.isCompliant
                          ? Colors.green.withOpacity(0.1)
                          : Colors.orange.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Text(
                      record.isCompliant ? 'Compliant' : 'Pending',
                      style: TextStyle(
                        fontSize: 12,
                        color: record.isCompliant ? Colors.green : Colors.orange,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                record.details,
                style: theme.textTheme.bodyMedium,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  if (record.photoPath != null)
                    Row(
                      children: [
                        const Icon(Icons.camera_alt, size: 16, color: Colors.grey),
                        const SizedBox(width: 4),
                        Text(
                          'Photo',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  if (record.photoPath != null && record.signaturePath != null)
                    const SizedBox(width: 12),
                  if (record.signaturePath != null)
                    Row(
                      children: [
                        const Icon(Icons.draw, size: 16, color: Colors.grey),
                        const SizedBox(width: 4),
                        Text(
                          'Signature',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  const Spacer(),
                  Text(
                    'View Details',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: AppColors.primaryBlue,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Icon(
                    Icons.arrow_forward_ios,
                    size: 12,
                    color: AppColors.primaryBlue,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Color _getTypeColor(ArchiveRecordType type) {
    switch (type) {
      case ArchiveRecordType.temperature:
        return Colors.blue;
      case ArchiveRecordType.oil:
        return Colors.orange;
      case ArchiveRecordType.reception:
        return Colors.green;
      case ArchiveRecordType.traceability:
        return Colors.purple;
      case ArchiveRecordType.cooling:
        return Colors.cyan;
    }
  }

  IconData _getTypeIcon(ArchiveRecordType type) {
    switch (type) {
      case ArchiveRecordType.temperature:
        return Icons.thermostat;
      case ArchiveRecordType.oil:
        return Icons.oil_barrel;
      case ArchiveRecordType.reception:
        return Icons.receipt;
      case ArchiveRecordType.traceability:
        return Icons.track_changes;
      case ArchiveRecordType.cooling:
        return Icons.ac_unit;
    }
  }
}