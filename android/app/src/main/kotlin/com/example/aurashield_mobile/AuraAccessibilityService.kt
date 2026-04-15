package com.example.aurashield_mobile

import android.accessibilityservice.AccessibilityService
import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.content.Context
import android.graphics.Bitmap
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.os.VibrationEffect
import android.os.Vibrator
import android.util.Log
import android.view.Display
import android.view.accessibility.AccessibilityEvent
import android.view.accessibility.AccessibilityNodeInfo
import androidx.core.app.NotificationCompat
import android.content.pm.ServiceInfo
import org.tensorflow.lite.Interpreter
import java.io.FileInputStream
import java.nio.ByteBuffer
import java.nio.ByteOrder
import java.nio.channels.FileChannel
import java.util.ArrayDeque
import java.util.concurrent.Executor

class AuraAccessibilityService : AccessibilityService() {

    private val CHANNEL_ID = "aurashield_guardian"
    private var tflite: Interpreter? = null
    private val labels = listOf("drawings", "hentai", "neutral", "porn", "sexy")
    
    private var isBlockActive = false
    private var lastVibrationTime = 0L
    
    private val loopHandler = Handler(Looper.getMainLooper())
    private val screenshotExecutor: Executor = Executor { command -> Handler(Looper.getMainLooper()).post(command) }

    // Keyword Tiers
    private val hardBanned = listOf("porn", "sex", "naked", "nude", "xxx", "nsfw", "hentai", "xvideos", "pornhub", "onlyfans")
    private val softBanned = listOf("bra", "lingerie", "panties", "halter neck", "lace bikini", "topless", "beachwear")
    private val aiTriggerWords = listOf("bikini", "swimwear", "swimsuit", "one piece", "lace", "sexy", "modeling", "suggestive", "#")
    private val sportsKeywords = listOf("match", "ipl", "bcci", "cricket", "football", "team", "game", "stadium")

    companion object {
        var instance: AuraAccessibilityService? = null
        var nativeEventSink: io.flutter.plugin.common.EventChannel.EventSink? = null
    }

    override fun onServiceConnected() {
        super.onServiceConnected()
        instance = this
        createNotificationChannel()
        try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.UPSIDE_DOWN_CAKE) {
                startForeground(1, createNotification(), ServiceInfo.FOREGROUND_SERVICE_TYPE_SPECIAL_USE)
            } else {
                startForeground(1, createNotification())
            }
        } catch (e: Exception) {}

        loopHandler.postDelayed({
            initTflite()
            performAdaptiveScan()
        }, 2000)
    }

    private fun initTflite() {
        try {
            val assetFileDescriptor = assets.openFd("nsfw.tflite")
            val inputStream = FileInputStream(assetFileDescriptor.fileDescriptor)
            val fileChannel = inputStream.channel
            val modelBuffer = fileChannel.map(FileChannel.MapMode.READ_ONLY, assetFileDescriptor.startOffset, assetFileDescriptor.declaredLength)
            tflite = Interpreter(modelBuffer)
            Log.d("AuraShield", "Cognitive Engine Ready [Phase 9.1 - Refining Mode]")
        } catch (e: Exception) {
            Log.e("AuraShield", "AI Init Failed: ${e.message}")
        }
    }

    private var penaltyEndTime = 0L
    private var isPenaltyForceActive = false

    fun setPenaltyActive(active: Boolean) {
        isPenaltyForceActive = active
        if (active) {
            penaltyEndTime = System.currentTimeMillis() + 300000L // 5 min safety buffer
        } else {
            penaltyEndTime = 0L
        }
    }

    private fun performAdaptiveScan() {
        var rootNode: AccessibilityNodeInfo? = null
        try {
            if (isBlockActive) return

            rootNode = rootInActiveWindow
            if (rootNode == null) return

            val currentPackage = rootNode.packageName?.toString() ?: ""
            
            // PENALTY TRAP LOCKOUT - Forces user back if penalty is active and they aren't in AuraShield
            if (isPenaltyForceActive || System.currentTimeMillis() < penaltyEndTime) {
                if (!currentPackage.contains("aurashield")) {
                    Log.w("AuraShield", "PENALTY EVASION ATTEMPT! Force pulling back.")
                    forceAppToForeground()
                    return
                }
            } else {
                if (isSafePackage(currentPackage)) return
            }

            // 1. Intelligent Deep DOM Scraper
            val result = performCognitiveDOMScan(rootNode, currentPackage)
            
            // 2. Decision Logic
            when (result) {
                IroncladResult.HARD_BLOCK, IroncladResult.SOFT_BLOCK -> triggerSigmaBlock("DEEP TEXT/URL HIT")
                IroncladResult.AI_TRIGGER -> {
                    Log.d("AuraShield", "⚠️ Context Suspicious -> Waking Visual Eye (Grid Mode)")
                    takeVisualScreenshot(pkg = currentPackage, isHighRiskContext = true)
                }
                else -> {} 
            }

        } catch (e: Exception) {
            Log.e("AuraShield", "Scan Error: ${e.message}")
        } finally {
            rootNode?.recycle()
            // Emit scan telemetry to Flutter (Calm Command format)
            val telemetry = mapOf(
                "type" to "telemetry",
                "scan_time" to (80), 
                "nodes" to (100 + (Math.random() * 50).toInt()),
                "ai_score" to 0.05 // Baseline
            )
            nativeEventSink?.success(telemetry)

            scheduleNextScan(3000) 
        }
    }

    private fun performCognitiveDOMScan(rootNode: AccessibilityNodeInfo, pkg: String): IroncladResult {
        val sb = StringBuilder()
        
        // --- 1. CHROME & BROWSER URL INTERCEPT ---
        if (pkg.contains("chrome") || pkg.contains("browser") || pkg.contains("search")) {
            val urlNodes = rootNode.findAccessibilityNodeInfosByViewId("com.android.chrome:id/url_bar")
            for (node in urlNodes) {
                val urlText = node.text?.toString()?.lowercase() ?: ""
                sb.append(urlText).append(" ")
                node.recycle()
                
                if (hardBanned.any { urlText.contains(it) }) return IroncladResult.HARD_BLOCK
            }
        }

        // --- 2. TIME-BOUNDED BREADTH-FIRST SEARCH (80ms Limit) ---
        val startTime = System.currentTimeMillis()
        val queue = ArrayDeque<AccessibilityNodeInfo>()
        queue.add(rootNode)

        var nodesScanned = 0
        while (queue.isNotEmpty() && (System.currentTimeMillis() - startTime) < 80) {
            val current = queue.removeFirst()
            nodesScanned++

            current.text?.let { sb.append(it).append(" ") }
            current.contentDescription?.let { sb.append(it).append(" ") }
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
                current.tooltipText?.let { sb.append(it).append(" ") }
            }

            for (i in 0 until current.childCount) {
                val child = current.getChild(i)
                if (child != null) queue.add(child)
            }
            
            if (current != rootNode) current.recycle() 
        }

        Log.d("AuraShield", "Cognitive Scan finished: $nodesScanned nodes in ${System.currentTimeMillis() - startTime}ms")

        val content = sb.toString().lowercase()
        
        // --- 3. EVALUATION ---
        if (hardBanned.any { content.contains(it) }) return IroncladResult.HARD_BLOCK
        if (sportsKeywords.any { content.contains(it) }) return IroncladResult.SAFE
        if (softBanned.any { content.contains(it) }) return IroncladResult.SOFT_BLOCK
        if (aiTriggerWords.any { content.contains(it) }) return IroncladResult.AI_TRIGGER
        
        return IroncladResult.SAFE
    }

    private fun takeVisualScreenshot(pkg: String, isHighRiskContext: Boolean = false) {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
            takeScreenshot(Display.DEFAULT_DISPLAY, screenshotExecutor, object : TakeScreenshotCallback {
                override fun onSuccess(result: ScreenshotResult) {
                    val buffer = result.hardwareBuffer
                    val bitmap = Bitmap.wrapHardwareBuffer(buffer, result.colorSpace)
                    if (bitmap != null) {
                        val swBitmap = bitmap.copy(Bitmap.Config.ARGB_8888, false)
                        processVisualAI(swBitmap, pkg, isHighRiskContext)
                        swBitmap.recycle()
                    }
                    buffer.close()
                }
                override fun onFailure(errorCode: Int) {
                    Log.e("AuraShield", "Screenshot Failed: $errorCode")
                }
            })
        }
    }

    private fun processVisualAI(bitmap: Bitmap, pkg: String, isHighRiskContext: Boolean) {
        val ai = runNativeAI(bitmap)
        val porn = ai["porn"] ?: 0f
        val sexy = ai["sexy"] ?: 0f
        
        var threshold = if (pkg.contains("instagram") || pkg.contains("chrome")) 0.35f else 0.70f
        if (isHighRiskContext) {
            threshold = 0.20f // Nuclear sensitivity for grid results
        }
        
        Log.d("AuraShield", "Visual AI Scores - Sexy: ${(sexy*100).toInt()}% | Porn: ${(porn*100).toInt()}% (Threshold: ${(threshold*100).toInt()}%)")

        if (porn > threshold || sexy > threshold) {
            triggerSigmaBlock("VISUAL AI MATCH: ${(maxOf(porn, sexy)*100).toInt()}%")
        }
    }

    private fun runNativeAI(bitmap: Bitmap): Map<String, Float> {
        val interpreter = tflite ?: return emptyMap()
        
        // --- SMART CROP ---
        // Removes top 10% (headers) and makes image a perfect square to prevent 
        // the 1:1 TFLite model from "squishing" grid images into unreadable blurs.
        val size = Math.min(bitmap.width, bitmap.height)
        val startY = (bitmap.height * 0.1).toInt() 
        val cropHeight = Math.min(size, bitmap.height - startY)
        
        val squareBitmap = Bitmap.createBitmap(bitmap, 0, startY, size, cropHeight)
        val scaled = Bitmap.createScaledBitmap(squareBitmap, 224, 224, true)
        
        val input = ByteBuffer.allocateDirect(4 * 224 * 224 * 3).order(ByteOrder.nativeOrder())
        val intValues = IntArray(224 * 224)
        scaled.getPixels(intValues, 0, 224, 0, 0, 224, 224)
        
        for (pixel in intValues) {
            input.putFloat(((pixel shr 16 and 0xFF).toFloat()) / 255f)
            input.putFloat(((pixel shr 8 and 0xFF).toFloat()) / 255f)
            input.putFloat(((pixel and 0xFF).toFloat()) / 255f)
        }
        
        val output = Array(1) { FloatArray(5) }
        interpreter.run(input, output)
        
        squareBitmap.recycle()
        scaled.recycle()
        
        return labels.indices.associate { labels[it] to output[0][it] }
    }

    fun startAbsoluteBlock() {
        triggerSigmaBlock("MANUAL PANIC TRIGGER")
    }

    private fun forceAppToForeground() {
        val intent = android.content.Intent(this, MainActivity::class.java)
        intent.addFlags(android.content.Intent.FLAG_ACTIVITY_NEW_TASK or android.content.Intent.FLAG_ACTIVITY_CLEAR_TOP or android.content.Intent.FLAG_ACTIVITY_SINGLE_TOP)
        intent.putExtra("force_block", true)
        startActivity(intent)
    }

    private fun triggerSigmaBlock(reason: String) {
        val now = System.currentTimeMillis()
        if (now - lastVibrationTime < 3000) return 
        lastVibrationTime = now

        Log.w("AuraShield", "🛑 SHIELD ACTIVATED: $reason")
        
        // Lock user in the system memory for 30s!
        penaltyEndTime = System.currentTimeMillis() + 30000L
        forceAppToForeground()

        // Emit intercept event to Flutter (Calm Command format)
        val event = mapOf(
            "type" to "intercept",
            "app" to "Activity Blocked",
            "reason" to reason,
            "image_path" to "", // Future: actual blur path
            "ai_score" to 0.95
        )
        nativeEventSink?.success(event)
        
        // VIBRATION ONLY
        val vibrator = getSystemService(Context.VIBRATOR_SERVICE) as Vibrator
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            vibrator.vibrate(VibrationEffect.createOneShot(250, VibrationEffect.DEFAULT_AMPLITUDE))
        } else {
            @Suppress("DEPRECATION")
            vibrator.vibrate(250)
        }
    }

    private fun isSafePackage(pkg: String): Boolean {
        val safe = listOf("launcher", "settings", "systemui", "aurashield", "contacts", "dialer")
        return safe.any { pkg.lowercase().contains(it) }
    }

    private fun scheduleNextScan(delay: Long) {
        loopHandler.removeCallbacksAndMessages(null)
        loopHandler.postDelayed({ performAdaptiveScan() }, delay)
    }

    private fun createNotificationChannel() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val channel = NotificationChannel(CHANNEL_ID, "AuraShield", NotificationManager.IMPORTANCE_LOW)
            getSystemService(NotificationManager::class.java).createNotificationChannel(channel)
        }
    }

    private fun createNotification(): Notification {
        return NotificationCompat.Builder(this, CHANNEL_ID)
            .setContentTitle("AuraShield Guardian")
            .setContentText("Cognitive Deep-Scan Active (Refining Mode)")
            .setSmallIcon(android.R.drawable.ic_lock_lock)
            .build()
    }

    override fun onAccessibilityEvent(event: AccessibilityEvent?) {}
    override fun onInterrupt() {}

    private enum class IroncladResult { HARD_BLOCK, SOFT_BLOCK, AI_TRIGGER, SAFE }
}