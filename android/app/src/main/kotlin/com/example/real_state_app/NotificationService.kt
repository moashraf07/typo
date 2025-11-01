package com.example.real_state_app

import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.os.Build
import androidx.core.app.NotificationCompat
import androidx.core.app.NotificationManagerCompat
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.MethodChannel.MethodCallHandler
import io.flutter.plugin.common.MethodChannel.Result
import java.net.URL
import java.util.*
import kotlin.concurrent.thread

class NotificationService : FlutterPlugin, MethodCallHandler {
    private lateinit var channel: MethodChannel
    private lateinit var context: Context
    private val channelId = "real_estate_channel"
    private val channelName = "Real Estate Notifications"
    private val channelDescription = "Notifications for real estate updates"
    private val notificationManager by lazy { NotificationManagerCompat.from(context) }

    override fun onAttachedToEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        context = binding.applicationContext
        channel = MethodChannel(binding.binaryMessenger, "real_estate_notifications")
        channel.setMethodCallHandler(this)
    }

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        channel.setMethodCallHandler(null)
    }

    override fun onMethodCall(call: MethodCall, result: Result) {
        println("📱 Received method call: ${call.method}")
        
        when (call.method) {
            "initialize" -> {
                println("🚀 Initializing notification service")
                initialize(result)
            }
            "showNotification" -> {
                println("🔔 Showing notification")
                showNotification(call, result)
            }
            "scheduleNotification" -> {
                println("⏰ Scheduling notification")
                scheduleNotification(call, result)
            }
            "cancelAllNotifications" -> {
                println("🗑️ Canceling all notifications")
                cancelAllNotifications(result)
            }
            "cancelNotification" -> {
                println("🗑️ Canceling specific notification")
                cancelNotification(call, result)
            }
            else -> {
                println("⚠️ Method not implemented: ${call.method}")
                result.notImplemented()
            }
        }
    }

    private fun initialize(result: Result) {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val channel = NotificationChannel(
                channelId,
                channelName,
                NotificationManager.IMPORTANCE_HIGH
            ).apply {
                description = channelDescription
                enableLights(true)
                enableVibration(true)
            }
            notificationManager.createNotificationChannel(channel)
        }
        result.success(null)
    }

    private fun showNotification(call: MethodCall, result: Result) {
        val title = call.argument<String>("title") ?: ""
        val body = call.argument<String>("body") ?: ""
        val payload = call.argument<String>("payload")
        val imageUrl = call.argument<String>("imageUrl")

        // Log notification data for debugging
        println("📬 Showing notification:")
        println("- Title: $title")
        println("- Body: $body")
        println("- Payload: $payload")
        println("- Image URL: $imageUrl")

        val notificationId = System.currentTimeMillis().toInt()

        // Create an explicit intent for the MainActivity
        val intent = Intent(context, Class.forName("${context.packageName}.MainActivity")).apply {
            flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP
            putExtra("notification_payload", payload)
            putExtra("from_notification", true)
        }

        val pendingIntent = PendingIntent.getActivity(
            context,
            notificationId,
            intent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )

        val builder = NotificationCompat.Builder(context, channelId)
            .setSmallIcon(R.mipmap.ic_launcher)
            .setContentTitle(title)
            .setContentText(body)
            .setPriority(NotificationCompat.PRIORITY_HIGH)
            .setAutoCancel(true)
            .setContentIntent(pendingIntent)

        if (!imageUrl.isNullOrEmpty()) {
            thread {
                try {
                    val url = URL(imageUrl)
                    val bitmap = BitmapFactory.decodeStream(url.openConnection().getInputStream())
                    builder.setStyle(NotificationCompat.BigPictureStyle().bigPicture(bitmap))
                    notificationManager.notify(notificationId, builder.build())
                } catch (e: Exception) {
                    notificationManager.notify(notificationId, builder.build())
                }
            }
        } else {
            notificationManager.notify(notificationId, builder.build())
        }

        result.success(null)
    }

    private fun scheduleNotification(call: MethodCall, result: Result) {
        val title = call.argument<String>("title") ?: ""
        val body = call.argument<String>("body") ?: ""
        val scheduledDate = call.argument<Long>("scheduledDate") ?: 0L
        val payload = call.argument<String>("payload")

        // Create a work request to schedule the notification
        // Note: You would typically use WorkManager here
        // For simplicity, we're using a basic timer
        Timer().schedule(object : TimerTask() {
            override fun run() {
                val notificationId = System.currentTimeMillis().toInt()
                val intent = context.packageManager.getLaunchIntentForPackage(context.packageName)?.apply {
                    flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TASK
                    putExtra("notification_payload", payload)
                }

                val pendingIntent = PendingIntent.getActivity(
                    context,
                    notificationId,
                    intent,
                    PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
                )

                val builder = NotificationCompat.Builder(context, channelId)
                    .setSmallIcon(R.mipmap.ic_launcher)
                    .setContentTitle(title)
                    .setContentText(body)
                    .setPriority(NotificationCompat.PRIORITY_HIGH)
                    .setAutoCancel(true)
                    .setContentIntent(pendingIntent)

                notificationManager.notify(notificationId, builder.build())
            }
        }, Date(scheduledDate))

        result.success(null)
    }

    private fun cancelAllNotifications(result: Result) {
        notificationManager.cancelAll()
        result.success(null)
    }

    private fun cancelNotification(call: MethodCall, result: Result) {
        val id = call.argument<Int>("id") ?: return
        notificationManager.cancel(id)
        result.success(null)
    }
}