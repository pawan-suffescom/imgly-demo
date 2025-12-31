import {
  createNativeStackNavigator,
  NativeStackScreenProps,
} from '@react-navigation/native-stack';
import { useUnistyles } from 'react-native-unistyles';
import HomeScreen from './screens/HomeScreen';
import AddModal from './screens/AddModal';
import { EditorResult } from '@imgly/editor-react-native';

export type AppStackParamList = {
  Home: { editedMedia: EditorResult | null };
  AddModal: undefined;
};

export type AppStackScreenProps<T extends keyof AppStackParamList> =
  NativeStackScreenProps<AppStackParamList, T>;

const Stack = createNativeStackNavigator<AppStackParamList>();

const AppStack = () => {
  const { theme } = useUnistyles();
  return (
    <Stack.Navigator
      screenOptions={{
        freezeOnBlur: true,
        headerShown: false,
        contentStyle: {
          backgroundColor: theme.colors.background,
        },
      }}
      initialRouteName="Home"
    >
      <Stack.Group>
        <Stack.Screen
          name="Home"
          component={HomeScreen}
          initialParams={{ editedMedia: null }}
        />
      </Stack.Group>
      <Stack.Group
        screenOptions={{
          presentation: 'transparentModal',
          contentStyle: { backgroundColor: 'transparent' },
          animation: 'fade',
        }}
      >
        <Stack.Screen name="AddModal" component={AddModal} />
      </Stack.Group>
    </Stack.Navigator>
  );
};

export default AppStack;
