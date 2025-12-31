import IMGLYApparelEditor
import IMGLYDesignEditor
import IMGLYEditorModule
import IMGLYEngine
import IMGLYPhotoEditor
import IMGLYPostcardEditor
import IMGLYVideoEditor
import SwiftUI

/// A typealias for `EditorBuilder.EditorBuilderResult` for convenient usage.
typealias EditorBuilderResult = EditorBuilder.EditorBuilderResult

/// Manages the editor customizations.
class Customizations: NSObject {
  /// Applies the customizations.
  static func apply() {
    /// Returns a custom or default editor based on the metadata.
    /// - Parameters:
    ///   - defaultEditor: The default editor.
    ///   - customEditor: The custom editor.
    ///   - metadata: The metadata used to determine which editor to use.
    /// - Returns: The corresponding `EditorBuilder.Builder`.
    func defaultOrCustomEditor(
      defaultEditor: @escaping EditorBuilder.Builder,
      customEditor: @escaping EditorBuilder.Builder,
      metadata: [String: Any]?,
    ) -> EditorBuilder.Builder {
      if let enabled = metadata?["custom"] as? Bool, enabled == true {
        customEditor
      } else {
        defaultEditor
      }
    }
    
    IMGLYEditorModuleSwiftAdapter.shared.builderClosure = { preset, metadata in
      switch preset {
      case .postcard:
        defaultOrCustomEditor(
          defaultEditor: EditorBuilder.postcard(),
          customEditor: EditorBuilder.custom { settings, _, metadata, result in
            CustomPostcardEditor(settings: settings, metadata: metadata, result: result)
          },
          metadata: metadata,
        )
      case .photo:
        defaultOrCustomEditor(
          defaultEditor: EditorBuilder.photo(),
          customEditor: EditorBuilder.custom { settings, _, metadata, result in
            CustomPhotoEditor(settings: settings, metadata: metadata, result: result)
          },
          metadata: metadata,
        )
      case .video:
        defaultOrCustomEditor(
          defaultEditor: EditorBuilder.video(),
          customEditor: EditorBuilder.custom { settings, _, metadata, result in
            CustomVideoEditor(settings: settings, metadata: metadata, result: result)
          },
          metadata: metadata,
        )
      case .design:
        defaultOrCustomEditor(
          defaultEditor: EditorBuilder.design(),
          customEditor: EditorBuilder.custom { settings, _, metadata, result in
            CustomDesignEditor(settings: settings, metadata: metadata, result: result)
          },
          metadata: metadata,
        )
      case .apparel:
        defaultOrCustomEditor(
          defaultEditor: EditorBuilder.apparel(),
          customEditor: EditorBuilder.custom { settings, _, metadata, result in
            CustomApparelEditor(settings: settings, metadata: metadata, result: result)
          },
          metadata: metadata,
        )
      case nil:
        EditorBuilder.custom { settings, _, metadata, result in
          CustomDesignEditor(settings: settings, metadata: metadata, result: result)
        }
      }
    }
  }
}

// MARK: - Custom Editors

/// An extension  containig the custom editor implementations.
extension Customizations {
  /// Derives `EngineSettings` for a given `EditorSettings`.
  /// - Parameters:
  ///   - settings: The `EditorSettings` to derive the settings from.
  /// - Returns: The derived `EngineSettings`.
  private static func engineSettings(for settings: EditorSettings) -> EngineSettings {
    if let url = URL(string: settings.sceneBaseUri) {
      EngineSettings(license: settings.license, userID: settings.userId, baseURL: url)
    } else {
      EngineSettings(license: settings.license, userID: settings.userId)
    }
  }
  
  /// A custom design editor.
  private struct CustomDesignEditor: View {
    @Environment(\.dismiss) private var dismiss
    private let settings: EditorSettings
    private let result: EditorBuilderResult
    private let metadata: [String: Any]?
    
    init(settings: EditorSettings, metadata: [String: Any]?, result: @escaping EditorBuilderResult) {
      self.settings = settings
      self.metadata = metadata
      self.result = result
    }
    
    var body: some View {
      ModalEditor {
        DesignEditor(engineSettings(for: settings))
          .imgly.onCreate { engine in
            try await OnCreate.load(settings, defaultSource: DesignEditor.defaultScene)(engine)
          }
          .imgly.navigationBarItems { _ in
            NavigationBar.ItemGroup(placement: .topBarLeading) {
              NavigationBar.Buttons.closeEditor()
            }
            NavigationBar.ItemGroup(placement: .topBarTrailing) {
              NavigationBar.Buttons.undo()
              NavigationBar.Buttons.redo()
              NavigationBar.Buttons.export(
                label: { _ in Image(systemName: "checkmark") },
              )
            }
          }
          .imgly.onExport { engine, _ in
            do {
              let editorResult = try await OnExport.export(engine, .pdf)
              result(.success(editorResult))
            } catch {
              result(.failure(error))
            }
          }
      }
      dismissLabel: { Label("Back", systemImage: "arrow.backward") }
      onDismiss: { cancelled in
        if cancelled {
          result(.success(nil))
          dismiss()
        } else {
          result(.failure("Export failed."))
        }
      }
    }
  }
  
  /// A custom apparel editor.
  private struct CustomApparelEditor: View {
    @Environment(\.dismiss) private var dismiss
    private let settings: EditorSettings
    private let result: EditorBuilderResult
    private let metadata: [String: Any]?
    
    init(settings: EditorSettings, metadata: [String: Any]?, result: @escaping EditorBuilderResult) {
      self.settings = settings
      self.metadata = metadata
      self.result = result
    }
    
    var body: some View {
      ModalEditor {
        ApparelEditor(engineSettings(for: settings))
          .imgly.onCreate { engine in
            try await OnCreate.load(settings, defaultSource: ApparelEditor.defaultScene)(engine)
          }
          .imgly.navigationBarItems { _ in
            NavigationBar.ItemGroup(placement: .topBarLeading) {
              NavigationBar.Buttons.closeEditor()
            }
            NavigationBar.ItemGroup(placement: .topBarTrailing) {
              NavigationBar.Buttons.undo()
              NavigationBar.Buttons.redo()
              NavigationBar.Buttons.export(
                label: { _ in Image(systemName: "checkmark") },
              )
            }
          }
          .imgly.onExport { engine, _ in
            do {
              let editorResult = try await OnExport.export(engine, .pdf)
              result(.success(editorResult))
            } catch {
              result(.failure(error))
            }
          }
      }
      dismissLabel: { Label("Back", systemImage: "arrow.backward") }
      onDismiss: { cancelled in
        if cancelled {
          result(.success(nil))
          dismiss()
        } else {
          result(.failure("Export failed."))
        }
      }
    }
  }
  
  /// A custom photo editor.
  private struct CustomPhotoEditor: View {
    @Environment(\.dismiss) private var dismiss
    private let settings: EditorSettings
    private let result: EditorBuilderResult
    private let metadata: [String: Any]?
    
    init(settings: EditorSettings, metadata: [String: Any]?, result: @escaping EditorBuilderResult) {
      self.settings = settings
      self.metadata = metadata
      self.result = result
    }
    
    var body: some View {
      ModalEditor {
        PhotoEditor(engineSettings(for: settings))
          .imgly.onCreate { engine in
            try await OnCreate.load(settings, defaultSource: PhotoEditor.defaultImage)(engine)
          }
          .imgly.navigationBarItems { _ in
            NavigationBar.ItemGroup(placement: .topBarLeading) {
              NavigationBar.Buttons.closeEditor()
            }
            NavigationBar.ItemGroup(placement: .topBarTrailing) {
              NavigationBar.Buttons.undo()
              NavigationBar.Buttons.redo()
              NavigationBar.Buttons.export(
                label: { _ in Image(systemName: "checkmark") },
              )
            }
          }
          .imgly.onExport { engine, _ in
            do {
              let editorResult = try await OnExport.export(engine, .png)
              result(.success(editorResult))
            } catch {
              result(.failure(error))
            }
          }
      }
      dismissLabel: { Label("Back", systemImage: "arrow.backward") }
      onDismiss: { cancelled in
        if cancelled {
          result(.success(nil))
          dismiss()
        } else {
          result(.failure("Export failed."))
        }
      }
    }
  }
  
  /// A custom video editor.
  private struct CustomVideoEditor: View {
    @Environment(\.dismiss) private var dismiss
    @State private var showToast: Bool = false
    @State private var toastMessage: String = ""
    private let settings: EditorSettings
    private let result: EditorBuilderResult
    private let metadata: [String: Any]?
    
    init(settings: EditorSettings, metadata: [String: Any]?, result: @escaping EditorBuilderResult) {
      self.settings = settings
      self.metadata = metadata
      self.result = result
    }
    
    var body: some View {
      ModalEditor {
        VideoEditor(engineSettings(for: settings))
          .imgly.onCreate { engine in
            try await OnCreate.load(settings, defaultSource: VideoEditor.defaultScene)(engine)
          }
          .imgly.navigationBarItems { _ in
            NavigationBar.ItemGroup(placement: .topBarLeading) {
              NavigationBar.Buttons.closeEditor()
            }
            NavigationBar.ItemGroup(placement: .topBarTrailing) {
              NavigationBar.Buttons.undo()
              NavigationBar.Buttons.redo()
              NavigationBar.Buttons.export(
                label: { _ in Image(systemName: "checkmark") },
              )
            }
          }
          .imgly.onExport { engine, eventHandler in
            do {
              if let minSeconds = metadata?["minimumDuration"] as? Double,
                 let maxSeconds = metadata?["maximumDuration"] as? Double {
                if showToast { return }
                guard let _ = try engine.scene.getCurrentPage() else { return }
                
                // Find a video-containing graphic block
                let graphics = try engine.block.find(byType: .graphic)
                let videoBlock = try graphics.first(where: { id in
                  let fill = try engine.block.getFill(id)
                  return try engine.block.supportsTrim(fill)
                })
                
                if let videoBlock {
                  let fill = try engine.block.getFill(videoBlock)
                  
                  try await engine.block.forceLoadAVResource(fill) // required before reading metadata
                  let trimLength = try engine.block.getTrimLength(fill)
                  
                  guard trimLength >= minSeconds && trimLength <= maxSeconds else {
                    let length = String(format: "%.2f", trimLength)
                    toastMessage = "Video must be between \(minSeconds)s and \(maxSeconds)s. Current: \(length)s"
                    showToast = true
                    return
                  }
                }
              }
              
              let editorResult = try await OnExport.exportVideo(engine, eventHandler, .mp4)
              result(.success(editorResult))
            } catch {
              result(.failure(error))
            }
          }
      }
      dismissLabel: { Label("Back", systemImage: "arrow.backward") }
      onDismiss: { cancelled in
        if cancelled {
          result(.success(nil))
          dismiss()
        } else {
          result(.failure("Export failed."))
        }
      }
      .toast(isPresented: $showToast, message: toastMessage)
    }
  }
  
  /// A custom postcard editor.
  private struct CustomPostcardEditor: View {
    @Environment(\.dismiss) private var dismiss
    private let settings: EditorSettings
    private let result: EditorBuilderResult
    private let metadata: [String: Any]?
    
    init(settings: EditorSettings, metadata: [String: Any]?, result: @escaping EditorBuilderResult) {
      self.settings = settings
      self.metadata = metadata
      self.result = result
    }
    
    var body: some View {
      ModalEditor {
        PostcardEditor(engineSettings(for: settings))
          .imgly.onCreate { engine in
            // Add Local Assets
            let bundleURL = Bundle.main.url(forResource: "IMGLYAssets", withExtension: "bundle")!
            try await engine.addDefaultAssetSources(baseURL: bundleURL)
            try await engine.addDemoAssetSources(sceneMode: engine.scene.getMode(),
                                                 withUploadAssetSources: true)
            try await engine.asset.addSource(TextAssetSource(engine: engine))
            
            try await OnCreate.load(settings, settings.source?.type ?? .image, defaultSource: PostcardEditor.defaultScene)(engine)
          }
          .imgly.navigationBarItems { _ in
            NavigationBar.ItemGroup(placement: .topBarLeading) {
              NavigationBar.Buttons.closeEditor()
              NavigationBar.Buttons.previousPage(
                label: { _ in NavigationLabel("Design", direction: .backward) },
              )
            }
            NavigationBar.ItemGroup(placement: .principal) {
              NavigationBar.Buttons.undo()
              NavigationBar.Buttons.redo()
              NavigationBar.Buttons.togglePreviewMode()
            }
            NavigationBar.ItemGroup(placement: .topBarTrailing) {
              NavigationBar.Buttons.nextPage(
                label: { _ in NavigationLabel("Write", direction: .forward) },
              )
              NavigationBar.Buttons.export(
                label: { _ in Image(systemName: "checkmark") },
              )
            }
          }
          .imgly.onExport { engine, _ in
            do {
              let editorResult = try await OnExport.export(engine, .pdf)
              result(.success(editorResult))
            } catch {
              result(.failure(error))
            }
          }
      }
      dismissLabel: { Label("Back", systemImage: "arrow.backward") }
      onDismiss: { cancelled in
        if cancelled {
          result(.success(nil))
          dismiss()
        } else {
          result(.failure("Export failed."))
        }
      }
    }
  }
}

// Toast Messages
enum ToastStyle {
  case success
  case error
  case warning
  case info
  
  var backgroundColor: SwiftUI.Color {
    switch self {
    case .success: return .green
    case .error: return .red
    case .warning: return .orange
    case .info: return .black
    }
  }
  
  var icon: String {
    switch self {
    case .success: return "checkmark.circle.fill"
    case .error: return "xmark.circle.fill"
    case .warning: return "exclamationmark.triangle.fill"
    case .info: return "info.circle.fill"
    }
  }
}

struct ToastView: View {
  let message: String
  let style: ToastStyle
  
  var body: some View {
    HStack(spacing: 10) {
      Image(systemName: style.icon)
        .foregroundColor(.white)
      
      Text(message)
        .foregroundColor(.white)
        .font(.subheadline)
        .multilineTextAlignment(.leading)
    }
    .padding(.horizontal, 16)
    .padding(.vertical, 12)
    .background(style.backgroundColor.opacity(0.9))
    .cornerRadius(12)
    .shadow(radius: 6)
    .padding(.horizontal, 20)
  }
}

extension View {
  func toast(
    isPresented: Binding<Bool>,
    message: String,
    style: ToastStyle = .warning,
    duration: Double = 3.0
  ) -> some View {
    self.overlay(
      VStack {
        if isPresented.wrappedValue {
          ToastView(message: message, style: style)
            .transition(.move(edge: .top).combined(with: .opacity))
            .onAppear {
              DispatchQueue.main.asyncAfter(deadline: .now() + duration) {
                                              isPresented.wrappedValue = false
                                          }
            }
        }
        Spacer()
      }
        .padding(.top, 10)
    )
    .animation(.easeInOut, value: isPresented.wrappedValue)
  }
}
