package com.aifexis.koooi

import android.location.Geocoder
import android.view.WindowManager
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.util.Locale
import java.util.concurrent.Executors

class MainActivity : FlutterActivity() {
    private val videoThread = Executors.newSingleThreadExecutor()
    private val placeThread = Executors.newSingleThreadExecutor()
    private var video: VideoFileWriter? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        // Names a rough position, smallest area first. Dart side:
        // lib/data/place_namer.dart.
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "koooi/place")
            .setMethodCallHandler { call, result ->
                if (call.method != "nameAt") {
                    result.notImplemented()
                    return@setMethodCallHandler
                }
                placeThread.execute {
                    try {
                        val language = Locale.forLanguageTag(call.argument<String>("language")!!)
                        // The newer call needs Android 13; this one works on all.
                        @Suppress("DEPRECATION")
                        val place = Geocoder(applicationContext, language)
                            .getFromLocation(
                                call.argument<Double>("lat")!!,
                                call.argument<Double>("lng")!!,
                                1,
                            )
                            ?.firstOrNull()
                        val names = listOf(
                            place?.subLocality,
                            place?.locality,
                            place?.adminArea,
                            place?.countryName,
                            place?.countryCode,
                        )
                        runOnUiThread { result.success(names) }
                    } catch (e: Exception) {
                        runOnUiThread { result.error("place", e.message ?: "$e", null) }
                    }
                }
            }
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
        placeThread.shutdown()
        super.onDestroy()
    }
}
