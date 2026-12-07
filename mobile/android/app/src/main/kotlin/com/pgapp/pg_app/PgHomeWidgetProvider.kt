package com.pgapp.pg_app

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.Intent
import android.content.SharedPreferences
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetProvider

class PgHomeWidgetProvider : HomeWidgetProvider() {
    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: SharedPreferences
    ) {
        appWidgetIds.forEach { widgetId ->
            val views = RemoteViews(context.packageName, R.layout.pg_home_widget).apply {
                val quote = widgetData.getString("quote_text", "Success is the sum of small efforts.")
                val pgName = widgetData.getString("latest_pg_name", "Explore PGs near you")
                val pgInfo = widgetData.getString("latest_pg_info", "Tap to open PG Finder")

                setTextViewText(R.id.widget_quote, quote)
                setTextViewText(R.id.widget_pg_name, pgName)
                setTextViewText(R.id.widget_pg_info, pgInfo)

                val launchIntent = context.packageManager.getLaunchIntentForPackage(context.packageName)
                if (launchIntent != null) {
                    val pendingIntent = PendingIntent.getActivity(
                        context,
                        0,
                        launchIntent,
                        PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
                    )
                    setOnClickPendingIntent(R.id.widget_root, pendingIntent)
                }
            }
            appWidgetManager.updateAppWidget(widgetId, views)
        }
    }
}
