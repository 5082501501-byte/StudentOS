import 'dart:io';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:file_picker/file_picker.dart'; 
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart'; // From Phase 1
import 'package:open_filex/open_filex.dart'; // From Phase 1

class FileManagerScreen extends StatefulWidget {
  const FileManagerScreen({super.key});

  @override
  State<FileManagerScreen> createState() => _FileManagerScreenState();
}

class _FileManagerScreenState extends State<FileManagerScreen> {
  List<FileSystemEntity> _files = [];
  bool _isLoading = true;
  
  // Phase 3: Track the selected file
  FileSystemEntity? _activeFile;

  @override
  void initState() {
    super.initState();
    _refreshFiles();
  }

  Future<void> _refreshFiles() async {
    setState(() => _isLoading = true);
    try {
      final directory = await getApplicationDocumentsDirectory();
      final dir = Directory(directory.path);

      setState(() {
        _files = dir.listSync().where((file) {
          return file.path.endsWith('.txt') || 
                 file.path.endsWith('.pdf') || 
                 file.path.endsWith('.py') ||
                 file.path.endsWith('.csv') ||
                 file.path.endsWith('.os');
        }).toList();
        _isLoading = false;
      });
    } catch (e) {
      debugPrint("Error reading files: $e");
      setState(() => _isLoading = false);
    }
  }

  Future<void> _importFromDesktop() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf', 'txt', 'py', 'csv'],
    );

    if (result != null) {
      File sourceFile = File(result.files.single.path!);
      final directory = await getApplicationDocumentsDirectory();
      String fileName = result.files.single.name;
      await sourceFile.copy('${directory.path}/$fileName');
      _refreshFiles();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Imported $fileName into Shell Storage")),
      );
    }
  }

  Future<void> _deleteFile(FileSystemEntity file) async {
    await file.delete();
    _refreshFiles();
  }

  IconData _getFileIcon(String fileName) {
    if (fileName.endsWith('.pdf')) return Icons.picture_as_pdf;
    if (fileName.endsWith('.py')) return Icons.code;
    if (fileName.endsWith('.csv')) return Icons.table_chart;
    if (fileName.endsWith('.txt')) return Icons.description;
    return Icons.insert_drive_file;
  }

  Color _getIconColor(String fileName) {
    if (fileName.endsWith('.pdf')) return Colors.redAccent;
    if (fileName.endsWith('.py')) return Colors.greenAccent;
    if (fileName.endsWith('.csv')) return Colors.blueAccent;
    return Colors.grey;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Phase 3: Hide AppBar when viewing a file to let the sub-widget handle UI
      appBar: _activeFile == null ? AppBar(
        title: const Text("StudentOS File Explorer"),
        actions: [
          IconButton(
            tooltip: "Import from Desktop",
            icon: const Icon(Icons.upload_file), 
            onPressed: _importFromDesktop
          ),
          IconButton(icon: const Icon(Icons.refresh), onPressed: _refreshFiles),
        ],
      ) : null,
      
      // Phase 3: Toggle logic
      body: _activeFile != null 
        ? FileViewerSubWidget(
            file: File(_activeFile!.path),
            onBack: () => setState(() => _activeFile = null),
          )
        : _buildFileList(),
    );
  }

  Widget _buildFileList() {
    if (_isLoading) return const Center(child: CircularProgressIndicator());
    if (_files.isEmpty) return const Center(child: Text("Shell storage is empty. Import files from desktop."));

    return ListView.builder(
      itemCount: _files.length,
      itemBuilder: (context, index) {
        final file = _files[index];
        final String fileName = file.path.split(Platform.pathSeparator).last;
        
        return ListTile(
          leading: Icon(_getFileIcon(fileName), color: _getIconColor(fileName)),
          title: Text(fileName, style: const TextStyle(fontWeight: FontWeight.bold)),
          subtitle: Text("Size: ${(file.statSync().size / 1024).toStringAsFixed(1)} KB"),
          onTap: () => setState(() => _activeFile = file), // Switch to Viewer
          trailing: IconButton(
            icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
            onPressed: () => _deleteFile(file),
          ),
        );
      },
    );
  }
}

// --- PHASE 2: THE VIEWER ENGINE ---
class FileViewerSubWidget extends StatefulWidget {
  final File file;
  final VoidCallback onBack;

  const FileViewerSubWidget({super.key, required this.file, required this.onBack});

  @override
  State<FileViewerSubWidget> createState() => _FileViewerSubWidgetState();
}

class _FileViewerSubWidgetState extends State<FileViewerSubWidget> {
  late TextEditingController _textController;
  bool _isEditing = false;
  late String _ext;

  @override
  void initState() {
    super.initState();
    _ext = widget.file.path.split('.').last.toLowerCase();
    _textController = TextEditingController();
    if (_isTextFile()) _loadText();
  }

  bool _isTextFile() => ['txt', 'py', 'log', 'os', 'csv'].contains(_ext);

  void _loadText() async {
    String content = await widget.file.readAsString();
    setState(() => _textController.text = content);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Navigation Bar for the Viewer
        Container(
          color: Colors.blueGrey[900],
          child: ListTile(
            leading: IconButton(
              icon: const Icon(Icons.arrow_back, color: Colors.white), 
              onPressed: widget.onBack
            ),
            title: Text(
              widget.file.path.split(Platform.pathSeparator).last, 
              style: const TextStyle(color: Colors.white, fontSize: 14)
            ),
            trailing: _isTextFile() ? IconButton(
              icon: Icon(_isEditing ? Icons.save : Icons.edit, color: Colors.cyanAccent),
              onPressed: () async {
                if (_isEditing) {
                  await widget.file.writeAsString(_textController.text);
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("Changes Saved"))
                    );
                  }
                }
                setState(() => _isEditing = !_isEditing);
              },
            ) : null,
          ),
        ),
        Expanded(child: _buildViewer()),
      ],
    );
  }

  Widget _buildViewer() {
    if (_ext == 'pdf') {
      return SfPdfViewer.file(widget.file);
    } else if (_isTextFile()) {
      return Padding(
        padding: const EdgeInsets.all(12.0),
        child: TextField(
          controller: _textController,
          maxLines: null,
          readOnly: !_isEditing,
          style: const TextStyle(fontFamily: 'Courier', fontSize: 13, color: Colors.white),
          decoration: const InputDecoration(border: InputBorder.none),
        ),
      );
    } else {
      // Logic for Excel/Word files
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.description, size: 80, color: Colors.blueGrey),
            const SizedBox(height: 20),
            const Text("This file type requires an external application."),
            const SizedBox(height: 10),
            ElevatedButton(
              onPressed: () => OpenFilex.open(widget.file.path),
              child: const Text("OPEN IN WINDOWS"),
            )
          ],
        ),
      );
    }
  }
}