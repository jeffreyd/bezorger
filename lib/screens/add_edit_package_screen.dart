import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/package.dart';
import '../database/database_helper.dart';
import '../utils/tracking_number_detector.dart';

class AddEditPackageScreen extends StatefulWidget {
  final Package? package;

  const AddEditPackageScreen({super.key, this.package});

  @override
  State<AddEditPackageScreen> createState() => _AddEditPackageScreenState();
}

class _AddEditPackageScreenState extends State<AddEditPackageScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _labelController;
  late TextEditingController _trackingNumberController;
  late TextEditingController _customShipperController;
  late TextEditingController _daysController;

  final List<String> _shippingCompanies = [
    'UPS',
    'FedEx',
    'USPS',
    'DHL',
    'Amazon',
    'OnTrac',
    'Other',
  ];

  String? _selectedShipper;
  bool _showCustomShipper = false;
  bool _shipperManuallySelected = false;

  @override
  void initState() {
    super.initState();
    _labelController = TextEditingController(text: widget.package?.label ?? '');
    _trackingNumberController = TextEditingController(
      text: widget.package?.trackingNumber ?? '',
    );
    _customShipperController = TextEditingController();
    _daysController = TextEditingController(
      text: widget.package?.expectedDaysUntilDelivery.toString() ?? '',
    );

    _trackingNumberController.addListener(_onTrackingNumberChanged);

    if (widget.package != null) {
      final company = widget.package!.shippingCompany;
      if (_shippingCompanies.contains(company)) {
        _selectedShipper = company;
        _showCustomShipper = company == 'Other';
        if (_showCustomShipper) {
          _customShipperController.text = company;
        }
      } else {
        _selectedShipper = 'Other';
        _showCustomShipper = true;
        _customShipperController.text = company;
      }
      _shipperManuallySelected = true; // Editing existing package, consider it manually set
    }
  }

  void _onTrackingNumberChanged() {
    // Only auto-detect if shipper hasn't been manually selected
    if (!_shipperManuallySelected && _trackingNumberController.text.isNotEmpty) {
      final detected = TrackingNumberDetector.detectShipper(_trackingNumberController.text);
      if (detected != null && detected != _selectedShipper) {
        setState(() {
          _selectedShipper = detected;
          _showCustomShipper = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _labelController.dispose();
    _trackingNumberController.dispose();
    _customShipperController.dispose();
    _daysController.dispose();
    super.dispose();
  }

  Future<void> _savePackage() async {
    if (_formKey.currentState!.validate()) {
      String shippingCompany = _selectedShipper ?? '';
      if (_showCustomShipper && _customShipperController.text.isNotEmpty) {
        shippingCompany = _customShipperController.text;
      }

      final package = Package(
        id: widget.package?.id,
        label: _labelController.text,
        shippingCompany: shippingCompany,
        trackingNumber: _trackingNumberController.text,
        dateAdded: widget.package?.dateAdded ?? DateTime.now(),
        expectedDaysUntilDelivery: int.parse(_daysController.text),
      );

      if (widget.package == null) {
        await DatabaseHelper.instance.create(package);
      } else {
        await DatabaseHelper.instance.update(package);
      }

      if (mounted) {
        Navigator.pop(context, true);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.package != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Package' : 'Add Package'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _labelController,
              decoration: const InputDecoration(
                labelText: 'Package Label',
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter a label';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _trackingNumberController,
              decoration: const InputDecoration(
                labelText: 'Tracking Number',
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter a tracking number';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: _selectedShipper,
              decoration: const InputDecoration(
                labelText: 'Shipping Company',
                border: OutlineInputBorder(),
              ),
              items: _shippingCompanies.map((company) {
                return DropdownMenuItem(
                  value: company,
                  child: Text(company),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  _selectedShipper = value;
                  _showCustomShipper = value == 'Other';
                  _shipperManuallySelected = true;
                });
              },
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please select a shipping company';
                }
                return null;
              },
            ),
            if (_showCustomShipper) ...[
              const SizedBox(height: 16),
              TextFormField(
                controller: _customShipperController,
                decoration: const InputDecoration(
                  labelText: 'Custom Shipping Company',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (_showCustomShipper && (value == null || value.isEmpty)) {
                    return 'Please enter a shipping company name';
                  }
                  return null;
                },
              ),
            ],
            const SizedBox(height: 16),
            TextFormField(
              controller: _daysController,
              decoration: const InputDecoration(
                labelText: 'Expected Days Until Delivery',
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter expected days';
                }
                final days = int.tryParse(value);
                if (days == null || days < 0) {
                  return 'Please enter a valid number';
                }
                return null;
              },
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _savePackage,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              child: Text(isEditing ? 'Update Package' : 'Add Package'),
            ),
          ],
        ),
      ),
    );
  }
}
