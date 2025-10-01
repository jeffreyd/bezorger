import 'package:home_widget/home_widget.dart';
import '../models/package.dart';
import '../database/database_helper.dart';
import '../utils/shipping_company_colors.dart';
import '../utils/tracking_url_builder.dart';

class WidgetService {
  static Future<void> updateWidget() async {
    try {
      // Get all packages
      final packages = await DatabaseHelper.instance.readAll();

      // Clear old data first (clear up to 100 items)
      for (int i = 1; i <= 100; i++) {
        await HomeWidget.saveWidgetData<String>('package_$i', null);
        await HomeWidget.saveWidgetData<String>('days_$i', null);
        await HomeWidget.saveWidgetData<String>('color_$i', null);
        await HomeWidget.saveWidgetData<String>('text_color_$i', null);
        await HomeWidget.saveWidgetData<String>('tracking_url_$i', null);
      }

      // Update widget data for each package
      for (int i = 0; i < packages.length; i++) {
        final package = packages[i];
        final index = i + 1;

        // Get color for shipping company
        final color = ShippingCompanyColors.getColor(package.shippingCompany);
        final colorHex = '#${color.value.toRadixString(16).substring(2)}';

        // Get text color
        final textColor = ShippingCompanyColors.getTextColor(package.shippingCompany);
        final textColorHex = '#${textColor.value.toRadixString(16).substring(2)}';

        // Get tracking URL
        final trackingUrl = TrackingUrlBuilder.buildUrl(
          package.shippingCompany,
          package.trackingNumber,
        ) ?? '';

        await HomeWidget.saveWidgetData<String>('package_$index', package.label);
        await HomeWidget.saveWidgetData<String>('days_$index', '${package.expectedDaysUntilDelivery}');
        await HomeWidget.saveWidgetData<String>('color_$index', colorHex);
        await HomeWidget.saveWidgetData<String>('text_color_$index', textColorHex);
        await HomeWidget.saveWidgetData<String>('tracking_url_$index', trackingUrl);
      }

      // Trigger widget update
      await HomeWidget.updateWidget(
        androidName: 'BezorgerWidgetProvider',
      );
    } catch (e) {
      print('Error updating widget: $e');
    }
  }
}
