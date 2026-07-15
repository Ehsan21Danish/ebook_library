import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/ebook_provider.dart';

class UploadScreen extends StatefulWidget {
  const UploadScreen({super.key});

  @override
  State<UploadScreen> createState() => _UploadScreenState();
}

class _UploadScreenState extends State<UploadScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _authorController = TextEditingController();
  File? _pickedFile;
  String? _pickedFileName;
  String? _fileError;

  static const _maxSizeBytes = 100 * 1024 * 1024; // keep in sync with backend MAX_FILE_SIZE

  @override
  void dispose() {
    _titleController.dispose();
    _authorController.dispose();
    super.dispose();
  }

  Future<void> _pickFile() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf', 'epub'],
    );
    if (result == null || result.files.single.path == null) return;

    final path = result.files.single.path!;
    final size = result.files.single.size;

    setState(() {
      _fileError = size > _maxSizeBytes ? 'File is too large (max 100MB)' : null;
      _pickedFile = _fileError == null ? File(path) : null;
      _pickedFileName = result.files.single.name;

      if (_titleController.text.isEmpty && _fileError == null) {
        // Pre-fill a reasonable title guess from the filename.
        final base = _pickedFileName!.replaceAll(RegExp(r'\.(pdf|epub)$', caseSensitive: false), '');
        _titleController.text = base.replaceAll('_', ' ').replaceAll('-', ' ');
      }
    });
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_pickedFile == null) {
      setState(() => _fileError = 'Please choose a PDF or EPUB file');
      return;
    }

    final provider = context.read<EbookProvider>();
    final success = await provider.upload(
      title: _titleController.text.trim(),
      author: _authorController.text.trim().isEmpty ? null : _authorController.text.trim(),
      file: _pickedFile!,
    );

    if (!mounted) return;
    if (success) {
      Navigator.of(context).pop(true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(provider.uploadError ?? 'Upload failed')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isUploading = context.watch<EbookProvider>().isUploading;

    return Scaffold(
      appBar: AppBar(title: const Text('Upload an ebook')),
      body: AbsorbPointer(
        absorbing: isUploading,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: ListView(
              children: [
                InkWell(
                  onTap: _pickFile,
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: _fileError != null ? Colors.red : Colors.grey.shade400,
                      ),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.insert_drive_file_outlined, size: 32),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            _pickedFileName ?? 'Tap to choose a PDF or EPUB file',
                            style: TextStyle(
                              color: _pickedFileName == null ? Colors.grey.shade600 : null,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                if (_fileError != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 6, left: 4),
                    child: Text(_fileError!, style: const TextStyle(color: Colors.red, fontSize: 12)),
                  ),
                const SizedBox(height: 20),
                TextFormField(
                  controller: _titleController,
                  decoration: const InputDecoration(labelText: 'Title *', border: OutlineInputBorder()),
                  validator: (v) => (v == null || v.trim().isEmpty) ? 'Title is required' : null,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _authorController,
                  decoration: const InputDecoration(
                    labelText: 'Author (optional)',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 28),
                FilledButton.icon(
                  onPressed: isUploading ? null : _submit,
                  icon: isUploading
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                        )
                      : const Icon(Icons.cloud_upload_outlined),
                  label: Text(isUploading ? 'Uploading…' : 'Upload'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
