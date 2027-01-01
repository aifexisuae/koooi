import AVFoundation
import Accelerate
import CoreLocation
import Flutter
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  private var video: VideoFileWriter?
  private var places: PlaceNamer?

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "KoooiVideo") {
      video = VideoFileWriter(messenger: registrar.messenger())
    }
    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "KoooiPlace") {
      places = PlaceNamer(messenger: registrar.messenger())
    }
  }
}

/// Names a rough position with Apple's lookup, smallest area first. Dart
/// side: lib/data/place_namer.dart.
final class PlaceNamer {
  private let channel: FlutterMethodChannel

  init(messenger: FlutterBinaryMessenger) {
    channel = FlutterMethodChannel(name: "koooi/place", binaryMessenger: messenger)
    channel.setMethodCallHandler { call, result in
      guard call.method == "nameAt" else { return result(FlutterMethodNotImplemented) }
      guard let args = call.arguments as? [String: Any],
        let lat = args["lat"] as? Double,
        let lng = args["lng"] as? Double,
        let language = args["language"] as? String
      else { return result(FlutterError(code: "place", message: "arguments", details: nil)) }
      let geocoder = CLGeocoder()
      geocoder.reverseGeocodeLocation(
        CLLocation(latitude: lat, longitude: lng),
        preferredLocale: Locale(identifier: language)
      ) { [geocoder] marks, error in
        _ = geocoder  // Kept until the answer comes.
        DispatchQueue.main.async {
          if let mark = marks?.first {
            // Sea names are left out: they are often one name for a whole gulf.
            result([
              mark.subLocality ?? "", mark.locality ?? "", mark.administrativeArea ?? "",
              mark.country ?? "", mark.isoCountryCode ?? "",
            ])
          } else {
            result(FlutterError(code: "place", message: error?.localizedDescription, details: nil))
          }
        }
      }
    }
  }
}

/// Writes frames drawn by Flutter to an MP4 file (H.264, no sound) for the
/// trip video story. Dart side: lib/data/video_encoder.dart.
final class VideoFileWriter {
  private let channel: FlutterMethodChannel
  private let queue = DispatchQueue(label: "com.koooi.video")
  private var writer: AVAssetWriter?
  private var input: AVAssetWriterInput?
  private var adaptor: AVAssetWriterInputPixelBufferAdaptor?
  private var width = 0
  private var height = 0
  private var fps: Int32 = 30
  private var frame: Int64 = 0

  private struct Failure: Error { let message: String }

  init(messenger: FlutterBinaryMessenger) {
    channel = FlutterMethodChannel(name: "koooi/video", binaryMessenger: messenger)
    channel.setMethodCallHandler { [weak self] call, result in
      self?.handle(call, result)
    }
  }

  private func handle(_ call: FlutterMethodCall, _ result: @escaping FlutterResult) {
    // The screen must stay on: iOS stops drawing when the phone locks.
    switch call.method {
    case "start": UIApplication.shared.isIdleTimerDisabled = true
    case "finish", "cancel": UIApplication.shared.isIdleTimerDisabled = false
    default: break
    }
    queue.async {
      func reply(_ value: Any?) { DispatchQueue.main.async { result(value) } }
      do {
        switch call.method {
        case "start":
          try self.start(call.arguments as? [String: Any] ?? [:])
          reply(nil)
        case "frame":
          guard let data = call.arguments as? FlutterStandardTypedData else {
            throw Failure(message: "no frame data")
          }
          try self.append(data.data)
          reply(nil)
        case "finish":
          guard let writer = self.writer else { throw Failure(message: "not started") }
          self.input?.markAsFinished()
          writer.finishWriting {
            let ok = writer.status == .completed
            let message = writer.error?.localizedDescription ?? "could not finish"
            reply(ok ? nil : FlutterError(code: "video", message: message, details: nil))
          }
          self.clear()
        case "cancel":
          if self.writer?.status == .writing { self.writer?.cancelWriting() }
          self.clear()
          reply(nil)
        default:
          reply(FlutterMethodNotImplemented)
        }
      } catch {
        let message = (error as? Failure)?.message ?? error.localizedDescription
        reply(FlutterError(code: "video", message: message, details: nil))
      }
    }
  }

  private func clear() {
    writer = nil
    input = nil
    adaptor = nil
  }

  private func start(_ args: [String: Any]) throws {
    guard let path = args["path"] as? String,
      let width = args["width"] as? Int,
      let height = args["height"] as? Int,
      let fps = args["fps"] as? Int,
      let bitrate = args["bitrate"] as? Int
    else { throw Failure(message: "bad arguments") }
    if writer?.status == .writing { writer?.cancelWriting() }
    clear()
    self.width = width
    self.height = height
    self.fps = Int32(fps)
    frame = 0

    let url = URL(fileURLWithPath: path)
    if FileManager.default.fileExists(atPath: path) {
      try FileManager.default.removeItem(at: url)
    }
    let writer = try AVAssetWriter(outputURL: url, fileType: .mp4)
    writer.shouldOptimizeForNetworkUse = true
    let input = AVAssetWriterInput(
      mediaType: .video,
      outputSettings: [
        AVVideoCodecKey: AVVideoCodecType.h264,
        AVVideoWidthKey: width,
        AVVideoHeightKey: height,
        AVVideoCompressionPropertiesKey: [
          AVVideoAverageBitRateKey: bitrate,
          AVVideoProfileLevelKey: AVVideoProfileLevelH264HighAutoLevel,
        ],
      ])
    input.expectsMediaDataInRealTime = false
    let adaptor = AVAssetWriterInputPixelBufferAdaptor(
      assetWriterInput: input,
      sourcePixelBufferAttributes: [
        kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_32BGRA,
        kCVPixelBufferWidthKey as String: width,
        kCVPixelBufferHeightKey as String: height,
      ])
    guard writer.canAdd(input) else { throw Failure(message: "video not supported") }
    writer.add(input)
    guard writer.startWriting() else {
      throw writer.error ?? Failure(message: "could not start")
    }
    writer.startSession(atSourceTime: .zero)
    self.writer = writer
    self.input = input
    self.adaptor = adaptor
  }

  private func append(_ rgba: Data) throws {
    guard let writer = writer, let input = input, let adaptor = adaptor,
      let pool = adaptor.pixelBufferPool
    else { throw Failure(message: "not started") }
    guard rgba.count == width * height * 4 else { throw Failure(message: "bad frame size") }
    while !input.isReadyForMoreMediaData {
      guard writer.status == .writing else {
        throw writer.error ?? Failure(message: "writer stopped")
      }
      Thread.sleep(forTimeInterval: 0.005)
    }
    var made: CVPixelBuffer?
    CVPixelBufferPoolCreatePixelBuffer(nil, pool, &made)
    guard let buffer = made else { throw Failure(message: "no pixel buffer") }
    CVPixelBufferLockBaseAddress(buffer, [])
    rgba.withUnsafeBytes { (raw: UnsafeRawBufferPointer) in
      var source = vImage_Buffer(
        data: UnsafeMutableRawPointer(mutating: raw.baseAddress!),
        height: vImagePixelCount(height), width: vImagePixelCount(width),
        rowBytes: width * 4)
      var target = vImage_Buffer(
        data: CVPixelBufferGetBaseAddress(buffer),
        height: vImagePixelCount(height), width: vImagePixelCount(width),
        rowBytes: CVPixelBufferGetBytesPerRow(buffer))
      // Flutter draws RGBA; the encoder takes BGRA.
      let order: [UInt8] = [2, 1, 0, 3]
      vImagePermuteChannels_ARGB8888(&source, &target, order, vImage_Flags(kvImageNoFlags))
    }
    CVPixelBufferUnlockBaseAddress(buffer, [])
    guard adaptor.append(buffer, withPresentationTime: CMTime(value: frame, timescale: fps))
    else { throw writer.error ?? Failure(message: "could not add frame") }
    frame += 1
  }
}
