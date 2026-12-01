import { ActivityIndicator, View } from 'react-native';
import { Redirect } from 'expo-router';
import { useSession } from '../features/auth/session.provider';
import { theme } from '../constants/theme';

export default function Index() {
  const { user, isLoading } = useSession();

  // Mientras se recupera una sesión guardada, no redirigir todavía.
  if (isLoading) {
    return (
      <View style={{ flex: 1, justifyContent: 'center', backgroundColor: theme.colors.background }}>
        <ActivityIndicator size="large" color={theme.colors.primary} />
      </View>
    );
  }
  if (!user) {
    return <Redirect href="/login" />;
  }
  if (user.rol === 'admin') {
    return <Redirect href="/admin" />;
  }
  return <Redirect href="/teacher" />;
}
