import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:food_hygiene_app/core/colors/app_colors.dart';
import 'package:food_hygiene_app/data/models/oil_model.dart';
import 'package:food_hygiene_app/view_models/oil_tracking_view_model.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:signature/signature.dart';

class OilScreen extends StatefulWidget {
  const OilScreen({super.key});

  @override
  State<OilScreen> createState() => _OilScreenState();
}

class _OilScreenState extends State<OilScreen> {
  String? _selectedFryer;
  DateTime _selectedDate = DateTime.now();
  final SignatureController _signatureController = SignatureController(
    penStrokeWidth: 3,
    penColor: Colors.black,
  );
  final TextEditingController _notesController = TextEditingController();
  final TextEditingController _maxUsageController = TextEditingController(text: '20');
  final TextEditingController _polarityController = TextEditingController();
  File? _photoFile;
  File? _signatureFile;
  String _selectedControlType = 'Change + cleaning';
  bool _isSaving = false;

  final List<String> _controlTypes = [
    'Change + cleaning',
    'Collection',
    'Filtration',
    'Strip',
    'Visual',
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadRecords();
    });
  }

  @override
  void dispose() {
    _signatureController.dispose();
    _notesController.dispose();
    _maxUsageController.dispose();
    _polarityController.dispose();
    super.dispose();
  }

  Future<void> _loadRecords() async {
    final viewModel = Provider.of<OilViewModel>(context, listen: false);
    await viewModel.loadOilRecords(fryerName: _selectedFryer);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final viewModel = context.watch<OilViewModel>();

    return Scaffold(
      backgroundColor: AppColors.backgroundGrey,
      appBar: AppBar(
        title: const Text(
          "Oil Tracking",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        elevation: 0,
        backgroundColor: AppColors.primaryBlue,
        leading: IconButton(
          icon: const Icon(CupertinoIcons.back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Header with Date Selection
            _buildHeaderSection(theme, viewModel),

            // Error Message
            if (viewModel.currentError != null)
              _buildErrorSection(viewModel, theme),

            // Fryer Selection
            _buildFryerSection(viewModel, theme),

            // Records List
            _buildRecordsSection(viewModel, theme),
            
          ],
        ),
      ),
      floatingActionButton: _selectedFryer == null
          ? null
          : FloatingActionButton(
              backgroundColor: AppColors.primaryBlue,
              child: const Icon(Icons.add, color: Colors.white),
              onPressed: _showRecordDialog,
            ),
    );
  }

  Widget _buildHeaderSection(ThemeData theme, OilViewModel viewModel) {
    return Container(
      padding: const EdgeInsets.all(16),
      color: AppColors.primaryBlue,
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Recorded on',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: Colors.white.withOpacity(0.8),
                ),
              ),
              GestureDetector(
                onTap: () async {
                  final date = await showDatePicker(
                    context: context,
                    initialDate: _selectedDate,
                    firstDate: DateTime.now().subtract(
                      const Duration(days: 180),
                  ), lastDate: DateTime.now(),
                  );
                  if (date != null) {
                    setState(() => _selectedDate = date);
                    _loadRecords();
                  }
                },
                child: Row(
                  children: [
                    Text(
                      DateFormat('dd/MM/yyyy').format(_selectedDate),
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Icon(Icons.edit, color: Colors.white, size: 18),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Done at',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: Colors.white.withOpacity(0.8),
                ),
              ),
              Text(
                DateFormat('HH:mm').format(DateTime.now()),
                style: theme.textTheme.titleMedium?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildErrorSection(OilViewModel viewModel, ThemeData theme) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(8),
      color: Colors.red[100],
      child: Row(
        children: [
          const Icon(Icons.error_outline, color: Colors.red),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              viewModel.currentError!,
              style: theme.textTheme.bodySmall?.copyWith(color: Colors.red),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.close, size: 16),
            onPressed: viewModel.clearError,
          ),
        ],
      ),
    );
  }

  Widget _buildFryerSection(OilViewModel viewModel, ThemeData theme) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      margin: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Fryers',
                style: theme.textTheme.titleSmall?.copyWith(
                  color: AppColors.darkGrey,
                  fontWeight: FontWeight.bold,
                ),
              ),
              GestureDetector(
                onTap: _showAddFryerDialog,
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: AppColors.primaryBlue,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black12,
                        blurRadius: 4,
                        offset: const Offset(2, 2),
                      ),
                    ],
                  ),
                  child: const Icon(Icons.add, color: Colors.white, size: 20),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (viewModel.fryerNames.isEmpty)
            Center(
              child: Text(
                'No fryers added',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: AppColors.mediumGrey,
                ),
              ),
            )
          else
            Column(
              children: viewModel.fryerNames.map((fryer) {
                return _FryerRadio(
                  fryer: fryer,
                  isSelected: _selectedFryer == fryer,
                  onTap: () {
                    setState(() => _selectedFryer = fryer);
                    _loadRecords();
                  },
                );
              }).toList(),
            ),
        ],
      ),
    );
  }

  Widget _buildRecordsSection(OilViewModel viewModel, ThemeData theme) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: _selectedFryer == null
          ? _buildEmptyState(theme, 'Select a fryer to view records')
          : viewModel.isLoading
              ? const Center(child: CircularProgressIndicator())
              : viewModel.oilRecords.isEmpty
                  ? _buildEmptyState(theme, 'No records found for selected fryer')
                  : Column(
                      children: viewModel.oilRecords.map((record) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 16),
                          child: _OilRecordCard(
                            record: record,
                            onEdit: () => _showEditDialog(record),
                            onIncrement: () async {
                              await viewModel.incrementUsage(_selectedFryer!);
                              if (mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('Usage count increased')),
                                );
                              }
                            },
                            onDelete: () => _confirmDeleteRecord(record),
                          ),
                        );
                      }).toList(),
                    ),
    );
  }

  Widget _buildEmptyState(ThemeData theme, String message) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 40),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.fastfood_outlined, size: 60, color: AppColors.lightGrey),
          const SizedBox(height: 16),
          Text(
            message,
            style: theme.textTheme.bodyLarge?.copyWith(
              color: AppColors.mediumGrey,
            ),
          ),
          if (_selectedFryer != null) ...[
            const SizedBox(height: 16),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryBlue,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
              ),
              onPressed: _showRecordDialog,
              child: const Text(
                'Add oil change record',
                style: TextStyle(color: Colors.white),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Future<void> _confirmDeleteRecord(OilRecord record) async {
    final confirmed = await showCupertinoDialog<bool>(
      context: context,
      builder: (context) => CupertinoAlertDialog(
        title: const Text('Delete Record?'),
        content: const Text('This action cannot be undone'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      final viewModel = Provider.of<OilViewModel>(context, listen: false);
      await viewModel.deleteOilRecord(record.id, record.fryerName);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Record deleted')),
        );
      }
    }
  }

  void _showAddFryerDialog() {
    final TextEditingController fryerNameController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) {
        final theme = Theme.of(context);

        return Dialog(
          insetPadding: const EdgeInsets.symmetric(
            horizontal: 20,
            vertical: 24,
          ),
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Add New Fryer',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppColors.darkGrey,
                  ),
                ),
                const SizedBox(height: 24),
                TextFormField(
                  controller: fryerNameController,
                  decoration: InputDecoration(
                    labelText: 'Fryer Name',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide(color: AppColors.lightGrey),
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter fryer name';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          side: BorderSide(color: AppColors.mediumGrey),
                        ),
                        onPressed: () => Navigator.pop(context),
                        child: Text(
                          'Cancel',
                          style: theme.textTheme.bodyLarge?.copyWith(
                            color: AppColors.darkGrey,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primaryBlue,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        onPressed: () {
                          if (fryerNameController.text.isNotEmpty) {
                            final viewModel = Provider.of<OilViewModel>(
                              context,
                              listen: false,
                            );
                            final record = OilRecord(
                              id: DateTime.now().millisecondsSinceEpoch.toString(),
                              fryerName: fryerNameController.text,
                              recordDate: DateTime.now(),
                              maxUsage: 20,
                              recordedBy: 'System',
                              notes: 'Initial setup',
                              usageCount: 0,
                            );

                            viewModel.addOilRecord(record).then((_) {
                              setState(() {
                                _selectedFryer = fryerNameController.text;
                                _loadRecords();
                              });
                              Navigator.pop(context);
                            });
                          }
                        },
                        child: Text(
                          'Save',
                          style: theme.textTheme.bodyLarge?.copyWith(
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showRecordDialog() {
    _notesController.clear();
    _maxUsageController.text = '20';
    _polarityController.clear();
    _photoFile = null;
    _signatureFile = null;
    _signatureController.clear();
    _selectedControlType = 'Change + cleaning';
    _isSaving = false;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) {
          final theme = Theme.of(context);

          return Dialog(
            insetPadding: const EdgeInsets.symmetric(
              horizontal: 20,
              vertical: 24,
            ),
            backgroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Add Oil Change Record',
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: AppColors.darkGrey,
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'Fryer: $_selectedFryer',
                    style: theme.textTheme.bodyLarge,
                  ),
                  const SizedBox(height: 16),

                  // Control Type Selection
                  Text('Control Type', style: theme.textTheme.bodyMedium),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<String>(
                    value: _selectedControlType,
                    items: _controlTypes.map((type) {
                      return DropdownMenuItem<String>(
                        value: type,
                        child: Text(type),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() => _selectedControlType = value!);
                    },
                    decoration: InputDecoration(
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide(color: AppColors.lightGrey),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 14,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Polarity Percentage
                  TextFormField(
                    controller: _polarityController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: 'Polarity (%)',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide(color: AppColors.lightGrey),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 14,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Max Usage Count
                  TextFormField(
                    controller: _maxUsageController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: 'Max Usage Count',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide(color: AppColors.lightGrey),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 14,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Notes
                  TextFormField(
                    controller: _notesController,
                    decoration: InputDecoration(
                      labelText: 'Notes (Optional)',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide(color: AppColors.lightGrey),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 14,
                      ),
                    ),
                    maxLines: 3,
                  ),
                  const SizedBox(height: 16),

                  // Photo Section
                  _buildPhotoSection(setState, theme),
                  const SizedBox(height: 16),

                  // Signature Section
                  _buildSignatureSection(setState, theme),
                  const SizedBox(height: 32),

                  // Action Buttons
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                            side: BorderSide(color: AppColors.mediumGrey),
                          ),
                          onPressed: _isSaving ? null : () => Navigator.pop(context),
                          child: Text(
                            'Cancel',
                            style: theme.textTheme.bodyLarge?.copyWith(
                              color: AppColors.darkGrey,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primaryBlue,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          onPressed: _isSaving ? null : () async {
                            final maxUsage = int.tryParse(_maxUsageController.text);
                            final polarity = double.tryParse(_polarityController.text);

                            if (maxUsage == null || maxUsage <= 0) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Please enter valid max usage'),
                                ),
                              );
                              return;
                            }

                            setState(() => _isSaving = true);
                            try {
                              final viewModel = Provider.of<OilViewModel>(
                                context,
                                listen: false,
                              );
                              final record = OilRecord(
                                id: DateTime.now().millisecondsSinceEpoch.toString(),
                                fryerName: _selectedFryer!,
                                recordDate: _selectedDate,
                                usageCount: 0,
                                maxUsage: maxUsage,
                                notes: _notesController.text,
                                recordedBy: 'Current User',
                                photoPath: _photoFile?.path,
                                signaturePath: _signatureFile?.path,
                                controlType: _selectedControlType,
                                polarity: polarity,
                              );

                              await viewModel.addOilRecord(record);
                              await _loadRecords();
                              if (mounted) Navigator.pop(context);
                            } finally {
                              if (mounted) setState(() => _isSaving = false);
                            }
                          },
                          child: _isSaving
                              ? const SizedBox(
                                  height: 20,
                                  width: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : Text(
                                  'Save',
                                  style: theme.textTheme.bodyLarge?.copyWith(
                                    color: Colors.white,
                                  ),
                                ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  void _showEditDialog(OilRecord record) {
    _notesController.text = record.notes;
    _maxUsageController.text = record.maxUsage.toString();
    _polarityController.text = record.polarity?.toString() ?? '';
    _selectedControlType = record.controlType;
    _photoFile = record.photoPath != null ? File(record.photoPath!) : null;
    _signatureFile = record.signaturePath != null ? File(record.signaturePath!) : null;
    _signatureController.clear();
    _isSaving = false;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) {
          final theme = Theme.of(context);

          return Dialog(
            insetPadding: const EdgeInsets.symmetric(
              horizontal: 20,
              vertical: 24,
            ),
            backgroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Edit Oil Record',
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: AppColors.darkGrey,
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'Fryer: ${record.fryerName}',
                    style: theme.textTheme.bodyLarge,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Recorded on: ${DateFormat('dd/MM/yyyy').format(record.recordDate)}',
                    style: theme.textTheme.bodySmall,
                  ),
                  const SizedBox(height: 16),

                  // Control Type Selection
                  Text('Control Type', style: theme.textTheme.bodyMedium),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<String>(
                    value: _selectedControlType,
                    items: _controlTypes.map((type) {
                      return DropdownMenuItem<String>(
                        value: type,
                        child: Text(type),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() => _selectedControlType = value!);
                    },
                    decoration: InputDecoration(
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide(color: AppColors.lightGrey),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 14,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Polarity Percentage
                  TextFormField(
                    controller: _polarityController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: 'Polarity (%)',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide(color: AppColors.lightGrey),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 14,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Max Usage Count
                  TextFormField(
                    controller: _maxUsageController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: 'Max Usage Count',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide(color: AppColors.lightGrey),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 14,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Notes
                  TextFormField(
                    controller: _notesController,
                    decoration: InputDecoration(
                      labelText: 'Notes',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide(color: AppColors.lightGrey),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 14,
                      ),
                    ),
                    maxLines: 3,
                  ),
                  const SizedBox(height: 16),

                  // Photo Section
                  _buildPhotoSection(setState, theme),
                  const SizedBox(height: 16),

                  // Signature Section
                  _buildSignatureSection(setState, theme),
                  const SizedBox(height: 32),

                  // Action Buttons
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                            side: BorderSide(color: AppColors.mediumGrey),
                          ),
                          onPressed: _isSaving ? null : () => Navigator.pop(context),
                          child: Text(
                            'Cancel',
                            style: theme.textTheme.bodyLarge?.copyWith(
                              color: AppColors.darkGrey,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primaryBlue,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          onPressed: _isSaving ? null : () async {
                            final maxUsage = int.tryParse(_maxUsageController.text);
                            final polarity = double.tryParse(_polarityController.text);

                            if (maxUsage == null || maxUsage <= 0) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Please enter valid max usage'),
                                ),
                              );
                              return;
                            }

                            setState(() => _isSaving = true);
                            try {
                              final viewModel = Provider.of<OilViewModel>(
                                context,
                                listen: false,
                              );
                              final updatedRecord = record.copyWith(
                                maxUsage: maxUsage,
                                notes: _notesController.text,
                                photoPath: _photoFile?.path,
                                signaturePath: _signatureFile?.path,
                                controlType: _selectedControlType,
                                polarity: polarity,
                              );

                              await viewModel.updateOilRecord(updatedRecord);
                              await _loadRecords();
                              if (mounted) Navigator.pop(context);
                            } finally {
                              if (mounted) setState(() => _isSaving = false);
                            }
                          },
                          child: _isSaving
                              ? const SizedBox(
                                  height: 20,
                                  width: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : Text(
                                  'Update',
                                  style: theme.textTheme.bodyLarge?.copyWith(
                                    color: Colors.white,
                                  ),
                                ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildPhotoSection(
    void Function(void Function()) setState,
    ThemeData theme,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Oil Condition Photo', style: theme.textTheme.bodyMedium),
        const SizedBox(height: 8),
        if (_photoFile != null)
          Stack(
            alignment: Alignment.topRight,
            children: [
              Container(
                height: 200,
                width: double.infinity,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  color: Colors.grey.shade100,
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.file(
                    _photoFile!,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.broken_image, size: 40, color: Colors.grey),
                          const SizedBox(height: 8),
                          const Text('Failed to load image'),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              Positioned(
                top: 8,
                right: 8,
                child: Row(
                  children: [
                    FloatingActionButton.small(
                      heroTag: null,
                      backgroundColor: Colors.black54,
                      child: const Icon(Icons.close, color: Colors.white),
                      onPressed: () => setState(() => _photoFile = null),
                    ),
                    const SizedBox(width: 8),
                    FloatingActionButton.small(
                      heroTag: null,
                      backgroundColor: Colors.black54,
                      child: const Icon(Icons.camera_alt, color: Colors.white),
                      onPressed: () async {
                        final image = await ImagePicker().pickImage(
                          source: ImageSource.camera,
                          imageQuality: 80,
                          maxWidth: 800,
                        );
                        if (image != null) {
                          setState(() => _photoFile = File(image.path));
                        }
                      },
                    ),
                  ],
                ),
              ),
            ],
          )
        else
          GestureDetector(
            onTap: () async {
              final image = await ImagePicker().pickImage(
                source: ImageSource.camera,
                imageQuality: 80,
                maxWidth: 800,
              );
              if (image != null) {
                setState(() => _photoFile = File(image.path));
              }
            },
            child: Container(
              height: 200,
              width: double.infinity,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppColors.lightGrey),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.camera_alt, size: 40, color: AppColors.mediumGrey),
                  const SizedBox(height: 8),
                  Text(
                    'Tap to take photo',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: AppColors.mediumGrey,
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildSignatureSection(
    void Function(void Function()) setState,
    ThemeData theme,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text('Signature', style: theme.textTheme.bodyMedium),
            if (_signatureFile != null) ...[
              const SizedBox(width: 8),
              Icon(Icons.check_circle, color: AppColors.successColor, size: 16),
              Text('Saved', style: TextStyle(color: AppColors.successColor)),
            ],
          ],
        ),
        const SizedBox(height: 8),
        Container(
          height: 150,
          decoration: BoxDecoration(
            border: Border.all(color: AppColors.lightGrey),
            borderRadius: BorderRadius.circular(8),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: _signatureFile != null
                ? GestureDetector(
                    onTap: () => _showFullSignature(context),
                    child: Image.file(
                      _signatureFile!,
                      fit: BoxFit.contain,
                      errorBuilder: (_, __, ___) => Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.broken_image, size: 40, color: Colors.grey),
                            const SizedBox(height: 8),
                            const Text('Failed to load signature'),
                          ],
                        ),
                      ),
                    ),
                  )
                : Signature(
                    controller: _signatureController,
                    backgroundColor: Colors.white,
                  ),
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () {
                  setState(() {
                    _signatureController.clear();
                    _signatureFile = null;
                  });
                },
                child: const Text('Clear'),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryBlue,
                ),
                onPressed: () async {
                  if (_signatureController.isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Please provide a signature'),
                      ),
                    );
                    return;
                  }
                  try {
                    final signature = await _signatureController.toPngBytes();
                    final directory = await getApplicationDocumentsDirectory();
                    final file = File(
                      '${directory.path}/signature_${DateTime.now().millisecondsSinceEpoch}.png',
                    );
                    await file.writeAsBytes(signature!);
                    setState(() => _signatureFile = file);
                  } catch (e) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Error saving signature: $e')),
                    );
                  }
                },
                child: const Text(
                  'Save Signature',
                  style: TextStyle(color: Colors.white),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  void _showFullSignature(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => Dialog(
        child: InteractiveViewer(
          child: Image.file(
            _signatureFile!,
            errorBuilder: (_, __, ___) => Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.broken_image, size: 40, color: Colors.grey),
                  const SizedBox(height: 8),
                  const Text('Failed to load signature'),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _FryerRadio extends StatelessWidget {
  final String fryer;
  final bool isSelected;
  final VoidCallback onTap;

  const _FryerRadio({
    required this.fryer,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Radio<String>(
            value: fryer,
            groupValue: isSelected ? fryer : null,
            onChanged: (value) => onTap(),
            activeColor: AppColors.primaryBlue,
          ),
          const SizedBox(width: 8),
          Text(fryer, style: Theme.of(context).textTheme.bodyMedium),
        ],
      ),
    );
  }
}

class _OilRecordCard extends StatelessWidget {
  final OilRecord record;
  final VoidCallback onEdit;
  final VoidCallback onIncrement;
  final VoidCallback onDelete;

  const _OilRecordCard({
    required this.record,
    required this.onEdit,
    required this.onIncrement,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final progress = record.usagePercentage;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.lightGrey),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  'Fryer: ${record.fryerName}',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.add, size: 20),
                    onPressed: onIncrement,
                    color: AppColors.primaryBlue,
                  ),
                  IconButton(
                    icon: const Icon(Icons.edit, size: 20),
                    onPressed: onEdit,
                    color: AppColors.primaryBlue,
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete, size: 20),
                    onPressed: onDelete,
                    color: Colors.red,
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Recorded on: ${DateFormat('dd/MM/yyyy').format(record.recordDate)}',
            style: theme.textTheme.bodySmall,
          ),
          const SizedBox(height: 8),
          Text(
            'Control Type: ${record.controlType}',
            style: theme.textTheme.bodySmall,
          ),
          if (record.polarity != null) ...[
            const SizedBox(height: 8),
            Text(
              'Polarity: ${record.polarity}%',
              style: theme.textTheme.bodySmall,
            ),
          ],
          const SizedBox(height: 8),
          LinearProgressIndicator(
            value: progress,
            backgroundColor: AppColors.lightGrey,
            color: progress > 0.8 ? Colors.red : AppColors.primaryBlue,
          ),
          const SizedBox(height: 4),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Usage: ${record.usageCount}/${record.maxUsage}',
                style: theme.textTheme.bodySmall,
              ),
              if (record.needsReplacement)
                Text(
                  'NEEDS REPLACEMENT',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: Colors.red,
                    fontWeight: FontWeight.bold,
                  ),
                ),
            ],
          ),
          if (record.notes.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text('Notes: ${record.notes}', style: theme.textTheme.bodySmall),
          ],
          if (record.photoPath != null || record.signaturePath != null) ...[
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                if (record.photoPath != null)
                  GestureDetector(
                    onTap: () => _showImageDialog(context, record.photoPath!),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.camera_alt, size: 16, color: AppColors.mediumGrey),
                        const SizedBox(width: 4),
                        Text('Photo', style: theme.textTheme.bodySmall),
                      ],
                    ),
                  ),
                if (record.signaturePath != null)
                  GestureDetector(
                    onTap: () => _showImageDialog(context, record.signaturePath!),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.draw, size: 16, color: AppColors.mediumGrey),
                        const SizedBox(width: 4),
                        Text('Signature', style: theme.textTheme.bodySmall),
                      ],
                    ),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  void _showImageDialog(BuildContext context, String path) {
    showDialog(
      context: context,
      builder: (_) => Dialog(
        child: InteractiveViewer(
          child: Image.file(
            File(path),
            errorBuilder: (_, __, ___) => Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.broken_image, size: 40, color: Colors.grey),
                  const SizedBox(height: 8),
                  const Text('Failed to load image'),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}