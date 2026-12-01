import { Redirect, Stack } from 'expo-router';
import { useSession } from '../../features/auth/session.provider';

export default function TeacherLayout() {
  const { user, isLoading } = useSession();

  if (isLoading) return null;
  if (!user) {
    return <Redirect href="/login" />;
  }
  if (user.rol !== 'profesor') {
    return <Redirect href="/admin" />;
  }

  return <Stack screenOptions={{ headerShown: false }} />;
}
