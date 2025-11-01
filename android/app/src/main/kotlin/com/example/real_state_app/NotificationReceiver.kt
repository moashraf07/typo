package com.example.real_state_app

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.util.Log

class NotificationReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        Log.d("NotificationReceiver", "🔄 Received broadcast intent: ${intent.action}")
        
        when (intent.action) {
            Intent.ACTION_BOOT_COMPLETED -> {
                Log.d("NotificationReceiver", "📱 Device booted, starting notification service")
                // Start the notification service on device boot
                startNotificationService(context)
            }
            "com.example.real_state_app.SHOW_NOTIFICATION" -> {
                Log.d("NotificationReceiver", "🔔 Show notification request received")
                val title = intent.getStringExtra("title") ?: ""
                val message = intent.getStringExtra("message") ?: ""
                val payload = intent.getStringExtra("payload") ?: "{}"
                
                // Forward to notification service
                val serviceIntent = Intent(context, NotificationService::class.java).apply {
                    putExtra("title", title)
                    putExtra("message", message)
                    putExtra("payload", payload)
                }
                context.startService(serviceIntent)
            }
        }
    }

    private fun startNotificationService(context: Context) {
        try {
            val intent = Intent(context, NotificationService::class.java)
            if (android.os.Build.VERSION.SDK_INT >= android.os.Build.VERSION_CODES.O) {
                context.startForegroundService(intent)
            } else {
                context.startService(intent)
            }
            Log.d("NotificationReceiver", "✅ Notification service started successfully")
        } catch (e: Exception) {
            Log.e("NotificationReceiver", "❌ Error starting notification service", e)
        }
    }
}