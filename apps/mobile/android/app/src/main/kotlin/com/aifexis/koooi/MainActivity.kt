package com.aifexis.koooi

import android.view.WindowManager
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.util.concurrent.Executors

class MainActivity : FlutterActivity() {
    private val videoThread = Executors.newSingleThreadExecutor()
    private var video: VideoFileWriter? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        // Trip video story. Dart side: lib/data/video_encoder.dart.
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "koooi/video")
            .setMethodCallHandler { call, result ->
                val keepOn = WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON
                when (call.method) {
                    "start" -> window.addFlags(keepOn)
                    "finish", "cancel" -> window.clearFlags(keepOn)
                }
                videoThread.execute {
                    try {
                        when (call.method) {
                            "start" -> {
                                video?.cancel()
                                video = VideoFileWriter(
                                    call.argument<String>("path")!!,
                                    call.argument<Int>("width")!!,
                                    call.argument<Int>("height")!!,
                                    call.argument<Int>("fps")!!,
                                    call.argument<Int>("bitrate")!!,
                                )
                            }
                            "frame" -> video!!.add(call.arguments as ByteArray)
                            "finish" -> {
                                video!!.finish()
                                video = null
                            }
                            "cancel" -> {
                                video?.cancel()
                                video = null
                            }
                            else -> {
                                runOnUiThread { result.notImplemented() }
                                return@execute
                            }
                        }
                        runOnUiThread { result.success(null) }
                    } catch (e: Exception) {
                        runOnUiThread { result.error("video", e.message ?: "$e", null) }
                    }
                }
            }
    }

    override fun onDestroy() {
        videoThread.execute {
            video?.cancel()
            video = null
        }
        videoThread.shutdown()
        super.onDestroy()
    }
}
