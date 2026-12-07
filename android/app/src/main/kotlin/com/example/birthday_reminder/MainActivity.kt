package com.example.birthday_reminder

import android.content.ClipData
import android.content.Intent
import androidx.core.content.FileProvider
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.embedding.android.FlutterActivity
import io.flutter.plugin.common.MethodChannel
import java.io.File

class MainActivity : FlutterActivity() {
    private val channelName = "birthday_reminder/whatsapp"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channelName)
            .setMethodCallHandler { call, result ->
                if (call.method != "shareImage") {
                    result.notImplemented()
                    return@setMethodCallHandler
                }
                try {
                    val path = call.argument<String>("path")
                        ?: throw IllegalArgumentException("Image path is missing.")
                    val phone = call.argument<String>("phone").orEmpty()
                    val caption = call.argument<String>("caption").orEmpty()
                    val targetPackage = call.argument<String>("packageName")
                    if (targetPackage != "com.whatsapp" &&
                        targetPackage != "com.whatsapp.w4b") {
                        throw IllegalArgumentException("Unsupported sharing target.")
                    }
                    val file = File(path)
                    if (!file.exists()) {
                        throw IllegalArgumentException("Birthday card image does not exist.")
                    }
                    val imageUri = FileProvider.getUriForFile(
                        this,
                        "$packageName.fileprovider",
                        file
                    )
                    val intent = Intent(Intent.ACTION_SEND).apply {
                        type = "image/png"
                        putExtra(Intent.EXTRA_STREAM, imageUri)
                        putExtra(Intent.EXTRA_TEXT, caption)
                        if (phone.isNotBlank()) {
                            val digits = phone.filter { it.isDigit() }
                            putExtra("jid", "$digits@s.whatsapp.net")
                        }
                        clipData = ClipData.newUri(contentResolver, "Birthday card", imageUri)
                        addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
                        setPackage(targetPackage)
                    }
                    if (intent.resolveActivity(packageManager) == null) {
                        throw IllegalStateException("WhatsApp is not installed.")
                    }
                    startActivity(intent)
                    result.success(true)
                } catch (error: Exception) {
                    result.error("WHATSAPP_SHARE_FAILED", error.message, null)
                }
            }
    }
}
