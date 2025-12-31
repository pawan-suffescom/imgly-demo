import React, { useState } from 'react';
import { View, Text, TouchableOpacity, Image } from 'react-native';
import { StyleSheet, useUnistyles } from 'react-native-unistyles';
import { BackgroundGradient } from '../components/BackgroundGradient';
import { sizeStyles } from '../theme/sizeStyles';
import { AppStackScreenProps } from '../AppStack';

type Props = AppStackScreenProps<'Home'>;

const HomeScreen = (props: Props) => {
  const [_, setState] = useState(0);
  const {
    theme: { colors },
  } = useUnistyles();

  const openImagePicker = () => {
    props.navigation.navigate('AddModal');
  };

  return (
    <View style={styles.container}>
      <BackgroundGradient colors={[colors.primaryDimmed, colors.background]} />
      <View style={styles.main}>
        <Text style={[styles.heading, sizeStyles.xl]}>IMG Demo</Text>
        <TouchableOpacity style={styles.button} onPress={openImagePicker}>
          <BackgroundGradient />
          <Text style={[styles.buttonText, sizeStyles.sm]}>Get Started</Text>
        </TouchableOpacity>
        <Text style={[styles.heading, sizeStyles.lg]}>Edited Images</Text>
        {props.route.params.editedMedia ? (
          <>
            <Image
              style={styles.image}
              source={{ uri: props.route.params.editedMedia?.artifact }}
            />
            <Text
              onPress={() => setState(s => s + 1)}
              style={[styles.issueBtn, sizeStyles.sm]}
            >
              Click to get Issue
            </Text>
          </>
        ) : (
          <Text style={sizeStyles.sm}>
            No edited images/videos yet. Click "Get Started" to edit one.
          </Text>
        )}
      </View>
    </View>
  );
};

const styles = StyleSheet.create((theme, rt) => ({
  container: {
    flex: 1,
    backgroundColor: theme.colors.background,
  },
  main: {
    flex: 1,
    padding: 16,
    marginTop: rt.insets.top,
    marginBottom: rt.insets.bottom,
  },
  heading: {
    fontWeight: 'bold',
  },
  button: {
    borderRadius: 8,
    overflow: 'hidden',
    marginVertical: 20,
    paddingVertical: 12,
    paddingHorizontal: 24,
  },
  buttonText: {
    fontWeight: '600',
    textAlign: 'center',
    color: theme.colors.background,
  },
  image: {
    width: 180,
    height: 180,
  },
  issueBtn: {
    marginTop: 16,
    textAlign: 'center',
    color: theme.colors.primary,
  },
}));

export default HomeScreen;
