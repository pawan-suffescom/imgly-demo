import { StyleSheet } from 'react-native-unistyles';

const lightTheme = {
  colors: {
    // Primary Colors
    primary: '#F10579',
    secondary: '#640DB5',
    background: '#FFFFFF',
    primaryDimmed: '#F5D0E9',

    grey: '#444444',
    overlay: '#00000033',

    // Gradients
    gradient: ['#ca078aff', '#640db5ff'],
    shadowGradient: ['#00000000', '#000000e6'],
  },
} as const;

const darkTheme = {
  colors: {
    // Primary Colors
    primary: '#F10579',
    secondary: '#640DB5',
    background: '#221A11',
    primaryDimmed: '#F5D0E9',

    grey: '#444444',
    overlay: '#00000033',

    // Gradients
    gradient: ['#ca078aff', '#640db5ff'],
    shadowGradient: ['#00000000', '#000000e6'],
  },
} as const;

const appThemes = {
  light: lightTheme,
  dark: darkTheme,
};

export const breakpoints = {
  xs: 0, // 0–320 px → small phones
  sm: 321, // 321–402 px → regular phones (iPhone 16, iPhone 16 Pro, Galaxy S, etc.)
  md: 403, // 403–767 px → large phones (iPhone 16 Plus, iPhone 16 Pro Max, etc.)
  lg: 768, // 768–1024 px → tablets
  xl: 1025, // 1024+ → large tablets or small laptops
};

type AppBreakpoints = typeof breakpoints;
type AppThemes = typeof appThemes;

declare module 'react-native-unistyles' {
  export interface UnistylesThemes extends AppThemes {}
  export interface UnistylesBreakpoints extends AppBreakpoints {}
}

StyleSheet.configure({
  settings: {
    adaptiveThemes: true,
  },
  themes: {
    light: lightTheme,
    dark: darkTheme,
  },
  breakpoints,
});
