import React from 'react';
import { View, Text, StyleSheet } from 'react-native';
import { SafeAreaView } from 'react-native-safe-area-context';
import { useRouter } from 'expo-router';
import { useSession } from '../../features/auth/session.provider';
import { AppButton } from '../../components/ui/AppButton';
import { Card } from '../../components/ui/Card';
import { theme } from '../../constants/theme';

export default function AdminHome() {
  const { user, logout } = useSession();
  const router = useRouter();

  const handleLogout = async () => {
    await logout();
    router.replace('/');
  };

  return (
    <SafeAreaView style={styles.container}>
      <Text style={styles.title}>Panel de Administrador</Text>
      <Text style={styles.subtitle}>
        Hola, {user?.nombre} {user?.apellido} 👋
      </Text>

      <View style={styles.menu}>
        <Card onPress={() => router.push('/admin/asistencia')}>
          <Text style={styles.opcion}>📋 Cargar asistencia atrasada</Text>
          <Text style={styles.opcionSub}>Pasar a la app asistencias tomadas en papel, con fecha y hora.</Text>
        </Card>
      </View>

      <Text style={styles.hint}>
        Próximamente: carga de personal, alumnos, cursos y asignaciones.
      </Text>

      <View style={styles.footer}>
        <AppButton title="Cerrar sesión" variant="danger" onPress={handleLogout} />
      </View>
    </SafeAreaView>
  );
}

const styles = StyleSheet.create({
  container: { flex: 1, padding: theme.spacing.lg, backgroundColor: theme.colors.background },
  title: { fontSize: theme.typography.title, fontWeight: '700', color: theme.colors.text, marginTop: theme.spacing.lg },
  subtitle: { fontSize: theme.typography.subtitle, color: theme.colors.muted, marginTop: theme.spacing.sm },
  menu: { marginTop: theme.spacing.lg },
  opcion: { fontSize: theme.typography.subtitle, fontWeight: '700', color: theme.colors.text },
  opcionSub: { fontSize: theme.typography.small, color: theme.colors.muted, marginTop: 2 },
  hint: { fontSize: theme.typography.body, color: theme.colors.muted, marginTop: theme.spacing.md },
  footer: { marginTop: theme.spacing.xl },
});
