package org.jeffreyd.bezorger

import android.content.Context
import android.content.Intent
import android.graphics.Color
import android.net.Uri
import android.widget.RemoteViews
import android.widget.RemoteViewsService

class BezorgerWidgetService : RemoteViewsService() {
    override fun onGetViewFactory(intent: Intent): RemoteViewsFactory {
        return BezorgerRemoteViewsFactory(this.applicationContext)
    }
}

class BezorgerRemoteViewsFactory(private val context: Context) : RemoteViewsService.RemoteViewsFactory {
    private val prefs = context.getSharedPreferences("HomeWidgetPreferences", Context.MODE_PRIVATE)
    private data class PackageData(
        val label: String,
        val days: Int,
        val backgroundColor: String,
        val textColor: String,
        val trackingUrl: String
    )
    private var packages = mutableListOf<PackageData>()

    override fun onCreate() {
        loadPackages()
    }

    override fun onDataSetChanged() {
        loadPackages()
    }

    private fun loadPackages() {
        packages.clear()

        // Load all packages from SharedPreferences
        var index = 1
        while (true) {
            val label = prefs.getString("package_$index", null)
            val daysStr = prefs.getString("days_$index", null)
            val backgroundColor = prefs.getString("color_$index", null)
            val textColor = prefs.getString("text_color_$index", null)
            val trackingUrl = prefs.getString("tracking_url_$index", null)

            if (label != null && label.isNotEmpty() && daysStr != null) {
                packages.add(PackageData(
                    label = label,
                    days = daysStr.toIntOrNull() ?: 0,
                    backgroundColor = backgroundColor ?: "#8b4513",
                    textColor = textColor ?: "#FFFFFF",
                    trackingUrl = trackingUrl ?: ""
                ))
                index++
            } else {
                break
            }
        }
    }

    override fun onDestroy() {
        packages.clear()
    }

    override fun getCount(): Int = packages.size

    override fun getViewAt(position: Int): RemoteViews {
        val views = RemoteViews(context.packageName, R.layout.bezorger_widget_list_item)

        if (position < packages.size) {
            val pkg = packages[position]

            // Set package label text
            views.setTextViewText(R.id.widget_package_text, pkg.label)

            // Set label text color
            try {
                val textColor = Color.parseColor(pkg.textColor)
                views.setTextColor(R.id.widget_package_text, textColor)
            } catch (e: Exception) {
                views.setTextColor(R.id.widget_package_text, Color.WHITE)
            }

            // Set days number
            views.setTextViewText(R.id.widget_package_days, pkg.days.toString())

            // Set days number color based on value (green < 2, blue 2-5, red > 5)
            val daysColor = when {
                pkg.days < 2 -> Color.parseColor("#4CAF50") // Green
                pkg.days <= 5 -> Color.parseColor("#2196F3") // Blue
                else -> Color.parseColor("#F44336") // Red
            }
            views.setTextColor(R.id.widget_package_days, daysColor)

            // Set background color
            try {
                val bgColor = Color.parseColor(pkg.backgroundColor)
                views.setInt(R.id.widget_package_item, "setBackgroundColor", bgColor)
            } catch (e: Exception) {
                views.setInt(R.id.widget_package_item, "setBackgroundColor", Color.parseColor("#8b4513"))
            }

            // Set fill-in intent for clicking
            val fillInIntent = Intent()
            if (pkg.trackingUrl.isNotEmpty()) {
                fillInIntent.data = Uri.parse(pkg.trackingUrl)
            }
            views.setOnClickFillInIntent(R.id.widget_package_item, fillInIntent)
        }

        return views
    }

    override fun getLoadingView(): RemoteViews? = null

    override fun getViewTypeCount(): Int = 1

    override fun getItemId(position: Int): Long = position.toLong()

    override fun hasStableIds(): Boolean = true
}
