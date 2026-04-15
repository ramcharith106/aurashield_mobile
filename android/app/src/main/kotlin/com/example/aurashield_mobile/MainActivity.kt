package com.example.aurashield_mobile

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.EventChannel
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.provider.Telephony

class MainActivity : FlutterActivity() {
    private val METHOD_CHANNEL = "com.example.aurashield/methods"
    private val EVENT_CHANNEL = "com.example.aurashield/events"
    private val SYSTEM_CHANNEL = "com.example.aurashield/system"
    private val SMS_CHANNEL = "com.example.aurashield/sms"
    private var systemResult: MethodChannel? = null
    private var smsEventSink: EventChannel.EventSink? = null

    private val smsReceiver = object : BroadcastReceiver() {
        override fun onReceive(context: Context?, intent: Intent?) {
            if (intent?.action == Telephony.Sms.Intents.SMS_RECEIVED_ACTION) {
                val smsMessages = Telephony.Sms.Intents.getMessagesFromIntent(intent)
                for (message in smsMessages) {
                    val body = message.messageBody
                    smsEventSink?.success(body)
                }
            }
        }
    }
    
    override fun onNewIntent(intent: android.content.Intent) {
        super.onNewIntent(intent)
        checkIntent(intent)
    }

    private fun checkIntent(intent: android.content.Intent) {
        if (intent.getBooleanExtra("force_block", false)) {
            // Give Flutter a moment to attach
            android.os.Handler(android.os.Looper.getMainLooper()).postDelayed({
                systemResult?.invokeMethod("show_block_screen", null)
            }, 500)
        }
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, METHOD_CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                "takeScreenshot" -> {
                    // PHASE 17: Native core now handles screenshots internally for Zero-Lag.
                    // Flutter no longer needs to request them for analysis.
                    result.success(null)
                }
                "isServiceRunning" -> {
                    result.success(AuraAccessibilityService.instance != null)
                }
                "openSettings" -> {
                    val intent = android.content.Intent(android.provider.Settings.ACTION_ACCESSIBILITY_SETTINGS)
                    intent.addFlags(android.content.Intent.FLAG_ACTIVITY_NEW_TASK)
                    startActivity(intent)
                    result.success(true)
                }
                "startAbsoluteBlock" -> {
                    val service = AuraAccessibilityService.instance
                    if (service != null) {
                        service.startAbsoluteBlock()
                        result.success(true)
                    } else {
                        result.error("SERVICE_OFF", "Service not running", null)
                    }
                }
                "setPenaltyState" -> {
                    val active = call.argument<Boolean>("active") ?: false
                    val service = AuraAccessibilityService.instance
                    if (service != null) {
                        service.setPenaltyActive(active)
                        result.success(true)
                    } else {
                        result.error("SERVICE_OFF", "Service not running", null)
                    }
                }
                "sendSms" -> {
                    val phone = call.argument<String>("phone")
                    val message = call.argument<String>("message")
                    if (phone != null && message != null) {
                        try {
                            val smsManager = android.telephony.SmsManager.getDefault()
                            smsManager.sendTextMessage(phone, null, message, null, null)
                            result.success(true)
                        } catch (e: Exception) {
                            result.error("SMS_FAILED", "Failed to send SMS: ${e.message}", null)
                        }
                    } else {
                        result.error("INVALID_ARGS", "Phone or message null", null)
                    }
                }
                else -> {
                    result.notImplemented()
                }
            }
        }

        EventChannel(flutterEngine.dartExecutor.binaryMessenger, EVENT_CHANNEL).setStreamHandler(
            object : EventChannel.StreamHandler {
                override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
                    AuraAccessibilityService.nativeEventSink = events
                }

                override fun onCancel(arguments: Any?) {
                    AuraAccessibilityService.nativeEventSink = null
                }
            }
        )

        EventChannel(flutterEngine.dartExecutor.binaryMessenger, SMS_CHANNEL).setStreamHandler(
            object : EventChannel.StreamHandler {
                override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
                    smsEventSink = events
                    registerReceiver(smsReceiver, IntentFilter(Telephony.Sms.Intents.SMS_RECEIVED_ACTION))
                }
                override fun onCancel(arguments: Any?) {
                    smsEventSink = null
                    try { unregisterReceiver(smsReceiver) } catch(e: Exception) {}
                }
            }
        )

        systemResult = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, SYSTEM_CHANNEL)
        checkIntent(intent)
    }
}
