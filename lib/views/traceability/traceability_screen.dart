import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:food_hygiene_app/core/colors/app_colors.dart';
import 'package:food_hygiene_app/core/widgets/app_widgets.dart';
import 'package:food_hygiene_app/data/models/traceability_model.dart';
import 'package:food_hygiene_app/view_models/traceability_view_model.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:signature/signature.dart';

class TraceabilityScreen extends StatefulWidget {
  const TraceabilityScreen({super.key});

  @override
  State<TraceabilityScreen> createState() => _TraceabilityScreenState();
}

class _TraceabilityScreenState extends State<TraceabilityScreen> {
  DateTime _selectedDate = DateTime.now();
  final SignatureController _signatureController = SignatureController(
    penStrokeWidth: 3,
    penColor: Colors.black,
  );
  final TextEditingController _productController = TextEditingController();
  final TextEditingController _batchController = TextEditingController();
  final TextEditingController _supplierController = TextEditingController();
  final TextEditingController _locationController = TextEditingController();
  final TextEditingController _notesController = TextEditingController();
  final TextEditingController _searchController = TextEditingController();
  final TextEditingController _quantityController = TextEditingController();
  final TextEditingController _allergenInfoController = TextEditingController();
  final TextEditingController _destinationController = TextEditingController();
  File? _photoFile;
  File? _signatureFile;
  DateTime? _selectedExpiryDate;
  DateTime? _selectedReceivedDate;
  bool _isSaving = false;
  String _searchQuery = '';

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
    _productController.dispose();
    _batchController.dispose();
    _supplierController.dispose();
    _locationController.dispose();
    _notesController.dispose();
    _searchController.dispose();
    _quantityController.dispose();
    _allergenInfoController.dispose();
    _destinationController.dispose();
    super.dispose();
  }

  Future<void> _loadRecords() async {
    final viewModel = Provider.of<TraceabilityViewModel>(context, listen: false);
    await viewModel.loadRecords();
    if (_searchQuery.isNotEmpty) {
      viewModel.filterRecords(_searchQuery);
    }
  }

  Future<void> _deleteRecord(TraceabilityRecord record) async {
    final confirmed = await showCupertinoDialog<bool>(
      context: context,
      builder: (_) => CupertinoAlertDialog(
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
      final viewModel = Provider.of<TraceabilityViewModel>(context, listen: false);
      await viewModel.deleteRecord(record.id);
      await _loadRecords();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Record deleted')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final viewModel = context.watch<TraceabilityViewModel>();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Product Traceability'),
        leading: IconButton(
          icon: const Icon(CupertinoIcons.back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Column(
        children: [
          _buildHeaderSection(theme, viewModel),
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

  Widget _buildHeaderSection(ThemeData theme, TraceabilityViewModel viewModel) {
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

  bool _traceabilityIsCompliant(TraceabilityRecord record) {
    if (record.expiryDate == null) return true;
    return !record.expiryDate!.isBefore(
      DateTime.now().subtract(const Duration(days: 1)),
    );
  }

  Widget _buildRecordsSection(TraceabilityViewModel viewModel, ThemeData theme) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: viewModel.isLoading
            ? const Center(child: CircularProgressIndicator())
            : viewModel.records.isEmpty
                ? _buildEmptyState(theme)
                : ListView(
                    children: viewModel.records.map((record) {
                      final compliant = _traceabilityIsCompliant(record);
                      final meta = <String>[
                        DateFormat('dd MMM yyyy').format(record.recordDate),
                        record.storageLocation,
                        if (record.expiryDate != null)
                          'Expiry ${DateFormat('dd MMM yyyy').format(record.expiryDate!)}',
                        if (record.photoPath != null) 'Photo',
                        if (record.signaturePath != null) 'Signature',
                      ];
                      return RecordDataCard(
                        title: record.productName,
                        subtitle:
                            'Batch ${record.batchNumber} · ${record.supplier}',
                        isCompliant: compliant,
                        statusLabel: record.expiryDate != null && !compliant
                            ? 'Expired'
                            : null,
                        meta: meta,
                        onEdit: () => _showEditDialog(record),
                        onDelete: () => _deleteRecord(record),
                      );
                    }).toList(),
                  ),
      ),
    );
  }

  Widget _buildEmptyState(ThemeData theme) {
    return Center(
      child: EmptyStateView(
        icon: Icons.search_outlined,
        title: 'No traceability records',
        message: 'No records found for this date.',
        actionLabel: 'Add traceability record',
        onAction: _showRecordDialog,
      ),
    );
  }

  void _showRecordDialog() {
    _productController.clear();
    _batchController.clear();
    _supplierController.clear();
    _locationController.clear();
    _notesController.clear();
    _quantityController.clear();
    _allergenInfoController.clear();
    _destinationController.clear();
    _photoFile = null;
    _signatureFile = null;
    _signatureController.clear();
    _selectedExpiryDate = null;
    _selectedReceivedDate = null;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) {
          final theme = Theme.of(context);
          
          return Dialog(
            insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
            backgroundColor: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Add Traceability Record',
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: AppColors.darkGrey,
                    ),
                  ),
                  const SizedBox(height: 24),
                  
                  TextFormField(
                    controller: _productController,
                    decoration: InputDecoration(
                      labelText: 'Product Name*',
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
                  
                  TextFormField(
                    controller: _batchController,
                    decoration: InputDecoration(
                      labelText: 'Batch/Lot Number*',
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
                  
                  TextFormField(
                    controller: _supplierController,
                    decoration: InputDecoration(
                      labelText: 'Supplier*',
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

                  TextFormField(
                    controller: _quantityController,
                    decoration: const InputDecoration(
                      labelText: 'Quantity (Optional)',
                    ),
                  ),
                  const SizedBox(height: 16),
                  
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          _selectedExpiryDate == null 
                              ? 'No expiry date set'
                              : 'Expiry: ${DateFormat('dd/MM/yyyy').format(_selectedExpiryDate!)}',
                          style: theme.textTheme.bodyMedium,
                        ),
                      ),
                      TextButton(
                        onPressed: () async {
                          final date = await showDatePicker(
                            context: context,
                            initialDate: DateTime.now().add(const Duration(days: 365)),
                            firstDate: DateTime.now(),
                            lastDate: DateTime.now().add(const Duration(days: 365 * 5)),
                          );
                          if (date != null) {
                            setState(() => _selectedExpiryDate = date);
                          }
                        },
                        child: const Text('Set Expiry'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),

                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          _selectedReceivedDate == null
                              ? 'No received date set'
                              : 'Received: ${DateFormat('dd/MM/yyyy').format(_selectedReceivedDate!)}',
                          style: theme.textTheme.bodyMedium,
                        ),
                      ),
                      TextButton(
                        onPressed: () async {
                          final date = await showDatePicker(
                            context: context,
                            initialDate: DateTime.now(),
                            firstDate: DateTime.now().subtract(const Duration(days: 365 * 5)),
                            lastDate: DateTime.now(),
                          );
                          if (date != null) {
                            setState(() => _selectedReceivedDate = date);
                          }
                        },
                        child: const Text('Set Received'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),

                  TextFormField(
                    controller: _allergenInfoController,
                    decoration: const InputDecoration(
                      labelText: 'Allergen Info (Optional)',
                    ),
                    maxLines: 2,
                  ),
                  const SizedBox(height: 16),

                  TextFormField(
                    controller: _destinationController,
                    decoration: const InputDecoration(
                      labelText: 'Destination (Optional)',
                    ),
                  ),
                  const SizedBox(height: 16),
                  
                  TextFormField(
                    controller: _locationController,
                    decoration: InputDecoration(
                      labelText: 'Storage Location*',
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
                  
                  _buildPhotoSection(setState, theme),
                  const SizedBox(height: 16),
                  
                  _buildSignatureSection(setState, theme),
                  const SizedBox(height: 32),
                  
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
                          onPressed: _isSaving ? null : () async {
                            setState(() => _isSaving = true);
                            try {
                              if (_productController.text.isEmpty ||
                                  _batchController.text.isEmpty ||
                                  _supplierController.text.isEmpty ||
                                  _locationController.text.isEmpty) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('Please fill all required fields')),
                                );
                                return;
                              }
                              
                              final viewModel = Provider.of<TraceabilityViewModel>(context, listen: false);
                              final quantity = _quantityController.text.trim();
                              final allergenInfo = _allergenInfoController.text.trim();
                              final destination = _destinationController.text.trim();
                              final record = TraceabilityRecord(
                                id: DateTime.now().millisecondsSinceEpoch.toString(),
                                recordDate: _selectedDate,
                                productName: _productController.text,
                                batchNumber: _batchController.text,
                                supplier: _supplierController.text,
                                expiryDate: _selectedExpiryDate,
                                storageLocation: _locationController.text,
                                recordedBy: 'Current User',
                                notes: _notesController.text,
                                photoPath: _photoFile?.path,
                                signaturePath: _signatureFile?.path,
                                quantity: quantity.isEmpty ? null : quantity,
                                receivedDate: _selectedReceivedDate,
                                allergenInfo: allergenInfo.isEmpty ? null : allergenInfo,
                                destination: destination.isEmpty ? null : destination,
                              );
                              
                              await viewModel.addRecord(record);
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

  void _showEditDialog(TraceabilityRecord record) {
    _productController.text = record.productName;
    _batchController.text = record.batchNumber;
    _supplierController.text = record.supplier;
    _selectedExpiryDate = record.expiryDate;
    _locationController.text = record.storageLocation;
    _notesController.text = record.notes ?? '';
    _photoFile = record.photoPath != null ? File(record.photoPath!) : null;
    _signatureFile = record.signaturePath != null ? File(record.signaturePath!) : null;
    _signatureController.clear();

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) {
          final theme = Theme.of(context);
          
          return Dialog(
            insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
            backgroundColor: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Edit Traceability Record',
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: AppColors.darkGrey,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Recorded on: ${DateFormat('dd/MM/yyyy').format(record.recordDate)}',
                    style: theme.textTheme.bodySmall,
                  ),
                  const SizedBox(height: 16),
                  
                  TextFormField(
                    controller: _productController,
                    decoration: InputDecoration(
                      labelText: 'Product Name*',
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
                  
                  TextFormField(
                    controller: _batchController,
                    decoration: InputDecoration(
                      labelText: 'Batch/Lot Number*',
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
                  
                  TextFormField(
                    controller: _supplierController,
                    decoration: InputDecoration(
                      labelText: 'Supplier*',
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
                  
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          _selectedExpiryDate == null 
                              ? 'No expiry date set'
                              : 'Expiry: ${DateFormat('dd/MM/yyyy').format(_selectedExpiryDate!)}',
                          style: theme.textTheme.bodyMedium,
                        ),
                      ),
                      TextButton(
                        onPressed: () async {
                          final date = await showDatePicker(
                            context: context,
                            initialDate: _selectedExpiryDate ?? DateTime.now().add(const Duration(days: 365)),
                            firstDate: DateTime.now(),
                            lastDate: DateTime.now().add(const Duration(days: 365 * 5)),
                          );
                          if (date != null) {
                            setState(() => _selectedExpiryDate = date);
                          }
                        },
                        child: const Text('Change'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  
                  TextFormField(
                    controller: _locationController,
                    decoration: InputDecoration(
                      labelText: 'Storage Location*',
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
                  
                  _buildPhotoSection(setState, theme),
                  const SizedBox(height: 16),
                  
                  _buildSignatureSection(setState, theme),
                  const SizedBox(height: 32),
                  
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
                          onPressed: _isSaving ? null : () async {
                            setState(() => _isSaving = true);
                            try {
                              if (_productController.text.isEmpty ||
                                  _batchController.text.isEmpty ||
                                  _supplierController.text.isEmpty ||
                                  _locationController.text.isEmpty) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('Please fill all required fields')),
                                );
                                return;
                              }
                              
                              final viewModel = Provider.of<TraceabilityViewModel>(context, listen: false);
                              final updatedRecord = record.copyWith(
                                productName: _productController.text,
                                batchNumber: _batchController.text,
                                supplier: _supplierController.text,
                                expiryDate: _selectedExpiryDate,
                                storageLocation: _locationController.text,
                                notes: _notesController.text,
                                photoPath: _photoFile?.path,
                                signaturePath: _signatureFile?.path,
                              );
                              
                              await viewModel.updateRecord(updatedRecord);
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

  Widget _buildPhotoSection(void Function(void Function()) setState, ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Product Photo',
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
                setState(() => _photoFile = File(image.path));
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
            child: _photoFile != null
                ? Stack(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.file(
                          _photoFile!,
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
                          onPressed: () => setState(() => _photoFile = null),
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

  Widget _buildSignatureSection(void Function(void Function()) setState, ThemeData theme) {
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
      builder: (_) => Dialog(
        child: InteractiveViewer(
          child: Image.file(
            _signatureFile!,
            errorBuilder: (_, __, ___) => Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.broken_image, size: 40, color: Colors.grey),
                  Text(
                    'Failed to load signature',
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

  Future<void> _exportToCsv(TraceabilityViewModel viewModel) async {
    try {
      final csvContent = viewModel.recordsToCsv();
      final directory = await getApplicationDocumentsDirectory();
      final file = File('${directory.path}/traceability_export_${DateFormat('yyyyMMdd_HHmmss').format(DateTime.now())}.csv');
      await file.writeAsString(csvContent);
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Exported to ${file.path}'),
            action: SnackBarAction(
              label: 'Open',
              onPressed: () {},
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Export failed: $e')),
        );
      }
    }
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