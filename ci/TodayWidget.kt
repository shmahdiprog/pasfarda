package ir.mkstudio.pasfarda

import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.SharedPreferences
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetProvider
import org.json.JSONObject
import java.util.Calendar

class TodayWidget : HomeWidgetProvider() {
    override fun onUpdate(context: Context, manager: AppWidgetManager, ids: IntArray, data: SharedPreferences) {
        val c = Calendar.getInstance()
        val key = "${c.get(Calendar.YEAR)}-${c.get(Calendar.MONTH) + 1}-${c.get(Calendar.DAY_OF_MONTH)}"
        val text = JSONObject(data.getString("days", "{}") ?: "{}").optString(key)
        for (id in ids) {
            val views = RemoteViews(context.packageName, R.layout.today)
            views.setTextViewText(R.id.list, if (text.isEmpty()) "امروز برنامه‌ای نداری" else text)
            manager.updateAppWidget(id, views)
        }
    }
}
