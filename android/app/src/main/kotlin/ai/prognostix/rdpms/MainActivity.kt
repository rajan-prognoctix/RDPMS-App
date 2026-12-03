package ai.prognostix.rdpms

import android.app.NotificationChannel
import android.app.NotificationManager
import android.os.Build
import android.os.Bundle
import io.flutter.embedding.android.FlutterActivity

class MainActivity : FlutterActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        createAlertChannel()
    }

    /**
     * High-importance channel for alert pushes (Annex D §1), so background
     * pushes pop up as heads-up notifications. The id must match
     * `default_notification_channel_id` in AndroidManifest.xml.
     */
    private fun createAlertChannel() {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) return
        val channel = NotificationChannel(
            ALERT_CHANNEL_ID,
            "RDPMS alerts",
            NotificationManager.IMPORTANCE_HIGH,
        ).apply {
            description =
                "Signalling failure / predictive alerts, RDPMS health and maintenance mode alerts"
            enableVibration(true)
        }
        getSystemService(NotificationManager::class.java).createNotificationChannel(channel)
    }

    private companion object {
        const val ALERT_CHANNEL_ID = "rdpms_alerts"
    }
}
