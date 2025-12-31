package com.imgdemo

import android.net.Uri
import android.os.Bundle;
import com.facebook.react.ReactActivity
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.Check
import androidx.compose.ui.res.stringResource
import com.facebook.react.ReactActivityDelegate
import com.facebook.react.defaults.DefaultNewArchitectureEntryPoint.fabricEnabled
import com.facebook.react.defaults.DefaultReactActivityDelegate
import kotlinx.coroutines.CancellationException
import ly.img.editor.ApparelEditor
import ly.img.editor.DesignEditor
import ly.img.editor.DismissVideoExportEvent
import ly.img.editor.EditorConfiguration
import ly.img.editor.EngineConfiguration
import ly.img.editor.core.component.NavigationBar
import ly.img.editor.PhotoEditor
import ly.img.editor.PostcardEditor
import ly.img.editor.VideoEditor
import ly.img.editor.core.library.AssetLibrary
import ly.img.editor.core.library.AssetType
import ly.img.editor.core.library.LibraryCategory
import ly.img.editor.core.library.LibraryContent
import ly.img.editor.core.library.addSection
import ly.img.editor.core.library.data.AssetSourceType
import ly.img.editor.reactnative.module.IMGLYEditorModule
import ly.img.editor.reactnative.module.builder.Builder
import ly.img.editor.reactnative.module.builder.EditorBuilder
import ly.img.editor.reactnative.module.builder.EditorBuilderDefaults
import ly.img.editor.reactnative.module.builder.EditorBuilderResult
import ly.img.editor.reactnative.module.model.EditorPreset
import ly.img.editor.reactnative.module.model.EditorSettings
import ly.img.editor.reactnative.module.model.EditorSourceType
import ly.img.editor.core.component.rememberTogglePreviewMode
import ly.img.editor.core.component.rememberPreviousPage
import ly.img.editor.core.component.rememberCloseEditor
import ly.img.editor.core.component.rememberNextPage
import ly.img.editor.core.component.rememberExport
import ly.img.editor.core.component.rememberUndo
import ly.img.editor.core.component.rememberRedo
import ly.img.editor.rememberForApparel
import ly.img.editor.rememberForDesign
import ly.img.editor.rememberForPhoto
import ly.img.editor.rememberForPostcard
import ly.img.editor.rememberForVideo
import ly.img.engine.MimeType

class MainActivity : ReactActivity() {

  /**
   * Returns the name of the main component registered from JavaScript. This is used to schedule
   * rendering of the component.
   */
  override fun getMainComponentName(): String = "IMGDemo"

  override fun onCreate(savedInstanceState: Bundle?) {
    super.onCreate(null)
  }

  /**
   * Returns the instance of the [ReactActivityDelegate]. We use [DefaultReactActivityDelegate]
   * which allows you to enable New Architecture with a single boolean flags [fabricEnabled]
   */
  override fun createReactActivityDelegate(): ReactActivityDelegate =
      DefaultReactActivityDelegate(this, mainComponentName, fabricEnabled)

  override fun onStart() {
    super.onStart()
    IMGLYEditorModule.builderClosure = { preset, metadata ->
      when (preset) {
        EditorPreset.APPAREL -> {
          builderOrCustom({ EditorBuilder.apparel() }, {
            EditorBuilder.custom {
              CustomApparelEditor(settings, result, metadata, onClose)
            }
          }, metadata)
        }

        EditorPreset.POSTCARD -> {
          builderOrCustom({ EditorBuilder.postcard() }, {
            EditorBuilder.custom {
              CustomPostcardEditor(settings, result, metadata, onClose)
            }
          }, metadata)
        }

        EditorPreset.PHOTO -> {
          builderOrCustom({ EditorBuilder.photo() }, {
            EditorBuilder.custom {
              CustomPhotoEditor(settings, result, metadata, onClose)
            }
          }, metadata)
        }

        EditorPreset.DESIGN -> {
          builderOrCustom({ EditorBuilder.design() }, {
            EditorBuilder.custom {
              CustomDesignEditor(settings, result, metadata, onClose)
            }
          }, metadata)
        }

        EditorPreset.VIDEO -> {
          builderOrCustom({ EditorBuilder.video() }, {
            EditorBuilder.custom {
              CustomVideoEditor(settings, result, metadata, onClose)
            }
          }, metadata)
        }

        null -> {
          builderOrCustom({ EditorBuilder.design() }, {
            EditorBuilder.custom {
              CustomDesignEditor(settings, result, metadata, onClose)
            }
          }, metadata)
        }
      }
    }
  }

  override fun onDestroy() {
    super.onDestroy()

    IMGLYEditorModule.builderClosure = null
  }

  @Composable
  fun CustomApparelEditor(
    settings: EditorSettings,
    result: EditorBuilderResult,
    metadata: Map<String, Any>?,
    onClose: (Throwable?) -> Unit,
  ) {
    val engineConfiguration = EngineConfiguration.remember(
      license = settings.license,
      baseUri = Uri.parse(settings.baseUri),
      userId = settings.userId,
      onCreate = {
        EditorBuilderDefaults.onCreate(
          engine = editorContext.engine,
          eventHandler = editorContext.eventHandler,
          settings = settings,
          defaultScene = EngineConfiguration.defaultApparelSceneUri,
        )
      },
      onExport = {
        val export = EditorBuilderDefaults.onExport(
          engine = editorContext.engine,
          eventHandler = editorContext.eventHandler,
          mimeType = MimeType.PDF,
        )
        result(Result.success(export))
      },
    )

    val editorConfiguration = EditorConfiguration.rememberForApparel(
      navigationBar = {
        NavigationBar.remember(
          listBuilder = NavigationBar.ListBuilder.remember {
            aligned(alignment = Alignment.Start) {
              add { NavigationBar.Button.rememberCloseEditor() }
            }
            aligned(alignment = Alignment.End) {
              add { NavigationBar.Button.rememberUndo() }
              add { NavigationBar.Button.rememberRedo() }
              add {
                NavigationBar.Button.rememberExport(
                  vectorIcon = { Icons.Filled.Check }
                )
              }
            }
          }
        )
      },
    )

    ApparelEditor(engineConfiguration = engineConfiguration, editorConfiguration = editorConfiguration) {
      onClose(it)
    }
  }

  @Composable
  fun CustomDesignEditor(
    settings: EditorSettings,
    result: EditorBuilderResult,
    metadata: Map<String, Any>?,
    onClose: (Throwable?) -> Unit,
  ) {
    val engineConfiguration = EngineConfiguration.remember(
      license = settings.license,
      baseUri = Uri.parse(settings.baseUri),
      userId = settings.userId,
      onCreate = {
        EditorBuilderDefaults.onCreate(
          engine = editorContext.engine,
          eventHandler = editorContext.eventHandler,
          settings = settings,
          defaultScene = EngineConfiguration.defaultDesignSceneUri,
        )
      },
      onExport = {
        val export = EditorBuilderDefaults.onExport(
          engine = editorContext.engine,
          eventHandler = editorContext.eventHandler,
          mimeType = MimeType.PDF,
        )
        result(Result.success(export))
      },
    )

    val editorConfiguration = EditorConfiguration.rememberForDesign(
      navigationBar = {
        NavigationBar.remember(
          listBuilder = NavigationBar.ListBuilder.remember {
            aligned(alignment = Alignment.Start) {
              add { NavigationBar.Button.rememberCloseEditor() }
            }
            aligned(alignment = Alignment.End) {
              add { NavigationBar.Button.rememberUndo() }
              add { NavigationBar.Button.rememberRedo() }
              add {
                NavigationBar.Button.rememberExport(
                  vectorIcon = { Icons.Filled.Check }
                )
              }
            }
          }
        )
      },
    )

    DesignEditor(engineConfiguration = engineConfiguration, editorConfiguration = editorConfiguration) {
      onClose(it)
    }
  }

  @Composable
  fun CustomPhotoEditor(
    settings: EditorSettings,
    result: EditorBuilderResult,
    metadata: Map<String, Any>?,
    onClose: (Throwable?) -> Unit,
  ) {
    val engineConfiguration = EngineConfiguration.remember(
      license = settings.license,
      baseUri = Uri.parse(settings.baseUri),
      userId = settings.userId,
      onCreate = {
        EditorBuilderDefaults.onCreate(
          engine = editorContext.engine,
          eventHandler = editorContext.eventHandler,
          settings = settings,
          defaultScene = EditorBuilderDefaults.defaultPhotoUri,
          sourceType = EditorSourceType.IMAGE,
        )
      },
      onExport = {
        val export = EditorBuilderDefaults.onExport(
          engine = editorContext.engine,
          eventHandler = editorContext.eventHandler,
          mimeType = MimeType.PNG,
        )
        result(Result.success(export))
      },
    )

    val editorConfiguration = EditorConfiguration.rememberForPhoto(
      navigationBar = {
        NavigationBar.remember(
          listBuilder = NavigationBar.ListBuilder.remember {
            aligned(alignment = Alignment.Start) {
              add { NavigationBar.Button.rememberCloseEditor() }
            }
            aligned(alignment = Alignment.End) {
              add { NavigationBar.Button.rememberUndo() }
              add { NavigationBar.Button.rememberRedo() }
              add {
                NavigationBar.Button.rememberExport(
                  vectorIcon = { Icons.Filled.Check }
                )
              }
            }
          }
        )
      },
    )

    PhotoEditor(engineConfiguration = engineConfiguration, editorConfiguration = editorConfiguration) {
      onClose(it)
    }
  }

  @Composable
  fun CustomPostcardEditor(
    settings: EditorSettings,
    result: EditorBuilderResult,
    metadata: Map<String, Any>?,
    onClose: (Throwable?) -> Unit,
  ) {
    val engineConfiguration = EngineConfiguration.remember(
      license = settings.license,
      baseUri = Uri.parse(settings.baseUri),
      userId = settings.userId,
      onCreate = {
        EditorBuilderDefaults.onCreate(
          engine = editorContext.engine,
          eventHandler = editorContext.eventHandler,
          settings = settings,
          defaultScene = EngineConfiguration.defaultPostcardSceneUri,
        )
      },
      onExport = {
        val export = EditorBuilderDefaults.onExport(
          engine = editorContext.engine,
          eventHandler = editorContext.eventHandler,
          mimeType = MimeType.PDF,
        )
        result(Result.success(export))
      },
    )

    val editorConfiguration = EditorConfiguration.rememberForPostcard(
      navigationBar = {
        NavigationBar.remember(
          listBuilder = NavigationBar.ListBuilder.remember {
            aligned(alignment = Alignment.Start) {
              add { NavigationBar.Button.rememberCloseEditor() }
              add {
                NavigationBar.Button.rememberPreviousPage()
              }
            }

            aligned(alignment = Alignment.CenterHorizontally) {
              add { NavigationBar.Button.rememberUndo() }
              add { NavigationBar.Button.rememberRedo() }
              add { NavigationBar.Button.rememberTogglePreviewMode() }
            }

            aligned(alignment = Alignment.End) {
              add {
                NavigationBar.Button.rememberNextPage()
              }
              add {
                NavigationBar.Button.rememberExport(
                  vectorIcon = { Icons.Filled.Check }
                )
              }
            }
          }
        )
      }
    )

    PostcardEditor(engineConfiguration = engineConfiguration, editorConfiguration = editorConfiguration) {
      onClose(it)
    }
  }

  @Composable
  fun CustomVideoEditor(
    settings: EditorSettings,
    result: EditorBuilderResult,
    metadata: Map<String, Any>?,
    onClose: (Throwable?) -> Unit,
  ) {
    val engineConfiguration = EngineConfiguration.remember(
      license = settings.license,
      baseUri = Uri.parse(settings.baseUri),
      userId = settings.userId,
      onCreate = {
        EditorBuilderDefaults.onCreate(
          engine = editorContext.engine,
          eventHandler = editorContext.eventHandler,
          settings = settings,
          defaultScene = EngineConfiguration.defaultPostcardSceneUri,
        )
      },
      onExport = {
        try {
//          val minimumDuration = metadata?.get("minimumDuration")
//          val maximumDuration = metadata?.get("maximumDuration")
//
//          if (minimumDuration && maximumDuration) {
//
//          }
          val export = EditorBuilderDefaults.onExportVideo(
            engine = editorContext.engine,
            eventHandler = editorContext.eventHandler,
            mimeType = MimeType.MP4,
          )
          result(Result.success(export))
        } catch (e: Exception) {
          if (e !is CancellationException) {
            result(Result.failure(e))
          } else {
            editorContext.eventHandler.send(DismissVideoExportEvent)
          }
        }
      },
    )

    val editorConfiguration = EditorConfiguration.rememberForVideo(
      navigationBar = {
        NavigationBar.remember(
          listBuilder = NavigationBar.ListBuilder.remember {
            aligned(alignment = Alignment.Start) {
              add { NavigationBar.Button.rememberCloseEditor() }
            }
            aligned(alignment = Alignment.End) {
              add { NavigationBar.Button.rememberUndo() }
              add { NavigationBar.Button.rememberRedo() }
              add {
                NavigationBar.Button.rememberExport(
                  vectorIcon = { Icons.Filled.Check }
                )
              }
            }
          }
        )
      },
    )

    VideoEditor(engineConfiguration = engineConfiguration, editorConfiguration = editorConfiguration) {
      onClose(it)
    }
  }

  private inline fun builderOrCustom(
    defaultBuilder: () -> Builder,
    customBuilder: () -> Builder,
    metadata: Map<String, Any>?,
  ): Builder {
    if (metadata?.get("custom") == true) {
      return customBuilder()
    }
    return defaultBuilder()
  }

}
