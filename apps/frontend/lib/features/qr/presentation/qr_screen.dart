import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../auth/auth_controller.dart';
import '../../employees/models/employee.dart';
import '../qr_service.dart';

class QrScreen extends StatefulWidget {
  final AuthController authController;

  const QrScreen({
    super.key,
    required this.authController,
  });

  @override
  State<QrScreen> createState() => _QrScreenState();
}

class _QrScreenState extends State<QrScreen> {
  late final QrService _service;
  final _tokenController = TextEditingController();
  List<Employee> _employees = const [];
  Employee? _selectedEmployee;
  String? _qrImage;
  Map<String, dynamic>? _scanResult;
  bool _loadingEmployees = true;
  bool _busy = false;
  bool _cameraHandled = false;
  String? _error;
  MobileScannerController? _scannerController;

  @override
  void initState() {
    super.initState();
    _service = QrService(widget.authController.apiClient);
    if (!kIsWeb &&
        defaultTargetPlatform == TargetPlatform.android) {
      _scannerController = MobileScannerController();
    }
    _loadEmployees();
  }

  @override
  void dispose() {
    _tokenController.dispose();
    _scannerController?.dispose();
    super.dispose();
  }

  bool get _canManage {
    final user = widget.authController.currentUser;
    return user != null && (user.isAdmin || user.isInventoryManager);
  }

  Future<void> _loadEmployees() async {
    try {
      final employees = await _service.employees();
      if (!mounted) return;
      setState(() {
        _employees = employees;
        _selectedEmployee =
            employees.isNotEmpty ? employees.first : null;
        _loadingEmployees = false;
      });
    } on DioException catch (error) {
      if (!mounted) return;
      final data = error.response?.data;
      setState(() {
        _error = data is Map && data['message'] is String
            ? data['message'] as String
            : 'Unable to load employees.';
        _loadingEmployees = false;
      });
    }
  }

  Future<void> _generateQr() async {
    final employee = _selectedEmployee;
    if (employee == null) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final qrImage = await _service.generate(employee.id);
      if (!mounted) return;
      setState(() {
        _qrImage = qrImage;
        _busy = false;
      });
    } on DioException catch (error) {
      if (!mounted) return;
      final data = error.response?.data;
      setState(() {
        _error = data is Map && data['message'] is String
            ? data['message'] as String
            : 'Unable to generate QR code.';
        _busy = false;
      });
    }
  }

  Future<void> _loadQr() async {
    final employee = _selectedEmployee;
    if (employee == null) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final qrImage = await _service.getExisting(employee.id);
      if (!mounted) return;
      setState(() {
        _qrImage = qrImage;
        _busy = false;
      });
    } on DioException catch (error) {
      if (!mounted) return;
      final data = error.response?.data;
      setState(() {
        _error = data is Map && data['message'] is String
            ? data['message'] as String
            : 'Unable to load QR code.';
        _busy = false;
      });
    }
  }

  Future<void> _scanToken(String token) async {
    if (token.trim().isEmpty || _busy) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final result = await _service.scan(token);
      if (!mounted) return;
      setState(() {
        _scanResult = result;
        _busy = false;
      });
    } on DioException catch (error) {
      if (!mounted) return;
      final data = error.response?.data;
      setState(() {
        _error = data is Map && data['message'] is String
            ? data['message'] as String
            : 'Unable to scan QR code.';
        _busy = false;
      });
    }
  }

  void _onBarcode(BarcodeCapture capture) {
    if (_cameraHandled || capture.barcodes.isEmpty) return;
    final token = capture.barcodes.first.rawValue;
    if (token == null || token.isEmpty) return;
    _cameraHandled = true;
    _tokenController.text = token;
    _scanToken(token);
  }

  @override
  Widget build(BuildContext context) {
    final isAndroid = !kIsWeb &&
        defaultTargetPlatform == TargetPlatform.android;

    return ListView(
      padding: const EdgeInsets.all(28),
      children: [
        Text(
          'Employee QR',
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
        ),
        const SizedBox(height: 18),
        if (_error != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: AppCard(
              child: Text(
                _error!,
                style: const TextStyle(color: AppColors.danger),
              ),
            ),
          ),
        LayoutBuilder(
          builder: (context, constraints) {
            final wide = constraints.maxWidth >= 1000;
            final generation = _canManage
                ? _QrGenerationPanel(
                    loading: _loadingEmployees,
                    employees: _employees,
                    selectedEmployee: _selectedEmployee,
                    qrImage: _qrImage,
                    busy: _busy,
                    onEmployeeChanged: (employee) {
                      setState(() {
                        _selectedEmployee = employee;
                        _qrImage = null;
                      });
                    },
                    onGenerate: _generateQr,
                    onLoad: _loadQr,
                  )
                : null;
            final scanning = _QrScanPanel(
              isAndroid: isAndroid,
              controller: _scannerController,
              tokenController: _tokenController,
              busy: _busy,
              scanResult: _scanResult,
              onTokenSubmit: _scanToken,
              onBarcode: _onBarcode,
              onResetCamera: () {
                setState(() {
                  _cameraHandled = false;
                  _scanResult = null;
                });
              },
            );

            if (wide) {
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (generation != null)
                    Expanded(child: generation),
                  if (generation != null) const SizedBox(width: 16),
                  Expanded(child: scanning),
                ],
              );
            }

            return Column(
              children: [
                if (generation != null) ...[
                  generation,
                  const SizedBox(height: 16),
                ],
                scanning,
              ],
            );
          },
        ),
      ],
    );
  }
}

class _QrGenerationPanel extends StatelessWidget {
  final bool loading;
  final List<Employee> employees;
  final Employee? selectedEmployee;
  final String? qrImage;
  final bool busy;
  final ValueChanged<Employee?> onEmployeeChanged;
  final VoidCallback onGenerate;
  final VoidCallback onLoad;

  const _QrGenerationPanel({
    required this.loading,
    required this.employees,
    required this.selectedEmployee,
    required this.qrImage,
    required this.busy,
    required this.onEmployeeChanged,
    required this.onGenerate,
    required this.onLoad,
  });

  @override
  Widget build(BuildContext context) {
    Uint8List? imageBytes;
    if (qrImage != null) {
      final comma = qrImage!.indexOf(',');
      final encoded =
          comma >= 0 ? qrImage!.substring(comma + 1) : qrImage!;
      imageBytes = base64Decode(encoded);
    }

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Generate QR',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
          ),
          const SizedBox(height: 14),
          if (loading)
            const Center(child: CircularProgressIndicator())
          else if (employees.isEmpty)
            const Text('No employees are available.')
          else
            DropdownButtonFormField<Employee>(
              initialValue: selectedEmployee,
              decoration: const InputDecoration(labelText: 'Employee'),
              items: [
                for (final employee in employees)
                  DropdownMenuItem(
                    value: employee,
                    child: Text(
                      '${employee.name} (${employee.employeeCode})',
                    ),
                  ),
              ],
              onChanged: onEmployeeChanged,
            ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  onPressed: busy ? null : onGenerate,
                  icon: const Icon(Icons.qr_code),
                  label: const Text('Generate'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: busy ? null : onLoad,
                  icon: const Icon(Icons.refresh),
                  label: const Text('Load existing'),
                ),
              ),
            ],
          ),
          if (imageBytes != null) ...[
            const SizedBox(height: 18),
            Center(
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Image.memory(
                  imageBytes,
                  width: 240,
                  height: 240,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _QrScanPanel extends StatelessWidget {
  final bool isAndroid;
  final MobileScannerController? controller;
  final TextEditingController tokenController;
  final bool busy;
  final Map<String, dynamic>? scanResult;
  final ValueChanged<String> onTokenSubmit;
  final ValueChanged<BarcodeCapture> onBarcode;
  final VoidCallback onResetCamera;

  const _QrScanPanel({
    required this.isAndroid,
    required this.controller,
    required this.tokenController,
    required this.busy,
    required this.scanResult,
    required this.onTokenSubmit,
    required this.onBarcode,
    required this.onResetCamera,
  });

  @override
  Widget build(BuildContext context) {
    final employee = scanResult?['employee'];
    final employeeData = employee is Map
        ? Map<String, dynamic>.from(employee)
        : const <String, dynamic>{};
    final currentInventory = scanResult?['currentInventory'];
    final currentItems = currentInventory is List
        ? currentInventory.whereType<Map>().toList()
        : const <Map>[];

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Scan employee QR',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
          ),
          const SizedBox(height: 14),
          if (isAndroid && controller != null)
            SizedBox(
              height: 300,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: MobileScanner(
                  controller: controller,
                  onDetect: onBarcode,
                ),
              ),
            )
          else
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color:
                    Theme.of(context).colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Column(
                children: [
                  Icon(Icons.desktop_windows_outlined, size: 40),
                  SizedBox(height: 8),
                  Text(
                    'Camera scanning is not assumed on Windows.',
                    textAlign: TextAlign.center,
                  ),
                  Text(
                    'Enter the QR token manually below.',
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          const SizedBox(height: 12),
          AppTextField(
            label: 'QR token',
            hint: '64-character employee QR token',
            controller: tokenController,
            enabled: !busy,
            onFieldSubmitted: onTokenSubmit,
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  onPressed: busy
                      ? null
                      : () => onTokenSubmit(tokenController.text),
                  icon: const Icon(Icons.qr_code_scanner),
                  label: const Text('Identify employee'),
                ),
              ),
              if (isAndroid) ...[
                const SizedBox(width: 8),
                IconButton(
                  tooltip: 'Reset camera result',
                  onPressed: onResetCamera,
                  icon: const Icon(Icons.refresh),
                ),
              ],
            ],
          ),
          if (scanResult != null) ...[
            const SizedBox(height: 18),
            const Divider(),
            const SizedBox(height: 12),
            Text(
              employeeData['name']?.toString() ?? 'Employee',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
            Text(
              'Employee ID: ${employeeData['employeeCode']?.toString() ?? '-'}',
            ),
            const SizedBox(height: 12),
            Text(
              'Assigned inventory',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            if (currentItems.isEmpty)
              const Text('No inventory is currently assigned.')
            else
              for (final assignment in currentItems)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.inventory_2_outlined),
                  title: Text(
                    assignment['item'] is Map
                        ? Map<String, dynamic>.from(
                            assignment['item'] as Map,
                          )['name']?.toString() ??
                            'Inventory item'
                        : 'Inventory item',
                  ),
                ),
          ],
        ],
      ),
    );
  }
}
