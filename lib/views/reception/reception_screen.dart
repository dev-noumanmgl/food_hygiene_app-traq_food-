import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:food_hygiene_app/core/colors/app_colors.dart';
import 'package:food_hygiene_app/core/widgets/app_widgets.dart';
import 'package:food_hygiene_app/data/models/reception_model.dart';
import 'package:food_hygiene_app/view_models/reception_view_model.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:signature/signature.dart';

class ReceptionScreen extends StatefulWidget {
  const ReceptionScreen({super.key});

  @override
  State<ReceptionScreen> createState() => _ReceptionScreenState();
}

class _ReceptionScreenState extends State<ReceptionScreen> {
  DateTime _selectedDate = DateTime.now();
  final SignatureController _signatureController = SignatureController(
    penStrokeWidth: 3,
    penColor: Colors.black,
  );
  final TextEditingController _supplierController = TextEditingController();
  final TextEditingController _productController = TextEditingController();
  final TextEditingController _notesController = TextEditingController();
  final TextEditingController _searchController = TextEditingController();
  final TextEditingController _batchController = TextEditingController();
  final TextEditingController _quantityController = TextEditingController();
  final TextEditingController _productTempController = TextEditingController();
  final TextEditingController _vehicleTempController = TextEditingController();
  File? _deliveryNoteFile;
  File? _signatureFile;
  bool _isCompliant = true;
  bool _isSaving = false;
  String _searchQuery = '';
  String _packagingCondition = 'Good';
  DateTime? _expiryDate;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await _loadRecords();
      _verifyData();
    });
  }

  Future<void> _verifyData() async {
    final viewModel = Provider.of<ReceptionViewModel>(context, listen: false);
    debugPrint('Records loaded: ${viewModel.receptionRecords.length}');
    if (viewModel.receptionRecords.isNotEmpty) {
      final record = viewModel.receptionRecords.first;
      debugPrint('Sample record: ${record.toMap()}');
      if (record.deliveryNotePath != null) {
        debugPrint(
          'Image exists: ${await File(record.deliveryNotePath!).exists()}',
        );
      }
      if (record.signaturePath != null) {
        debugPrint(
          'Signature exists: ${await File(record.signaturePath!).exists()}',
        );
      }
    }
  }

  @override
  void dispose() {
    _signatureController.dispose();
    _supplierController.dispose();
    _productController.dispose();
    _notesController.dispose();
    _searchController.dispose();
    _batchController.dispose();
    _quantityController.dispose();
    _productTempController.dispose();
    _vehicleTempController.dispose();
    super.dispose();
  }

  Future<void> _loadRecords() async {
    final viewModel = Provider.of<ReceptionViewModel>(context, listen: false);
    await viewModel.loadRecords();
    if (_searchQuery.isNotEmpty) {
      viewModel.filterRecords(_searchQuery);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final viewModel = context.watch<ReceptionViewModel>();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Reception Control'),
        leading: IconButton(
          icon: const Icon(CupertinoIcons.back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Column(
        children: [
          // Header with Date Selection and Search
          _buildHeaderSection(theme, viewModel),

          // Records List
          _buildRecordsSection(viewModel, theme),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.primaryBlue,
        child: const Icon(Icons.add, color: Colors.white),
        onPressed: _showRecordDialog,
      ),
    );
  }

  Widget _buildHeaderSection(ThemeData theme, ReceptionViewModel viewModel) {
    return ScreenMetaHeader(
      selectedDate: _selectedDate,
      onDateTap: () async {
        final date = await showDatePicker(
          context: context,
          initialDate: _selectedDate,
          firstDate: DateTime.now().subtract(const Duration(days: 180)),
          lastDate: DateTime.now(),
          builder: (context, child) => _buildDialogTheme(child),
        );
        if (date != null) {
          setState(() => _selectedDate = date);
          _loadRecords();
        }
      },
    );
  }

  Widget _buildRecordsSection(ReceptionViewModel viewModel, ThemeData theme) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: viewModel.isLoading
            ? const Center(child: CircularProgressIndicator())
            : viewModel.receptionRecords.isEmpty
                ? _buildEmptyState(theme)
                : ListView(
                    children: viewModel.receptionRecords.map((record) {
                      final meta = <String>[
                        DateFormat('dd MMM yyyy').format(record.recordDate),
                        if (record.batchNumber != null &&
                            record.batchNumber!.isNotEmpty)
                          'Batch ${record.batchNumber}',
                        if (record.deliveryNotePath != null) 'Delivery note',
                        if (record.signaturePath != null) 'Signature',
                      ];
                      return RecordDataCard(
                        title: record.supplierName,
                        subtitle: record.productName,
                        isCompliant: record.isCompliant,
                        meta: meta,
                        onEdit: () => _showEditDialog(record),
                        onDelete: () => _deleteRecord(record),
                      );
                    }).toList(),
                  ),
      ),
    );
  }

  Future<void> _deleteRecord(ReceptionRecord record
  ) async {
    final confirmed = await showCupertinoDialog<bool>(
      context: context,
      builder: (_) => CupertinoAlertDialog(
        title: const Text('Delete Record?'),
        content: const Text('This action cannot be undone'),
        actions: [
          CupertinoDialogAction(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          CupertinoDialogAction(
            onPressed: () => Navigator.pop(context, true),
            isDestructiveAction: true, // Makes button red (iOS style)
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      final viewModel = Provider.of<ReceptionViewModel>(context, listen: false);
      await viewModel.deleteRecord(record.id);
      await _loadRecords();
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Record deleted')));
      }
    }
  }

  Future<void> _exportRecords() async {
    try {
      final viewModel = Provider.of<ReceptionViewModel>(context, listen: false);
      final directory = await getExternalStorageDirectory();
      final file = File(
        '${directory?.path}/reception_records_${DateFormat('yyyyMMdd').format(DateTime.now())}.csv',
      );
      await file.writeAsString(viewModel.recordsToCsv());
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Exported to ${file.path}')));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Export failed: $e')));
      }
    }
  }

  Widget _buildEmptyState(ThemeData theme) {
    return Center(
      child: EmptyStateView(
        icon: Icons.receipt_long_outlined,
        title: 'No reception records',
        message: 'No records found for this date.',
        actionLabel: 'Add reception record',
        onAction: _showRecordDialog,
      ),
    );
  }

  void _showRecordDialog() {
    _supplierController.clear();
    _productController.clear();
    _notesController.clear();
    _batchController.clear();
    _quantityController.clear();
    _productTempController.clear();
    _vehicleTempController.clear();
    _deliveryNoteFile = null;
    _signatureFile = null;
    _signatureController.clear();
    _isCompliant = true;
    _packagingCondition = 'Good';
    _expiryDate = null;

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
              borderRadius: BorderRadius.circular(20),
            ),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Goods reception check',
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: AppColors.darkGrey,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Capture delivery details for compliance',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: AppColors.mediumGrey,
                    ),
                  ),
                  const SizedBox(height: 20),
                  TextFormField(
                    controller: _supplierController,
                    decoration: const InputDecoration(
                      labelText: 'Supplier name *',
                      prefixIcon: Icon(Icons.local_shipping_outlined),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _productController,
                    decoration: const InputDecoration(
                      labelText: 'Product name *',
                      prefixIcon: Icon(Icons.inventory_2_outlined),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _batchController,
                          decoration: const InputDecoration(
                            labelText: 'Batch / lot',
                            prefixIcon: Icon(Icons.qr_code_2_outlined),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextFormField(
                          controller: _quantityController,
                          decoration: const InputDecoration(
                            labelText: 'Quantity',
                            hintText: 'e.g. 12 kg',
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _productTempController,
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          decoration: const InputDecoration(
                            labelText: 'Product °C',
                            suffixText: '°C',
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextFormField(
                          controller: _vehicleTempController,
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          decoration: const InputDecoration(
                            labelText: 'Vehicle °C',
                            suffixText: '°C',
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    value: _packagingCondition,
                    decoration: const InputDecoration(
                      labelText: 'Packaging condition',
                      prefixIcon: Icon(Icons.inventory_outlined),
                    ),
                    items: const [
                      DropdownMenuItem(value: 'Good', child: Text('Good')),
                      DropdownMenuItem(value: 'Damaged', child: Text('Damaged')),
                      DropdownMenuItem(value: 'Opened', child: Text('Opened')),
                      DropdownMenuItem(value: 'Soiled', child: Text('Soiled')),
                    ],
                    onChanged: (v) {
                      if (v != null) setState(() => _packagingCondition = v);
                    },
                  ),
                  const SizedBox(height: 12),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Expiry / use-by date'),
                    subtitle: Text(
                      _expiryDate == null
                          ? 'Optional'
                          : DateFormat('dd/MM/yyyy').format(_expiryDate!),
                    ),
                    trailing: IconButton(
                      icon: const Icon(Icons.event_outlined, color: AppColors.primaryBlue),
                      onPressed: () async {
                        final date = await showDatePicker(
                          context: context,
                          initialDate: _expiryDate ?? DateTime.now().add(const Duration(days: 7)),
                          firstDate: DateTime.now().subtract(const Duration(days: 30)),
                          lastDate: DateTime.now().add(const Duration(days: 730)),
                        );
                        if (date != null) setState(() => _expiryDate = date);
                      },
                    ),
                  ),
                  Row(
                    children: [
                      Text('Compliant', style: theme.textTheme.bodyMedium),
                      const SizedBox(width: 12),
                      Switch(
                        value: _isCompliant,
                        onChanged: (value) =>
                            setState(() => _isCompliant = value),
                        activeColor: AppColors.primaryBlue,
                      ),
                      Text(
                        _isCompliant ? 'Yes' : 'No',
                        style: theme.textTheme.bodyMedium,
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _notesController,
                    decoration: const InputDecoration(
                      labelText: 'Notes / non-compliance details',
                      prefixIcon: Icon(Icons.notes_outlined),
                    ),
                    maxLines: 3,
                  ),
                  const SizedBox(height: 16),
                  _buildPhotoSection(setState, theme, isDeliveryNote: true),
                  const SizedBox(height: 16),
                  _buildSignatureSection(setState, theme),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text('Cancel'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: _isSaving
                              ? null
                              : () async {
                                  setState(() => _isSaving = true);
                                  try {
                                    if (_supplierController.text.isEmpty ||
                                        _productController.text.isEmpty) {
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        const SnackBar(
                                          content: Text('Please fill required fields'),
                                        ),
                                      );
                                      return;
                                    }
                                    if (_signatureFile == null) {
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        const SnackBar(
                                          content: Text('Please provide a signature'),
                                        ),
                                      );
                                      return;
                                    }

                                    final viewModel =
                                        Provider.of<ReceptionViewModel>(
                                      context,
                                      listen: false,
                                    );
                                    final record = ReceptionRecord(
                                      id: DateTime.now()
                                          .millisecondsSinceEpoch
                                          .toString(),
                                      recordDate: _selectedDate,
                                      supplierName: _supplierController.text.trim(),
                                      productName: _productController.text.trim(),
                                      isCompliant: _isCompliant,
                                      notes: _notesController.text.trim().isEmpty
                                          ? null
                                          : _notesController.text.trim(),
                                      recordedBy: 'Current User',
                                      deliveryNotePath: _deliveryNoteFile?.path,
                                      signaturePath: _signatureFile?.path,
                                      productTemperature: double.tryParse(
                                        _productTempController.text,
                                      ),
                                      batchNumber: _batchController.text.trim().isEmpty
                                          ? null
                                          : _batchController.text.trim(),
                                      quantity: _quantityController.text.trim().isEmpty
                                          ? null
                                          : _quantityController.text.trim(),
                                      expiryDate: _expiryDate,
                                      vehicleTemperature: double.tryParse(
                                        _vehicleTempController.text,
                                      ),
                                      packagingCondition: _packagingCondition,
                                    );

                                    await viewModel.addRecord(record);
                                    await _loadRecords();
                                    if (mounted) Navigator.pop(context);
                                  } finally {
                                    if (mounted) {
                                      setState(() => _isSaving = false);
                                    }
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
                              : const Text('Save reception'),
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

  void _showEditDialog(ReceptionRecord record) {
    _supplierController.text = record.supplierName;
    _productController.text = record.productName;
    _isCompliant = record.isCompliant;
    _notesController.text = record.notes ?? '';
    _deliveryNoteFile = record.deliveryNotePath != null
        ? File(record.deliveryNotePath!)
        : null;
    _signatureFile = record.signaturePath != null
        ? File(record.signaturePath!)
        : null;
    _signatureController.clear();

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
                    'Edit Reception Record',
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: AppColors.darkGrey,
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'Recorded on: ${DateFormat('dd/MM/yyyy').format(record.recordDate)}',
                    style: theme.textTheme.bodySmall,
                  ),
                  const SizedBox(height: 16),

                  // Supplier Name
                  TextFormField(
                    controller: _supplierController,
                    decoration: InputDecoration(
                      labelText: 'Supplier Name',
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

                  // Product Name
                  TextFormField(
                    controller: _productController,
                    decoration: InputDecoration(
                      labelText: 'Product Name',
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

                  // Compliance Toggle
                  Row(
                    children: [
                      Text('Compliant:', style: theme.textTheme.bodyMedium),
                      const SizedBox(width: 16),
                      Switch(
                        value: _isCompliant,
                        onChanged: (value) =>
                            setState(() => _isCompliant = value),
                        activeColor: AppColors.primaryBlue,
                      ),
                      Text(
                        _isCompliant ? 'Yes' : 'No',
                        style: theme.textTheme.bodyMedium,
                      ),
                    ],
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

                  // Delivery Note Photo
                  _buildPhotoSection(setState, theme, isDeliveryNote: true),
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
                          onPressed: _isSaving
                              ? null
                              : () async {
                                  setState(() => _isSaving = true);
                                  try {
                                    if (_supplierController.text.isEmpty ||
                                        _productController.text.isEmpty) {
                                      ScaffoldMessenger.of(
                                        context,
                                      ).showSnackBar(
                                        const SnackBar(
                                          content: Text(
                                            'Please fill all required fields',
                                          ),
                                        ),
                                      );
                                      return;
                                    }
                                    if (_signatureFile == null) {
                                      ScaffoldMessenger.of(
                                        context,
                                      ).showSnackBar(
                                        const SnackBar(
                                          content: Text(
                                            'Please provide a signature',
                                          ),
                                        ),
                                      );
                                      return;
                                    }

                                    final viewModel =
                                        Provider.of<ReceptionViewModel>(
                                          context,
                                          listen: false,
                                        );
                                    final updatedRecord = record.copyWith(
                                      supplierName: _supplierController.text,
                                      productName: _productController.text,
                                      isCompliant: _isCompliant,
                                      notes: _notesController.text,
                                      deliveryNotePath: _deliveryNoteFile?.path,
                                      signaturePath: _signatureFile?.path,
                                    );

                                    await viewModel.updateRecord(updatedRecord);
                                    await _loadRecords();
                                    if (mounted) Navigator.pop(context);
                                  } finally {
                                    if (mounted)
                                      setState(() => _isSaving = false);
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
                              : const Text(
                                  'Update',
                                  style: TextStyle(color: Colors.white),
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
    ThemeData theme, {
    bool isDeliveryNote = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          isDeliveryNote ? 'Delivery Note Photo' : 'Photo',
          style: theme.textTheme.bodyMedium,
        ),
        const SizedBox(height: 8),
        GestureDetector(
          onTap: () async {
            try {
              final image = await ImagePicker().pickImage(
                source: ImageSource.camera,
                imageQuality: 80,
                maxWidth: 800,
              );
              if (image != null) {
                setState(() => _deliveryNoteFile = File(image.path));
              }
            } catch (e) {
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Error capturing image: $e')),
                );
              }
            }
          },
          child: Container(
            height: 200,
            width: double.infinity,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              color: Colors.grey.shade100,
              border: Border.all(color: AppColors.lightGrey),
            ),
            child: _deliveryNoteFile != null
                ? Stack(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.file(
                          _deliveryNoteFile!,
                          fit: BoxFit.cover,
                          width: double.infinity,
                          height: double.infinity,
                          errorBuilder: (_, __, ___) => Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.broken_image,
                                  size: 40,
                                  color: Colors.grey,
                                ),
                                Text(
                                  'Failed to load image',
                                  style: TextStyle(color: Colors.grey),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        top: 8,
                        right: 8,
                        child: IconButton(
                          icon: Container(
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              color: Colors.black54,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.close,
                              color: Colors.white,
                              size: 20,
                            ),
                          ),
                          onPressed: () =>
                              setState(() => _deliveryNoteFile = null),
                        ),
                      ),
                    ],
                  )
                : Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.camera_alt, size: 40, color: Colors.grey),
                        const SizedBox(height: 8),
                        Text(
                          'Tap to take photo',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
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
                            Icon(
                              Icons.broken_image,
                              size: 40,
                              color: Colors.grey,
                            ),
                            Text(
                              'Failed to load signature',
                              style: TextStyle(color: Colors.grey),
                            ),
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
      builder: (_) =>
          Dialog(child: InteractiveViewer(child: Image.file(_signatureFile!))),
    );
  }

  Widget _buildDialogTheme(Widget? child) {
    return Theme(
      data: Theme.of(context).copyWith(
        dialogBackgroundColor: Colors.white,
        dialogTheme: DialogThemeData(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        colorScheme: ColorScheme.light(
          primary: AppColors.primaryBlue,
          onPrimary: Colors.white,
          surface: Colors.white,
          onSurface: Colors.black,
        ),
      ),
      child: child!,
    );
  }
}
