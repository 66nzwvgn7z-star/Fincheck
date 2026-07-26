package com.fintrack

import android.content.Intent
import android.service.notification.NotificationListenerService
import android.service.notification.StatusBarNotification
import android.util.Log
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodChannel
import org.json.JSONObject

/**
 * FinTrack - Android Notification Listener Service
 * Reads financial notifications from banking and e-wallet apps
 * and streams them to Flutter via EventChannel
 */
class FinTrackNotificationListener : NotificationListenerService() {

    companion object {
        private const val TAG = "FinTrackNL"
        
        // Known financial app packages
        private val FINANCIAL_PACKAGES = mapOf(
            "com.vodafone.cash" to "فودافون كاش",
            "com.etisalat.cash" to "اتصالات كاش",
            "com.orange.cash" to "أورانج كاش",
            "com.we.pay" to "وي باي",
            "com.instapay" to "إنستاباي",
            "com.fawry.myfawry" to "فوري",
            "com.cib.mobile" to "CIB",
            "com.nbe.mobile" to "NBE",
            "com.banquemisr.mobile" to "Banque Misr",
            "com.qnb.africa" to "QNB",
            "com.alexbank.mobile" to "AlexBank",
            "com.aaib.mobile" to "AAIB"
        )
    }

    override fun onNotificationPosted(sbn: StatusBarNotification?) {
        super.onNotificationPosted(sbn)
        
        sbn?.let { notification ->
            val packageName = notification.packageName
            
            // Check if notification is from a financial app
            if (FINANCIAL_PACKAGES.containsKey(packageName)) {
                val extras = notification.notification.extras
                
                val title = extras.getCharSequence("android.title")?.toString() ?: ""
                val text = extras.getCharSequence("android.text")?.toString() ?: ""
                val bigText = extras.getCharSequence("android.bigText")?.toString() ?: ""
                val appName = FINANCIAL_PACKAGES[packageName] ?: packageName
                
                val data = JSONObject().apply {
                    put("packageName", packageName)
                    put("appName", appName)
                    put("title", title)
                    put("body", text.ifEmpty { bigText })
                    put("timestamp", notification.postTime)
                    put("key", notification.key)
                }
                
                Log.d(TAG, "Financial notification from $appName: $title - $text")
                
                // Send to Flutter via broadcast or shared preferences
                NotificationEventManager.addNotification(data.toString())
            }
        }
    }

    override fun onNotificationRemoved(sbn: StatusBarNotification?) {
        super.onNotificationRemoved(sbn)
        // Handle notification removal if needed
    }

    override fun onListenerConnected() {
        super.onListenerConnected()
        Log.d(TAG, "Notification listener connected")
    }

    override fun onListenerDisconnected() {
        super.onListenerDisconnected()
        Log.d(TAG, "Notification listener disconnected")
    }
}

/**
 * Event manager to communicate between native service and Flutter
 */
object NotificationEventManager {
    private val listeners = mutableListOf<(String) -> Unit>()
    
    fun addListener(listener: (String) -> Unit) {
        listeners.add(listener)
    }
    
    fun removeListener(listener: (String) -> Unit) {
        listeners.remove(listener)
    }
    
    fun addNotification(data: String) {
        listeners.forEach { it(data) }
    }
}

/**
 * Main Activity with platform channels
 */
class MainActivity : FlutterActivity() {
    private val CHANNEL = "com.fintrack/platform"
    private val EVENT_CHANNEL = "com.fintrack/notifications"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        // Method Channel for commands
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "isNotificationListenerEnabled" -> {
                        val enabled = isNotificationListenerEnabled()
                        result.success(enabled)
                    }
                    "requestNotificationListenerPermission" -> {
                        openNotificationListenerSettings()
                        result.success(null)
                    }
                    "getDeviceId" -> {
                        result.success(android.os.Build.DEVICE)
                    }
                    "getDeviceInfo" -> {
                        val info = JSONObject().apply {
                            put("manufacturer", android.os.Build.MANUFACTURER)
                            put("model", android.os.Build.MODEL)
                            put("brand", android.os.Build.BRAND)
                            put("sdk", android.os.Build.VERSION.SDK_INT)
                        }
                        result.success(info.toString())
                    }
                    else -> result.notImplemented()
                }
            }

        // Event Channel for notification stream
        EventChannel(flutterEngine.dartExecutor.binaryMessenger, EVENT_CHANNEL)
            .setStreamHandler(object : EventChannel.StreamHandler {
                private var eventSink: EventChannel.EventSink? = null
                private val listener: (String) -> Unit = { data ->
                    runOnUiThread {
                        eventSink?.success(data)
                    }
                }

                override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
                    eventSink = events
                    NotificationEventManager.addListener(listener)
                }

                override fun onCancel(arguments: Any?) {
                    NotificationEventManager.removeListener(listener)
                    eventSink = null
                }
            })
    }

    private fun isNotificationListenerEnabled(): Boolean {
        val flat = android.provider.Settings.Secure.getString(
            contentResolver,
            "enabled_notification_listeners"
        )
        return flat?.contains(packageName) == true
    }

    private fun openNotificationListenerSettings() {
        val intent = Intent("android.settings.ACTION_NOTIFICATION_LISTENER_SETTINGS")
        intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
        startActivity(intent)
    }
}
