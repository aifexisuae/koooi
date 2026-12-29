package com.aifexis.koooi

import android.media.Image
import android.media.MediaCodec
import android.media.MediaCodecInfo
import android.media.MediaFormat
import android.media.MediaMuxer

/** Writes RGBA frames to an MP4 file (H.264, no sound) with the phone's encoder. */
class VideoFileWriter(
    path: String,
    private val width: Int,
    private val height: Int,
    private val fps: Int,
    bitrate: Int,
) {
    private val codec = MediaCodec.createEncoderByType(MediaFormat.MIMETYPE_VIDEO_AVC)
    private val muxer = MediaMuxer(path, MediaMuxer.OutputFormat.MUXER_OUTPUT_MPEG_4)
    private val info = MediaCodec.BufferInfo()
    private var track = -1
    private var frame = 0L

    init {
        val format = MediaFormat.createVideoFormat(MediaFormat.MIMETYPE_VIDEO_AVC, width, height)
        format.setInteger(
            MediaFormat.KEY_COLOR_FORMAT,
            MediaCodecInfo.CodecCapabilities.COLOR_FormatYUV420Flexible,
        )
        format.setInteger(MediaFormat.KEY_BIT_RATE, bitrate)
        format.setInteger(MediaFormat.KEY_FRAME_RATE, fps)
        format.setInteger(MediaFormat.KEY_I_FRAME_INTERVAL, 1)
        codec.configure(format, null, null, MediaCodec.CONFIGURE_FLAG_ENCODE)
        codec.start()
    }

    fun add(rgba: ByteArray) {
        require(rgba.size == width * height * 4) { "bad frame size" }
        val i = nextInput()
        fill(codec.getInputImage(i) ?: error("no input image"), rgba)
        codec.queueInputBuffer(i, 0, width * height * 3 / 2, timeUs(), 0)
        frame++
        drain(false)
    }

    fun finish() {
        val i = nextInput()
        codec.queueInputBuffer(i, 0, 0, timeUs(), MediaCodec.BUFFER_FLAG_END_OF_STREAM)
        drain(true)
        codec.stop()
        codec.release()
        muxer.stop()
        muxer.release()
    }

    fun cancel() {
        runCatching { codec.stop() }
        runCatching { codec.release() }
        // Stopping a file with nothing in it throws; it is thrown away anyway.
        runCatching { muxer.release() }
    }

    private fun timeUs() = frame * 1_000_000L / fps

    private fun nextInput(): Int {
        while (true) {
            val i = codec.dequeueInputBuffer(10_000)
            if (i >= 0) return i
            drain(false)
        }
    }

    private fun drain(toEnd: Boolean) {
        while (true) {
            val i = codec.dequeueOutputBuffer(info, if (toEnd) 10_000 else 0)
            if (i == MediaCodec.INFO_TRY_AGAIN_LATER) {
                if (toEnd) continue else return
            }
            if (i == MediaCodec.INFO_OUTPUT_FORMAT_CHANGED) {
                track = muxer.addTrack(codec.outputFormat)
                muxer.start()
                continue
            }
            if (i < 0) continue
            val config = info.flags and MediaCodec.BUFFER_FLAG_CODEC_CONFIG != 0
            if (info.size > 0 && !config) {
                muxer.writeSampleData(track, codec.getOutputBuffer(i)!!, info)
            }
            codec.releaseOutputBuffer(i, false)
            if (info.flags and MediaCodec.BUFFER_FLAG_END_OF_STREAM != 0) return
        }
    }

    /** RGBA to the encoder's YUV 4:2:0 layout, whatever its strides are. */
    private fun fill(image: Image, rgba: ByteArray) {
        val (yPlane, uPlane, vPlane) = image.planes
        val yBuf = yPlane.buffer
        val uBuf = uPlane.buffer
        val vBuf = vPlane.buffer
        for (y in 0 until height) {
            var p = y * width * 4
            var yPos = y * yPlane.rowStride
            var uPos = (y / 2) * uPlane.rowStride
            var vPos = (y / 2) * vPlane.rowStride
            for (x in 0 until width) {
                val r = rgba[p].toInt() and 0xFF
                val g = rgba[p + 1].toInt() and 0xFF
                val b = rgba[p + 2].toInt() and 0xFF
                p += 4
                yBuf.put(yPos, (((66 * r + 129 * g + 25 * b + 128) shr 8) + 16).toByte())
                yPos += yPlane.pixelStride
                if (y and 1 == 0 && x and 1 == 0) {
                    uBuf.put(uPos, (((-38 * r - 74 * g + 112 * b + 128) shr 8) + 128).toByte())
                    vBuf.put(vPos, (((112 * r - 94 * g - 18 * b + 128) shr 8) + 128).toByte())
                    uPos += uPlane.pixelStride
                    vPos += vPlane.pixelStride
                }
            }
        }
    }
}
