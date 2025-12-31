import {
  Canvas,
  LinearGradient,
  Rect,
  useCanvasRef,
  vec,
} from '@shopify/react-native-skia';
import { StyleSheet, useUnistyles } from 'react-native-unistyles';
import { PressableStateCallbackType, StyleProp, ViewStyle } from 'react-native';
import { useLayoutEffect, useState } from 'react';

export type GradientColors = [string, string];
export interface BackgroundGradientProps {
  pressableState?: PressableStateCallbackType;
  style?: StyleProp<ViewStyle>;
  colors?: GradientColors;
}

export const BackgroundGradient = (props: BackgroundGradientProps) => {
  const {
    theme: { colors: appColors },
    rt: { screen },
  } = useUnistyles();
  const {
    style: $styleOverride,
    colors = appColors.gradient as GradientColors,
    pressableState: state = { pressed: false },
  } = props;
  const ref = useCanvasRef();
  const [rect, setRect] = useState({ x: 0, y: 0, width: 0, height: 0 });
  useLayoutEffect(() => {
    ref.current?.measure((_x, _y, width, height) => {
      setRect({ x: 0, y: 0, width, height });
    });
  }, [ref, screen.width]);

  const opacity = state.pressed ? 0.5 : 1.0;
  const $style = [
    StyleSheet.absoluteFill,
    { backgroundColor: appColors.grey, opacity },
    $styleOverride,
  ];

  return (
    <Canvas pointerEvents="none" style={$style} ref={ref}>
      <Rect rect={rect}>
        <LinearGradient
          start={vec(0, 0)}
          end={vec(0, rect.height)}
          colors={colors}
        />
      </Rect>
    </Canvas>
  );
};
