import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/package.dart';
import '../database/database_helper.dart';
import '../services/widget_service.dart';
import '../utils/shipping_company_colors.dart';
import '../utils/tracking_url_builder.dart';
import 'add_edit_package_screen.dart';

class PackageListScreen extends StatefulWidget {
  const PackageListScreen({super.key});

  @override
  State<PackageListScreen> createState() => _PackageListScreenState();
}

class _PackageListScreenState extends State<PackageListScreen> {
  List<Package> packages = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadPackages();
  }

  Future<void> _loadPackages() async {
    setState(() => isLoading = true);
    final loadedPackages = await DatabaseHelper.instance.readAll();
    setState(() {
      packages = loadedPackages;
      isLoading = false;
    });
    // Update widget after loading packages
    WidgetService.updateWidget();
  }

  Future<void> _deletePackage(int id) async {
    await DatabaseHelper.instance.delete(id);
    _loadPackages();
  }

  void _navigateToAddEdit({Package? package}) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AddEditPackageScreen(package: package),
      ),
    );

    if (result == true) {
      _loadPackages();
    }
  }

  void _showPackageMenu(BuildContext context, Package package) {
    final trackingUrl = TrackingUrlBuilder.buildUrl(
      package.shippingCompany,
      package.trackingNumber,
    );
    final canTrack = trackingUrl != null;

    showModalBottomSheet(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.edit),
              title: const Text('Edit'),
              onTap: () {
                Navigator.pop(context);
                _navigateToAddEdit(package: package);
              },
            ),
            if (canTrack)
              ListTile(
                leading: const Icon(Icons.open_in_browser),
                title: const Text('View in Browser'),
                onTap: () async {
                  Navigator.pop(context);
                  final uri = Uri.parse(trackingUrl);
                  if (await canLaunchUrl(uri)) {
                    await launchUrl(uri, mode: LaunchMode.externalApplication);
                  }
                },
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Bezorger'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : packages.isEmpty
              ? const Center(
                  child: Text(
                    'No packages yet.\nTap + to add one.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 18),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(8),
                  itemCount: packages.length,
                  itemBuilder: (context, index) {
                    final package = packages[index];
                    return PackageCard(
                      package: package,
                      onTap: () => _navigateToAddEdit(package: package),
                      onLongPress: () => _showPackageMenu(context, package),
                      onDelete: () => _deletePackage(package.id!),
                    );
                  },
                ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _navigateToAddEdit(),
        child: const Icon(Icons.add),
      ),
    );
  }
}

class PackageCard extends StatelessWidget {
  final Package package;
  final VoidCallback onTap;
  final VoidCallback onLongPress;
  final VoidCallback onDelete;

  const PackageCard({
    super.key,
    required this.package,
    required this.onTap,
    required this.onLongPress,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final color = ShippingCompanyColors.getColor(package.shippingCompany);
    final textColor = ShippingCompanyColors.getTextColor(package.shippingCompany);
    final dateStr = '${package.dateAdded.year}-${package.dateAdded.month.toString().padLeft(2, '0')}-${package.dateAdded.day.toString().padLeft(2, '0')}';

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
      color: color,
      child: InkWell(
        onTap: onTap,
        onLongPress: onLongPress,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      package.label,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: textColor,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      dateStr,
                      style: TextStyle(
                        fontSize: 14,
                        color: textColor.withOpacity(0.7),
                      ),
                    ),
                  ],
                ),
              ),
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: textColor == Colors.black ? Colors.white : Colors.black,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      '${package.expectedDaysUntilDelivery}',
                      style: TextStyle(
                        fontSize: 48,
                        fontWeight: FontWeight.bold,
                        color: package.expectedDaysUntilDelivery < 2
                            ? Colors.green
                            : package.expectedDaysUntilDelivery <= 5
                                ? Colors.blue
                                : Colors.red,
                        height: 1,
                      ),
                    ),
                  ),
                ],
              ),
              IconButton(
                icon: Icon(Icons.delete, color: textColor),
                onPressed: () {
                  showDialog(
                    context: context,
                    builder: (context) => AlertDialog(
                      title: const Text('Delete Package'),
                      content: Text('Delete "${package.label}"?'),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text('Cancel'),
                        ),
                        TextButton(
                          onPressed: () {
                            Navigator.pop(context);
                            onDelete();
                          },
                          child: const Text('Delete'),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
