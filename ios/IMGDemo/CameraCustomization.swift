import IMGLYEngine
import IMGLYCameraModule
import IMGLYCamera
import SwiftUI

/// A typealias for `CameraBuilder.CameraBuilderResult` for convenient usage.
typealias CameraBuilderResult = CameraBuilder.CameraBuilderResult

/// Manages the editor customizations.
class CameraCustomization: NSObject {
  /// Applies the customizations.
  static func apply() {
    IMGLYCameraModuleSwiftAdapter.shared.cameraBuilderClosure = { metadata in
      // Make decisions based on your own metadata.
      if metadata?["custom"] as? Bool == true {
        // Return your custom camera.
        CameraBuilder.custom { settings, url, metadata, result in
          CustomCamera(settings: settings, url: url, metadata: metadata, result: result)
        }
      } else {
        // Return a custom or prebuilt camera.
        CameraBuilder.default()
      }
    }
  }
}

// MARK: - Custom Camera

extension CameraCustomization {
  private struct CustomCamera: View {
    private let settings: CameraSettings
    private let result: CameraBuilderResult
    private let metadata: [String: Any]?
    private let url: URL?
    private let onDismiss: (Result<IMGLYCamera.CameraResult, CameraError>) -> Void
    
    init(settings: CameraSettings, url: URL? = nil, metadata: [String: Any]?, result: @escaping CameraBuilderResult) {
      self.settings = settings
      self.metadata = metadata
      self.result = result
      self.url = url
      
      onDismiss = { cameraResult in
        switch cameraResult {
        case let .success(.reaction(video: recording, reaction: reaction)):
          let reaction = CameraReaction(video: recording, recordings: reaction)
          result(.success(CameraResult(reaction: reaction)))
        case let .success(.recording(recording)):
          let recording = CameraRecording(recordings: recording)
          result(.success(CameraResult(recording: recording)))
        case let .failure(error):
          result(.failure(error))
        }
      }
    }
    
    var body: some View {
      let engineSettings = EngineSettings(license: settings.license, userID: settings.userId)
      let maximumDuration = metadata?["maximumDuration"] as? Double ?? .infinity
      let cameraConfig = CameraConfiguration(recordingColor: Color("tint"),
                                             highlightColor: Color("primary"),
                                             maxTotalDuration: maximumDuration,
                                             allowExceedingMaxDuration: false,
                                             allowModeSwitching: false)
      if let url {
        Camera(
          engineSettings,
          mode: .reaction(.vertical, video: url, positionsSwapped: false),
          onDismiss: onDismiss,
        )
      } else {
        Camera(engineSettings, config: cameraConfig, mode: .standard, onDismiss: onDismiss)
      }
    }
  }
}
