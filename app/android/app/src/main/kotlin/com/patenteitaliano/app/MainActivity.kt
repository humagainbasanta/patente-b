package com.patenteitaliano.app

import android.app.Activity
import android.content.Intent
import android.net.Uri
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

/** Android's document picker grants access only to the file the learner selects. */
class MainActivity : FlutterActivity() {
    private val channelName = "com.patenteitaliano.app/progress_file"
    private val createRequest = 5101
    private val openRequest = 5102
    private var pendingResult: MethodChannel.Result? = null
    private var pendingJson: String? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channelName)
            .setMethodCallHandler { call, result ->
                if (pendingResult != null) {
                    result.error("busy", "A document picker is already open", null)
                    return@setMethodCallHandler
                }
                when (call.method) {
                    "exportJson" -> {
                        val json = call.argument<String>("json")
                        if (json == null) {
                            result.error("invalid", "Missing JSON", null)
                            return@setMethodCallHandler
                        }
                        pendingResult = result
                        pendingJson = json
                        val intent = Intent(Intent.ACTION_CREATE_DOCUMENT).apply {
                            addCategory(Intent.CATEGORY_OPENABLE)
                            type = "application/json"
                            putExtra(Intent.EXTRA_LOCAL_ONLY, true)
                            putExtra(Intent.EXTRA_TITLE, "patente-progress.json")
                        }
                        try {
                            startActivityForResult(intent, createRequest)
                        } catch (error: Exception) {
                            clearPending().error("picker", error.message, null)
                        }
                    }
                    "importJson" -> {
                        pendingResult = result
                        val intent = Intent(Intent.ACTION_OPEN_DOCUMENT).apply {
                            addCategory(Intent.CATEGORY_OPENABLE)
                            type = "application/json"
                            putExtra(Intent.EXTRA_LOCAL_ONLY, true)
                        }
                        try {
                            startActivityForResult(intent, openRequest)
                        } catch (error: Exception) {
                            clearPending().error("picker", error.message, null)
                        }
                    }
                    else -> result.notImplemented()
                }
            }
    }

    @Deprecated("Activity result callback is required by FlutterActivity's API")
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        super.onActivityResult(requestCode, resultCode, data)
        if (requestCode != createRequest && requestCode != openRequest) return
        val uri: Uri? = if (resultCode == Activity.RESULT_OK) data?.data else null
        if (uri == null) {
            clearPending().success(null)
            return
        }
        val json = pendingJson
        Thread {
            try {
                if (requestCode == createRequest) {
                    val output = contentResolver.openOutputStream(uri, "wt")
                        ?: error("Cannot open selected document for writing")
                    output.use { it.write((json ?: error("Missing JSON")).toByteArray(Charsets.UTF_8)) }
                    runOnUiThread { clearPending().success(true) }
                } else {
                    val input = contentResolver.openInputStream(uri)
                        ?: error("Cannot open selected document for reading")
                    val content = input.bufferedReader(Charsets.UTF_8).use { it.readText() }
                    runOnUiThread { clearPending().success(content) }
                }
            } catch (error: Exception) {
                runOnUiThread { clearPending().error("file_io", error.message, null) }
            }
        }.start()
    }

    private fun clearPending(): MethodChannel.Result {
        val result = pendingResult ?: error("No pending document picker")
        pendingResult = null
        pendingJson = null
        return result
    }
}
