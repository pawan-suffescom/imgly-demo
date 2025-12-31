import React from 'react';
import { View, Text, TouchableOpacity } from 'react-native';
import { StyleSheet } from 'react-native-unistyles';
import { sizeStyles } from '../theme/sizeStyles';
import { BackgroundGradient } from '../components/BackgroundGradient';
import ImageCropPicker, {
  ImageOrVideo,
  Options,
} from 'react-native-image-crop-picker';
import { AppStackScreenProps } from '../AppStack';
import IMGLYEditor, {
  EditorPreset,
  EditorSettingsModel,
  SourceType,
} from '@imgly/editor-react-native';
import { IMGLY_LICENSE_KEY } from '../config/imgly-licence';

export const normalizeSource = (source: string) => {
  if (source.startsWith('/')) {
    return 'file://' + source;
  }
  return source;
};

export function delay(ms: number) {
  return new Promise(resolve => setTimeout(resolve, ms));
}

type Props = AppStackScreenProps<'AddModal'>;

const AddModal = (props: Props) => {
  const options: Options = {
    width: 800,
    height: 800,
    cropping: false,
    mediaType: 'any',
    showCropFrame: false,
    showCropGuidelines: false,
    cropperCircleOverlay: false,
    compressVideoPreset: 'Passthrough',
    forceJpg: true,
    compressImageQuality: 1,
    avoidEmptySpaceAroundImage: false,

    // For Camera
    includeExif: true,
    useFrontCamera: true,

    // Android Only
    enableRotationGesture: true,
  };

  const openImagePicker = () => {
    ImageCropPicker.openCamera({
      ...options,
      cropperCircleOverlay: false,
      compressImageQuality: 0.8,
    }).then(onPicked);
  };

  const openGalleryPicker = () => {
    ImageCropPicker.openPicker({
      ...options,
      cropperCircleOverlay: false,
      compressImageQuality: 0.8,
    }).then(onPicked);
  };

  const onPicked = async (media: ImageOrVideo) => {
    props.navigation.goBack();
    await delay(500);
    const settings = new EditorSettingsModel({
      license: IMGLY_LICENSE_KEY,
      userId: 'test_user_001',
    });
    const type = media.mime.startsWith('video') ? 'video' : 'photo';
    const editedMedia = await IMGLYEditor.openEditor(
      settings,
      {
        source: normalizeSource(media.path),
        type: type === 'video' ? SourceType.VIDEO : SourceType.IMAGE,
      },
      type === 'video' ? EditorPreset.VIDEO : EditorPreset.PHOTO,
      { custom: true, maximumDuration: 120.0, minimumDuration: 5.0 },
    );
    props.navigation.navigate(
      'Home',
      { editedMedia },
      { merge: true, pop: true },
    );
  };

  return (
    <View style={styles.container}>
      <View style={styles.main}>
        <Text style={[styles.heading, sizeStyles.xl]}>Select Your Option</Text>
        <TouchableOpacity style={styles.button} onPress={openImagePicker}>
          <BackgroundGradient />
          <Text style={[styles.buttonText, sizeStyles.sm]}>OPEN CAMERA</Text>
        </TouchableOpacity>
        <TouchableOpacity style={styles.button} onPress={openGalleryPicker}>
          <BackgroundGradient />
          <Text style={[styles.buttonText, sizeStyles.sm]}>OPEN GALLERY</Text>
        </TouchableOpacity>
        <Text
          style={[styles.cancelText, sizeStyles.sm]}
          onPress={() => props.navigation.goBack()}
        >
          Cancel
        </Text>
      </View>
    </View>
  );
};

const styles = StyleSheet.create(theme => ({
  container: {
    flex: 1,
    justifyContent: 'center',
    backgroundColor: theme.colors.overlay,
  },
  main: {
    padding: 16,
    borderRadius: 12,
    marginHorizontal: 20,
    backgroundColor: theme.colors.background,
  },
  heading: {
    fontWeight: 'bold',
    textAlign: 'center',
  },
  button: {
    marginTop: 20,
    borderRadius: 8,
    overflow: 'hidden',
    paddingVertical: 12,
    paddingHorizontal: 24,
  },
  buttonText: {
    fontWeight: '600',
    textAlign: 'center',
    color: theme.colors.background,
  },
  cancelText: {
    marginTop: 16,
    textAlign: 'center',
    color: theme.colors.secondary,
  },
}));

export default AddModal;
