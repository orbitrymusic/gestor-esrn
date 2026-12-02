// Dashboard de una materia del curso: por alumno, asistencia, TPs adeudados,
// cuatrimestres y trayectorias anteriores adeudadas. El docente a cargo marca acá
// los cuatrimestres aprobados. Tocando un alumno se abre su ficha.
import React, { useCallback, useState } from 'react';
import { View, Text, StyleSheet, SafeAreaView, ScrollView, Pressable, ActivityIndicator } from 'react-native';
import { useFocusEffect, useLocalSearchParams, useRouter } from 'expo-router';
import { theme } from '../../../../../constants/theme';
import { BotonVolver } from '../../../../../components/ui/BotonVolver';
import { AppButton } from '../../../../../components/ui/AppButton';
import {
  dashboardMateria,
  marcarCuatrimestre,
  type DashboardMateria,
} from '../../../../../features/dashboards/dashboards.service';

export default function DashboardMateriaScreen() {
  const { cursoId, materiaId } = useLocalSearchParams<{ area: string; cursoId: string; materiaId: string }>();
  const router = useRouter();
  const [d, setD] = useState<DashboardMateria | null>(null);
  const [error, setError] = useState<string | null>(null);
  const [ocupado, setOcupado] = useState<string | null>(null);

  const recargar = useCallback(async () => {
    try {
      setD(await dashboardMateria(cursoId, materiaId));
    } catch (e) {
      setError(e instanceof Error ? e.message : 'No se pudo cargar el dashboard.');
    }
  }, [cursoId, materiaId]);

  useFocusEffect(
    useCallback(() => {
      recargar();
    }, [recargar])
  );

  const cuat = async (alumnoId: string, n: 1 | 2, aprobado: boolean) => {
    if (!d?.puede_cargar || ocupado) return;
    setOcupado(alumnoId);
    setError(null);
    try {
      await marcarCuatrimestre(alumnoId, cursoId, materiaId, n, aprobado);
      await recargar();
    } catch (e) {
      setError(e instanceof Error ? e.message : 'No se pudo guardar.');
    } finally {
      setOcupado(null);
    }
  };

  if (!d) {
    return (
      <SafeAreaView style={styles.container}>
        <View style={{ padding: theme.spacing.lg }}><BotonVolver /></View>
        {error ? <Text style={[styles.error, { margin: 24 }]}>{error}</Text> : (
          <ActivityIndicator style={{ marginTop: 40 }} size="large" color={theme.colors.primary} />
        )}
      </SafeAreaView>
    );
  }

  const Cuat = ({ ok, onPress }: { ok: boolean; onPress: () => void }) => (
    <Pressable
      disabled={!d.puede_cargar}
      onPress={onPress}
      style={[styles.cuat, ok ? styles.cuatOk : styles.cuatNo, !d.puede_cargar && { opacity: 0.85 }]}
    >
      <Text style={[styles.cuatTxt, ok && { color: 'white' }]}>{ok ? '✓' : '–'}</Text>
    </Pressable>
  );

  return (
    <SafeAreaView style={styles.container}>
      <ScrollView contentContainerStyle={styles.contenido}>
        <BotonVolver etiqueta="Curso" />
        <Text style={styles.title}>{d.materia}</Text>
        <Text style={styles.subtitle}>{d.curso} · {d.area}</Text>
        <Text style={styles.detalle}>Docente a cargo de cargar la información: {d.docente_a_cargo ?? 'sin asignar'}</Text>
        {d.puede_cargar ? (
          <Text style={styles.cargar}>Estás a cargo: tocá ✓/– para marcar los cuatrimestres aprobados.</Text>
        ) : (
          <Text style={styles.consulta}>Solo consulta.</Text>
        )}
        {error && <Text style={styles.error}>{error}</Text>}

        <View style={[styles.tabla, { marginTop: theme.spacing.md }]}>
          <View style={[styles.fila, styles.cabecera]}>
            <Text style={[styles.th, { flex: 2.2 }]}>Alumno</Text>
            <Text style={styles.th}>Asist.</Text>
            <Text style={styles.th}>TPs adeud.</Text>
            <Text style={styles.th}>1° C</Text>
            <Text style={styles.th}>2° C</Text>
          </View>
          {d.alumnos.map((a) => (
            <View key={a.fk_alumno} style={[styles.fila, a.adeuda_anteriores && styles.filaRoja]}>
              <Pressable
                style={{ flex: 2.2 }}
                onPress={() =>
                  router.push({
                    pathname: '/teacher/curso/[cursoId]/materia/[materiaId]/alumno/[alumnoId]',
                    params: { cursoId, materiaId, alumnoId: a.fk_alumno, nombre: `${a.apellido}, ${a.nombre}`, salida: '0' },
                  })
                }
              >
                <Text style={[styles.nombre, a.adeuda_anteriores && styles.blanco]}>
                  {a.apellido}, {a.nombre}
                </Text>
                <Text style={[styles.mini, a.adeuda_anteriores && styles.blanco]}>
                  {a.materia_aprobada ? 'Materia aprobada · ' : ''}ver ficha ›
                </Text>
              </Pressable>
              <Text style={[styles.td, a.adeuda_anteriores && styles.blanco]}>
                {a.pct_asistencia == null ? '—' : `${a.pct_asistencia}%`}
              </Text>
              <Text style={[styles.td, a.adeuda_anteriores && styles.blanco, a.tps_adeudados > 0 && !a.adeuda_anteriores && { color: theme.colors.danger, fontWeight: '800' }]}>
                {a.tps_adeudados}/{d.tps}
              </Text>
              <View style={styles.tdCentro}>
                {ocupado === a.fk_alumno ? <ActivityIndicator size="small" /> : (
                  <Cuat ok={a.cuat1} onPress={() => cuat(a.fk_alumno, 1, !a.cuat1)} />
                )}
              </View>
              <View style={styles.tdCentro}>
                {ocupado === a.fk_alumno ? null : <Cuat ok={a.cuat2} onPress={() => cuat(a.fk_alumno, 2, !a.cuat2)} />}
              </View>
            </View>
          ))}
        </View>
        <Text style={styles.nota}>En rojo: adeuda trayectorias de años anteriores del área.</Text>

        <View style={{ marginTop: theme.spacing.lg }}>
          <AppButton title="Volver" variant="secondary" onPress={() => router.back()} />
        </View>
      </ScrollView>
    </SafeAreaView>
  );
}

const styles = StyleSheet.create({
  container: { flex: 1, backgroundColor: theme.colors.background },
  contenido: { padding: theme.spacing.lg, width: '100%', maxWidth: 720, alignSelf: 'center' },
  title: { fontSize: theme.typography.title, fontWeight: '700', color: theme.colors.text },
  subtitle: { fontSize: theme.typography.subtitle, color: theme.colors.primary, fontWeight: '600', marginTop: 2 },
  detalle: { fontSize: theme.typography.small, color: theme.colors.muted, marginTop: theme.spacing.xs },
  cargar: { marginTop: theme.spacing.sm, backgroundColor: '#DCFCE7', padding: theme.spacing.sm, borderRadius: theme.radius.sm, fontSize: theme.typography.small, color: theme.colors.text },
  consulta: { marginTop: theme.spacing.sm, backgroundColor: theme.colors.badgeAdminBg, padding: theme.spacing.sm, borderRadius: theme.radius.sm, fontSize: theme.typography.small, color: theme.colors.text },
  error: { color: theme.colors.danger, marginTop: theme.spacing.sm },
  tabla: { borderWidth: 1, borderColor: theme.colors.border, borderRadius: theme.radius.md, overflow: 'hidden', backgroundColor: theme.colors.surface },
  fila: { flexDirection: 'row', alignItems: 'center', paddingVertical: 8, paddingHorizontal: theme.spacing.sm, borderBottomWidth: 1, borderBottomColor: theme.colors.background },
  cabecera: { backgroundColor: theme.colors.background },
  filaRoja: { backgroundColor: '#FEE2E2' }, // adeuda trayectoria: rojo suave
  th: { flex: 1, fontSize: 11, fontWeight: '800', color: theme.colors.text, textAlign: 'center' },
  td: { flex: 1, fontSize: theme.typography.small, color: theme.colors.text, textAlign: 'center' },
  tdCentro: { flex: 1, alignItems: 'center' },
  nombre: { fontSize: theme.typography.small, fontWeight: '700', color: theme.colors.text },
  mini: { fontSize: 10, color: theme.colors.primary },
  blanco: { color: '#7F1D1D' },
  cuat: { width: 30, height: 26, borderRadius: 6, alignItems: 'center', justifyContent: 'center', borderWidth: 1.5 },
  cuatOk: { backgroundColor: theme.colors.success, borderColor: theme.colors.success },
  cuatNo: { backgroundColor: 'white', borderColor: theme.colors.border },
  cuatTxt: { fontWeight: '800', color: theme.colors.muted },
  nota: { fontSize: theme.typography.small, color: theme.colors.muted, marginTop: 4 },
});
