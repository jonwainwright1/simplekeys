// Audio-only ScreenCaptureKit helper. stdout is mono Float32 PCM; stderr is diagnostics.
import Foundation
import ScreenCaptureKit
import CoreMedia
import CoreAudio

func diagnostic(_ message: String) {
    FileHandle.standardError.write(Data((message + "\n").utf8))
}

final class AudioSink: NSObject, SCStreamOutput, SCStreamDelegate {
    let rate: Double
    init(rate: Double) { self.rate = rate }

    func stream(_ stream: SCStream, didOutputSampleBuffer sample: CMSampleBuffer,
                of type: SCStreamOutputType) {
        guard type == .audio, sample.isValid,
              let description = sample.formatDescription,
              let format = CMAudioFormatDescriptionGetStreamBasicDescription(description) else { return }
        guard format.pointee.mFormatID == kAudioFormatLinearPCM,
              format.pointee.mFormatFlags & kAudioFormatFlagIsFloat != 0,
              format.pointee.mBitsPerChannel == 32,
              format.pointee.mChannelsPerFrame == 1,
              format.pointee.mSampleRate == rate else {
            diagnostic("Unsupported native PCM format; expected mono Float32 at requested rate.")
            exit(2)
        }
        do {
            try sample.withAudioBufferList { buffers, _ in
                for buffer in buffers {
                    if let data = buffer.mData, buffer.mDataByteSize > 0 {
                        try FileHandle.standardOutput.write(contentsOf:
                            Data(bytes: data, count: Int(buffer.mDataByteSize)))
                    }
                }
            }
        } catch {
            diagnostic("Native audio output stopped: \(error)")
            exit(2)
        }
    }

    func stream(_ stream: SCStream, didStopWithError error: Error) {
        diagnostic("Native capture stopped: \(error)")
        exit(2)
    }
}

@main struct Capture {
    static func main() async {
        do {
            let args = CommandLine.arguments
            let bundle = args.count > 1 ? args[1] : "com.blizzard.worldofwarcraft"
            let rate = args.count > 2 ? Int(args[2]) ?? 48000 : 48000
            let content = try await SCShareableContent.excludingDesktopWindows(false,
                                                                               onScreenWindowsOnly: false)
            guard let display = content.displays.first else {
                throw NSError(domain: "NativeCapture", code: 1,
                              userInfo: [NSLocalizedDescriptionKey: "No display is available."])
            }
            let apps = content.applications.filter { $0.bundleIdentifier == bundle }
            guard !apps.isEmpty else {
                throw NSError(domain: "NativeCapture", code: 2,
                              userInfo: [NSLocalizedDescriptionKey: "Open WoW before starting capture; app not found: \(bundle)"])
            }
            let filter = SCContentFilter(display: display, including: apps, exceptingWindows: [])
            let configuration = SCStreamConfiguration()
            configuration.capturesAudio = true
            configuration.excludesCurrentProcessAudio = true
            configuration.sampleRate = rate
            configuration.channelCount = 1
            configuration.width = 2
            configuration.height = 2
            configuration.minimumFrameInterval = CMTime(value: 1, timescale: 1)
            let sink = AudioSink(rate: Double(rate))
            let stream = SCStream(filter: filter, configuration: configuration, delegate: sink)
            // No screen output is attached, and no images or recordings are saved.
            try stream.addStreamOutput(sink, type: .audio,
                                       sampleHandlerQueue: DispatchQueue(label: "audio.capture"))
            try await stream.startCapture()
            diagnostic("Native capture started for \(bundle), \(rate) Hz mono; no virtual audio driver.")
            while true { try await Task.sleep(nanoseconds: 1_000_000_000) }
        } catch {
            diagnostic("Native capture failed: \(error.localizedDescription)\nAllow the capture host in System Settings > Privacy & Security > Screen & System Audio Recording, then retry.")
            exit(1)
        }
    }
}
