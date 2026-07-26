package com.fintrack

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.os.Build
import android.provider.Telephony
import android.util.Log

/**
 * FinTrack - SMS Broadcast Receiver
 * Receives incoming SMS messages and filters financial ones
 */
class SMSReceiver : BroadcastReceiver() {
    
    companion object {
        private const val TAG = "FinTrackSMS"
        
        // Known financial SMS senders
        private val FINANCIAL_SENDERS = listOf(
            "Vodafone Cash", "VODAFONE",
            "Etisalat Cash", "ETISALAT",
            "Orange Cash", "ORANGE",
            "WE Pay", "WE",
            "InstaPay", "INSTAPAY",
            "Fawry", "FAWRY",
            "CIB", "cib",
            "NBE", "nbe",
            "BanqueMisr", "BM",
            "QNB", "qnb",
            "AlexBank", "ALEX",
            "AAIB", "aaib"
        )
        
        // Keywords that indicate financial messages
        private val FINANCIAL_KEYWORDS = listOf(
            "تم خصم", "تم استلام", "تم تحويل", "تم ايداع",
            "تم إضافة", "تم الدفع", "تم السداد",
            "رصيد", "ج.م", "EGP",
            "تحويل", "خصم", "ايداع",
            "transaction", "transfer", "balance", "debit", "credit"
        )
    }

    override fun onReceive(context: Context?, intent: Intent?) {
        if (intent?.action != Telephony.Sms.Intents.SMS_RECEIVED_ACTION) return
        
        val messages = Telephony.Sms.Intents.getMessagesFromIntent(intent)
        
        for (message in messages) {
            val sender = message.displayOriginatingAddress ?: continue
            val body = message.messageBody ?: continue
            
            if (isFinancialMessage(sender, body)) {
                Log.d(TAG, "Financial SMS from $sender: ${body.take(50)}...")
                
                // Notify the event manager
                val data = org.json.JSONObject().apply {
                    put("sender", sender)
                    put("body", body)
                    put("timestamp", message.timestampMillis)
                    put("type", "sms")
                }
                
                NotificationEventManager.addNotification(data.toString())
                
                // Also store in local database for background processing
                storeMessage(context!!, sender, body, message.timestampMillis)
            }
        }
    }
    
    private fun isFinancialMessage(sender: String, body: String): Boolean {
        // Check sender
        for (knownSender in FINANCIAL_SENDERS) {
            if (sender.contains(knownSender, ignoreCase = true)) return true
        }
        
        // Check body keywords
        for (keyword in FINANCIAL_KEYWORDS) {
            if (body.contains(keyword)) return true
        }
        
        return false
    }
    
    private fun storeMessage(context: Context, sender: String, body: String, timestamp: Long) {
        // Store in SharedPreferences for Flutter to pick up
        val prefs = context.getSharedPreferences("fintrack_sms", Context.MODE_PRIVATE)
        val existingMessages = prefs.getStringSet("pending_messages", mutableSetOf()) ?: mutableSetOf()
        
        val messageData = org.json.JSONObject().apply {
            put("sender", sender)
            put("body", body)
            put("timestamp", timestamp)
            put("processed", false)
        }
        
        existingMessages.add(messageData.toString())
        prefs.edit().putStringSet("pending_messages", existingMessages).apply()
    }
}

/**
 * FinTrack - Boot Receiver
 * Starts the notification listener and background service on device boot
 */
class BootReceiver : BroadcastReceiver() {
    
    companion object {
        private const val TAG = "FinTrackBoot"
    }

    override fun onReceive(context: Context?, intent: Intent?) {
        if (intent?.action == Intent.ACTION_BOOT_COMPLETED ||
            intent?.action == Intent.ACTION_MY_PACKAGE_REPLACED) {
            
            Log.d(TAG, "Boot completed - starting FinTrack services")
            
            // Start background sync service
            try {
                val serviceIntent = Intent(context, BackgroundSyncService::class.java)
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                    context?.startForegroundService(serviceIntent)
                } else {
                    context?.startService(serviceIntent)
                }
            } catch (e: Exception) {
                Log.e(TAG, "Failed to start background service: ${e.message}")
            }
        }
    }
}
