import React from 'react';
import { View, Text, FlatList, StyleSheet, ActivityIndicator } from 'react-native';
import { SafeAreaView } from 'react-native-safe-area-context';
import { useRouter } from 'expo-router';
import { useSession } from '../../features/auth/session.provider';
import { useMateriasPorDocente } from '../../features/materias/useMateriasPorDocente';
import { Card } from '../../components/ui/Card';
import { AppButton } from '../../components/ui/AppButton';
import { theme } from '../../constants/theme';
import type { MateriaDictada } from '../../features/materias/materias.types';

export default function TeacherHome() {
  const { user, logout } = useSession();
  const { materias, isLoading, error, recargar } = useMateriasPorDocente();
  const router = useRouter();

  const handleLogout = async () => {
    await logout();
    router.replace('/');
  };

  const handlePressMateria = (item: MateriaDictada) => {
    router.push(
      `/teacher/curso/${item.cursoId}/materia/${item.materiaId}/asistencia`
    );
  };

  return (
    <SafeAreaView style={styles.container}>
      <View style={styles.header}>
        <Text style={styles.title}>Mis materias</Text>
        <Text style={styles.subtitle}>
          Hola, {user?.nombre} {user?.apellido} 👋 ({user?.area_del_personal})
        </Text>
      </View>

      <View style={styles.listContent}>
        <Card onPress={() => router.push('/teacher/area')}>
          <Text style={styles.materiaNombre}>📊 Consultar mi área</Text>
          <Text style={styles.area}>Cursos del área por turno, asistencia, cuatrimestres y trayectorias.</Text>
        </Card>
        <Card onPress={() => router.push('/teacher/escanear')}>
          <Text style={styles.materiaNombre}>📷 Escanear entregas de TPs</Text>
          <Text style={styles.area}>Leer las hojas QR abrochadas a los trabajos prácticos.</Text>
        </Card>
      </View>

      {isLoading ? (
        <ActivityIndicator style={styles.loader} size="large" color={theme.colors.primary} />
      ) : error ? (
        <View style={styles.listContent}>
          <Text style={styles.error}>{error}</Text>
          <AppButton title="Reintentar" variant="secondary" onPress={recargar} />
        </View>
      ) : (
        <FlatList
          data={materias}
          keyExtractor={(item) => item.asignacionId}
          contentContainerStyle={styles.listContent}
          ListEmptyComponent={
            <Text style={styles.empty}>No tenés materias asignadas todavía.</Text>
          }
          renderItem={({ item }) => (
            <Card onPress={() => handlePressMateria(item)}>
              <Text style={styles.materiaNombre}>{item.nombreMateria}</Text>
              <Text style={styles.cursoLabel}>{item.cursoLabel}</Text>
              <Text style={styles.area}>{item.areaAsignatura}</Text>
              <View style={[styles.badge, item.aCargo ? styles.badgeCargo : styles.badgeConsulta]}>
                <Text style={styles.badgeText}>
                  {item.esSuplencia ? 'Suplencia · a cargo' : item.aCargo ? 'A cargo' : 'Solo consulta'}
                </Text>
              </View>
            </Card>
          )}
        />
      )}

      <View style={styles.footer}>
        <AppButton title="Cerrar sesión" variant="danger" onPress={handleLogout} />
      </View>
    </SafeAreaView>
  );
}

const styles = StyleSheet.create({
  container: { flex: 1, backgroundColor: theme.colors.background },
  header: { padding: theme.spacing.lg },
  title: { fontSize: theme.typography.title, fontWeight: '700', color: theme.colors.text },
  subtitle: { fontSize: theme.typography.subtitle, color: theme.colors.muted, marginTop: theme.spacing.xs },
  loader: { marginTop: 40 },
  listContent: { paddingHorizontal: theme.spacing.lg },
  empty: { color: theme.colors.muted, fontSize: theme.typography.body, marginTop: theme.spacing.lg },
  error: { color: theme.colors.danger, fontSize: theme.typography.body, marginBottom: theme.spacing.md },
  materiaNombre: { fontSize: theme.typography.subtitle, fontWeight: '700', color: theme.colors.text },
  cursoLabel: { fontSize: theme.typography.body, color: theme.colors.primary, marginTop: 2, fontWeight: '600' },
  area: { fontSize: theme.typography.small, color: theme.colors.muted, marginTop: 2 },
  badge: {
    alignSelf: 'flex-start',
    paddingHorizontal: theme.spacing.sm,
    paddingVertical: 2,
    borderRadius: theme.radius.sm,
    marginTop: theme.spacing.xs,
  },
  badgeCargo: { backgroundColor: theme.colors.badgeProfesorBg },
  badgeConsulta: { backgroundColor: theme.colors.badgeAdminBg },
  badgeText: { fontSize: theme.typography.small, fontWeight: '700', color: theme.colors.text },
  footer: { padding: theme.spacing.lg },
});
