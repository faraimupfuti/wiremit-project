import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:wm_ui/wm_ui.dart';
import '../../core/security/document_vault.dart';
import 'liveness_screen.dart';

class DocumentScreen extends StatefulWidget {
  const DocumentScreen({super.key});

  @override
  State<DocumentScreen> createState() => _DocumentScreenState();
}

class _DocumentScreenState extends State<DocumentScreen> {
  static const _maxFileSize = 5 * 1024 * 1024;
  final DocumentVault _vault = DocumentVault();
  final ImagePicker _imagePicker = ImagePicker();
  String _documentType = 'Passport';
  String? _fileName;
  String? _encryptedFilePath;
  bool _isSaving = false;

  @override
  void dispose() {
    // The encrypted file is temporary; leaving this screen abandons the attempt.
    _vault.deleteTemporaryFile(_encryptedFilePath);
    super.dispose();
  }

  Future<void> _pickDocument() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['jpg', 'jpeg', 'png', 'pdf'],
      withData: true,
    );
    if (!mounted || result == null) return;

    final file = result.files.single;
    if (file.size > _maxFileSize) {
      _showMessage('Please choose a file smaller than 5 MB.');
      return;
    }
    final bytes = file.bytes;
    if (bytes == null || bytes.isEmpty) {
      _showMessage('The selected file could not be read. Please try another file.');
      return;
    }
    await _saveEncryptedDocument(file.name, bytes);
  }

  Future<void> _captureDocument() async {
    // Explain why the permission is needed before asking the operating system.
    final shouldContinue = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Use your camera'),
        content: const Text('We use the camera to photograph your identity document. The image is encrypted before it is saved temporarily on this device.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: const Text('Not now')),
          FilledButton(onPressed: () => Navigator.pop(dialogContext, true), child: const Text('Continue')),
        ],
      ),
    );
    if (shouldContinue != true || !mounted) return;

    var permission = await Permission.camera.status;
    if (!permission.isGranted) permission = await Permission.camera.request();
    if (!mounted) return;

    if (permission.isPermanentlyDenied || permission.isRestricted) {
      final openSettings = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const Text('Camera permission needed'),
          content: const Text('Camera access is disabled for Wiremit. You can enable it in your device settings or upload a document instead.'),
          actions: [
            TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: const Text('Use upload')),
            FilledButton(onPressed: () => Navigator.pop(dialogContext, true), child: const Text('Open settings')),
          ],
        ),
      );
      if (openSettings == true) await openAppSettings();
      return;
    }
    if (!permission.isGranted) {
      _showMessage('Camera permission was not granted. You can upload a document instead.');
      return;
    }

    try {
      final photo = await _imagePicker.pickImage(source: ImageSource.camera, imageQuality: 90);
      if (photo == null || !mounted) return;
      final bytes = await photo.readAsBytes();
      if (bytes.length > _maxFileSize) {
        _showMessage('The photo is larger than 5 MB. Please retake it at a lower resolution.');
        return;
      }
      await _saveEncryptedDocument('document_photo.jpg', bytes);
    } catch (_) {
      if (mounted) _showMessage('The camera could not be opened. Try uploading a document instead.');
    }
  }

  Future<void> _saveEncryptedDocument(String name, List<int> bytes) async {
    setState(() => _isSaving = true);
    try {
      final encryptedPath = await _vault.encryptToTemporaryFile(bytes);
      if (!mounted) {
        await _vault.deleteTemporaryFile(encryptedPath);
        return;
      }
      await _vault.deleteTemporaryFile(_encryptedFilePath);
      setState(() {
        _fileName = name;
        _encryptedFilePath = encryptedPath;
      });
    } catch (_) {
      if (mounted) _showMessage('We could not secure this document. Please try again.');
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Verify identity')),
        body: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const WmStepIndicator(currentStep: 1),
            const SizedBox(height: 24),
            Text('Choose your document', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 14),
            SegmentedButton<String>(
              segments: const [
                ButtonSegment(value: 'Passport', label: Text('Passport')),
                ButtonSegment(value: 'National ID', label: Text('National ID')),
                ButtonSegment(value: 'Licence', label: Text('Licence')),
              ],
              selected: {_documentType},
              onSelectionChanged: (values) => setState(() => _documentType = values.first),
            ),
            const SizedBox(height: 22),
            WmCameraFrame(label: _fileName ?? 'Document preview'),
            const SizedBox(height: 12),
            Text(_fileName == null ? 'No document selected' : 'Selected: $_fileName', textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodyMedium),
            const SizedBox(height: 18),
            const Text('Capture tips', style: TextStyle(fontWeight: FontWeight.w700)),
            const Text('• Use a well-lit area.\n• Place the document on a flat surface.\n• Keep all four corners visible and make sure the text is clear.'),
            const SizedBox(height: 18),
            OutlinedButton.icon(onPressed: _isSaving ? null : _captureDocument, icon: const Icon(Icons.camera_alt_outlined), label: const Text('Take a photo')),
            OutlinedButton.icon(onPressed: _isSaving ? null : _pickDocument, icon: const Icon(Icons.upload_file), label: const Text('Upload JPG, PNG or PDF')),
            if (_isSaving) const Padding(padding: EdgeInsets.all(12), child: Center(child: CircularProgressIndicator())),
            const SizedBox(height: 10),
            WmPrimaryButton(
              label: 'Continue to selfie check',
              onPressed: _fileName == null || _isSaving
                  ? null
                  : () => Navigator.push(context, MaterialPageRoute(builder: (_) => LivenessScreen(documentType: _documentType, fileName: _fileName!, encryptedFilePath: _encryptedFilePath))),
            ),
            const SizedBox(height: 10),
            const Text('Demo note: use sample documents only. The selected file is encrypted for temporary local storage; no document is sent to a server.', textAlign: TextAlign.center, style: TextStyle(fontSize: 12)),
          ],
        ),
      );
}
