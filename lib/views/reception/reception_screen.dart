import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:food_hygiene_app/core/colors/app_colors.dart';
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
  File? _deliveryNoteFile;
  File? _signatureFile;
  bool _isCompliant = true;
  bool _isSaving = false;
  String _searchQuery = '';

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
      backgroundColor: AppColors.backgroundGrey,
      appBar: AppBar(
        title: const Text(
          "Reception Control",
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
    return Column(
      children: [
        Container(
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
                        ),
                        lastDate: DateTime.now(),
                        builder: (context, child) => _buildDialogTheme(child),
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
        ),
      ],
    );
  }

  Widget _buildRecordsSection(ReceptionViewModel viewModel, ThemeData theme) {
    return Expanded(
      child: Container(
        width: double.infinity,
        margin: const EdgeInsets.all(16),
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
        child: viewModel.isLoading
            ? const Center(child: CircularProgressIndicator())
            : viewModel.receptionRecords.isEmpty
            ? _buildEmptyState(theme)
            : ListView.separated(
                itemCount: viewModel.receptionRecords.length,
                separatorBuilder: (context, index) => const Divider(height: 24),
                itemBuilder: (context, index) => _ReceptionRecordCard(
                  record: viewModel.receptionRecords[index],
                  onEdit: () =>
                      _showEditDialog(viewModel.receptionRecords[index]),
                  onDelete: () =>
                      _deleteRecord(viewModel.receptionRecords[index]),
                ),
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
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 20),
          Icon(
            Icons.receipt_long_outlined,
            size: 60,
            color: AppColors.lightGrey,
          ),
          const SizedBox(height: 16),
          Text(
            'No reception records found',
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
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            ),
            onPressed: _showRecordDialog,
            child: const Text(
              'Add reception record',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  void _showRecordDialog() {
    _supplierController.clear();
    _productController.clear();
    _notesController.clear();
    _deliveryNoteFile = null;
    _signatureFile = null;
    _signatureController.clear();
    _isCompliant = true;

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
                    'Add Reception Record',
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: AppColors.darkGrey,
                    ),
                  ),
                  const SizedBox(height: 24),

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
                                    final record = ReceptionRecord(
                                      id: DateTime.now().millisecondsSinceEpoch
                                          .toString(),
                                      recordDate: _selectedDate,
                                      supplierName: _supplierController.text,
                                      productName: _productController.text,
                                      isCompliant: _isCompliant,
                                      notes: _notesController.text,
                                      recordedBy: 'Current User',
                                      deliveryNotePath: _deliveryNoteFile?.path,
                                      signaturePath: _signatureFile?.path,
                                    );

                                    await viewModel.addRecord(record);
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
                                  'Save',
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

class _ReceptionRecordCard extends StatelessWidget {
  final ReceptionRecord record;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _ReceptionRecordCard({
    required this.record,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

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
                  'Supplier: ${record.supplierName}',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Row(
                children: [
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
            'Product: ${record.productName}',
            style: theme.textTheme.bodyMedium,
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: record.isCompliant
                      ? AppColors.successColor.withOpacity(0.1)
                      : AppColors.errorColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      record.isCompliant ? Icons.check : Icons.close,
                      size: 16,
                      color: record.isCompliant
                          ? AppColors.successColor
                          : AppColors.errorColor,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      record.isCompliant ? 'Compliant' : 'Non-Compliant',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: record.isCompliant
                            ? AppColors.successColor
                            : AppColors.errorColor,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: AppColors.lightGrey.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.calendar_today,
                      size: 16,
                      color: AppColors.mediumGrey,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      DateFormat('dd/MM/yyyy').format(record.recordDate),
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: AppColors.mediumGrey,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (record.notes?.isNotEmpty ?? false) ...[
            const SizedBox(height: 8),
            Text('Notes: ${record.notes}', style: theme.textTheme.bodySmall),
          ],
          if (record.deliveryNotePath != null ||
              record.signaturePath != null) ...[
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                if (record.deliveryNotePath != null)
                  GestureDetector(
                    onTap: () =>
                        _showImageDialog(context, record.deliveryNotePath!),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.receipt,
                          size: 16,
                          color: AppColors.mediumGrey,
                        ),
                        const SizedBox(width: 4),
                        Text('Delivery Note', style: theme.textTheme.bodySmall),
                      ],
                    ),
                  ),
                if (record.signaturePath != null)
                  GestureDetector(
                    onTap: () =>
                        _showImageDialog(context, record.signaturePath!),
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
                  Text(
                    'Failed to load image',
                    style: TextStyle(color: Colors.grey),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
