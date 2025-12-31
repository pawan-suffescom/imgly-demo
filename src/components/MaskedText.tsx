import {
  Canvas,
  LinearGradient,
  matchFont,
  Text as SkiaText,
  useFonts,
  vec,
} from '@shopify/react-native-skia';
import { skiaFonts } from '../theme/skia';
import { StyleProp, ViewStyle } from 'react-native';
import { useUnistyles } from 'react-native-unistyles';
import { sizeStyles as $sizes, type Sizes } from '../theme/sizeStyles';

export type Weight =
  | 'normal'
  | 'bold'
  | '100'
  | '200'
  | '300'
  | '400'
  | '500'
  | '600'
  | '700'
  | '800'
  | '900';

export type MaskedTextProps = {
  /**
   * The text to display if not using `tx` or nested components.
   */
  text?: string;
  /**
   * An optional style override useful for padding & margin.
   */
  style?: StyleProp<ViewStyle>;
  /**
   * Font Weight
   */
  weight?: Weight;
  /**
   * Font Size
   */
  size?: Sizes;

  /**
   * MaxWidth of text
   */
  maxWidth?: number;
};

export const MaskedText = (props: MaskedTextProps) => {
  const { text = '', style, weight = '500', size = 'sm', maxWidth } = props;
  const { fontSize, lineHeight } = $sizes[size];

  const { gradient } = useUnistyles().theme.colors;
  const fontMgr = useFonts(skiaFonts);

  if (!fontMgr) {
    return null;
  }
  const fontStyle = {
    fontFamily: 'Inter',
    fontWeight: weight,
    fontSize: fontSize,
  } as const;

  let displayText = text;
  const font = matchFont(fontStyle, fontMgr);
  const { width } = font.measureText(text);

  // Get Matrixs and points
  const matrix = font.getMetrics();
  const ascent = Math.abs(matrix.ascent);
  const height = ascent + matrix.descent;
  const baseline = ascent + (lineHeight - height) / 2;

  if (maxWidth && width > maxWidth) {
    const ellipsis = '...';
    while (
      displayText.length > 0 &&
      font.measureText(displayText + ellipsis).width > maxWidth
    ) {
      displayText = displayText.slice(0, -1);
    }
    displayText += ellipsis;
  }

  return (
    <Canvas
      pointerEvents="none"
      style={[{ height: lineHeight, width: width + 1 }, style]}
    >
      <SkiaText text={displayText} y={baseline} font={font}>
        <LinearGradient
          start={vec(0, 0)}
          end={vec(0, height)}
          colors={gradient as [string, string]}
        />
      </SkiaText>
    </Canvas>
  );
};
