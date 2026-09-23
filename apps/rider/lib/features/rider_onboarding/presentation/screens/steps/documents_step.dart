import 'set_password_step.dart';
import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../../core/network/api_error_localizer.dart';
import '../../providers/rider_onboarding_provider.dart';

class DocumentRequirement {
  final String id;
  final String title;
  final String description;
  final bool required;

  DocumentRequirement(this.id, this.title, this.description, {this.required = true});
}

class DocumentsStep extends ConsumerStatefulWidget {
  const DocumentsStep({super.key, required this.vehicleType});
  
  
  final String vehicleType;

  @override
  ConsumerState<DocumentsStep> createState() => _DocumentsStepState();
}

class _DocumentsStepState extends ConsumerState<DocumentsStep> {
  final Map<String, bool> _uploadedDocs = {};
  
  List<DocumentRequirement> get _requirements {
    final list = [
      DocumentRequirement('PROFILE_PHOTO', 'Personal Photo', 'A clear photo of your face'),
      DocumentRequirement('NATIONAL_ID_FRONT', 'ID Card - Front', 'Front side of your valid ID'),
      DocumentRequirement('NATIONAL_ID_BACK', 'ID Card - Back', 'Back side of your valid ID'),
      DocumentRequirement('LICENSE_FRONT', 'Driver\'s License - Front', 'Front of your valid driver\'s license'),
      DocumentRequirement('LICENSE_BACK', 'Driver\'s License - Back', 'Back of your valid driver\'s license'),
    ];
    
    if (widget.vehicleType != 'BICYCLE') {
      list.add(DocumentRequirement('VEHICLE_REGISTRATION', 'Vehicle Registration', 'Official registration document'));
      list.add(DocumentRequirement('INSURANCE', 'Vehicle Insurance', 'Valid insurance document', required: false));
    }
    
    return list;
  }

  Future<void> _pickAndUpload(String docId) async {
    final DocumentAction? source = await showAmansiDocumentActionSheet(context);

    if (source == null) return;

    String? filePath;

    if (source == DocumentAction.pdf) {
      FilePickerResult? result = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf'],
      );
      if (result != null) {
        filePath = result.files.single.path;
      }
    } else {
      final ImagePicker picker = ImagePicker();
      final XFile? image = await picker.pickImage(
        source: source == DocumentAction.camera ? ImageSource.camera : ImageSource.gallery,
      );
      if (image != null) {
        filePath = image.path;
      }
    }

    if (filePath != null) {
      try {
        await ref.read(riderOnboardingProvider.notifier).uploadDocument(docId, filePath);
        setState(() {
          _uploadedDocs[docId] = true;
        });
      } catch (e) {
        if (mounted) {
           ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Failed to upload document')));
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(riderOnboardingProvider);
    
    bool allRequiredUploaded = true;
    for (var req in _requirements) {
      if (req.required && _uploadedDocs[req.id] != true) {
        allRequiredUploaded = false;
        break;
      }
    }

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 24.0),
                children: [
                  const SizedBox(height: 12),
                  const Text(
                    'Upload Documents',
                    style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w400,
                      color: Colors.black,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Please provide clear photos of the following documents.',
                    style: TextStyle(color: AmansiColors.textMuted),
                  ),
                  const SizedBox(height: 32),
                  
                  if (authState.error != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 16.0),
                      child: Text(
                        localizeApiError(context, authState.error!),
                        style: const TextStyle(color: Colors.red),
                      ),
                    ),

                  ..._requirements.map((req) => _buildDocCard(req)),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(24.0),
              child: SizedBox(
                width: double.infinity,
                child: AmansiButton(
                  label: 'Continue',
                  loading: authState.isLoading,
                  onPressed: allRequiredUploaded ? 
          () {
            Navigator.of(context).pushReplacement(
              MaterialPageRoute(
                builder: (_) => const SetPasswordStep(),
              ),
            );
          }
 : null,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDocCard(DocumentRequirement req) {
    final isUploaded = _uploadedDocs[req.id] == true;
    final isUploading = ref.watch(riderOnboardingProvider).isLoading && 
                       ref.watch(riderOnboardingProvider).successEvent?.contains(req.id) == true;
    
    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: isUploaded ? AmansiColors.primary : Colors.grey.shade300),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        title: Text(req.title, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text(req.description, style: const TextStyle(fontSize: 12)),
        trailing: isUploading 
            ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2))
            : isUploaded 
                ? const Icon(Icons.check_circle, color: AmansiColors.primary)
                : const Icon(Icons.upload_file, color: Colors.grey),
        onTap: isUploading ? null : () => _pickAndUpload(req.id),
      ),
    );
  }
}
