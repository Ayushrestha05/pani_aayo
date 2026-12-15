package org.brainoutofbounds.pani_aayo

import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.SharedPreferences
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetLaunchIntent
import es.antonborri.home_widget.HomeWidgetProvider

class PaniAayoWidgetProvider : HomeWidgetProvider() {
    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: SharedPreferences,
    ) {
        appWidgetIds.forEach { widgetId ->
            val views = RemoteViews(context.packageName, R.layout.pani_aayo_widget).apply {
                val area = widgetData.getString("widget_area", null)
                setTextViewText(
                    R.id.widget_area,
                    if (area.isNullOrEmpty()) "Pani Aayo!" else area,
                )
                val branch = widgetData.getString("widget_branch", null)
                val date = widgetData.getString("widget_date", null)
                setTextViewText(
                    R.id.widget_date,
                    listOfNotNull(branch, date).filter { it.isNotEmpty() }.joinToString(" · "),
                )
                setTextViewText(
                    R.id.widget_time,
                    widgetData.getString("widget_time", null) ?: "",
                )
                val countdown = widgetData.getString("widget_countdown", null)
                setTextViewText(
                    R.id.widget_countdown,
                    if (countdown.isNullOrEmpty()) "Next water" else countdown,
                )
                val updatedAt = widgetData.getString("widget_updated_at", null)
                setTextViewText(
                    R.id.widget_updated,
                    if (updatedAt.isNullOrEmpty()) "" else "Updated $updatedAt",
                )
                val pendingIntent =
                    HomeWidgetLaunchIntent.getActivity(context, MainActivity::class.java)
                setOnClickPendingIntent(R.id.widget_root, pendingIntent)
            }
            appWidgetManager.updateAppWidget(widgetId, views)
        }
    }
}