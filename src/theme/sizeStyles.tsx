import { StyleSheet } from 'react-native-unistyles';

export const sizeStyles = StyleSheet.create({
  xxl: {
    fontSize: { xs: 24, sm: 26, md: 28 },
    lineHeight: { xs: 34, sm: 36, md: 38 },
  },
  xl: {
    fontSize: { xs: 22, sm: 24, md: 26 },
    lineHeight: { xs: 32, sm: 34, md: 36 },
  },
  lg: {
    fontSize: { xs: 18, sm: 20, md: 22 },
    lineHeight: { xs: 30, sm: 32, md: 34 },
  },
  md: {
    fontSize: { xs: 16, sm: 18, md: 20 },
    lineHeight: { xs: 24, sm: 26, md: 28 },
  },
  sm: {
    fontSize: { xs: 14, sm: 16, md: 18 },
    lineHeight: { xs: 22, sm: 24, md: 26 },
  },
  xs: {
    fontSize: { xs: 12, sm: 14, md: 16 },
    lineHeight: { xs: 18, sm: 21, md: 23 },
  },
  xxs: {
    fontSize: { xs: 10, sm: 12, md: 14 },
    lineHeight: { xs: 16, sm: 18, md: 20 },
  },
  xxxs: {
    fontSize: { xs: 9, sm: 10, md: 11 },
    lineHeight: { xs: 14, sm: 16, md: 18 },
  },
});

export type Sizes = keyof Omit<typeof sizeStyles, 'useVariants'>;
