// Dashboard del curso para un área: asistencia promedio por materia, docentes a cargo,
// y quién tiene el 1° cuatrimestre / el área aprobada (tabla de alumnos).
import React, { useCallback, useState } from 'react';
import { View, Text, StyleSheet, SafeAreaView, ScrollView, Pressable, ActivityIndicator } from 'react-native';
import { useFocusEffect, useLocalSearchParams, useRouter } from 'expo-router';
import { theme } from '../../../../../constants/theme';
import { BotonVolver } from '../../../../../components/ui/BotonVolver';
import { AppButton } from '../../../../../components/ui/AppButton';
import { dashboardCurso, type DashboardCurso } from '../../../../../features/dashboards/dashboards.service';

function Dato({ valor, etiqueta }: { valor: string; etiqueta: string }) {
  return (
    <View style={styles.dato}>
      <Text style={styles.datoValor}>{valor}</Text>
      <Text style={styles.datoEtiqueta}>{etiqueta}</Text>
    </View>
  );
}

function Si({ ok }: { ok: boolean }) {
  return <Text style={[styles.si, ok ? styles.siOk : styles.siNo]}>{ok ? 'Sí' : 'No'}</Text>;
}

export default function DashboardCursoScreen() {
  const { area, cursoId } = useLocalSearchParams<{ area: string; cursoId: string }>();
  const router = useRouter();
  const [d, setD] = useState<DashboardCurso | null>(null);
  const [error, setError] = useState<string | null>(null);

  useFocusEffect(
    useCallback(() => {
      dashboardCurso(cursoId, area)
        .then(setD)
        .catch((e) => setError(e instanceof Error ? e.message : 'No se pudo cargar el dashboard.'));
    }, [cursoId, area])
  );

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

  const t = d.totales;

  return (
    <SafeAreaView style={styles.container}>
      <ScrollView contentContainerStyle={styles.contenido}>
        <BotonVolver etiqueta="Mi área" />
        <Text style={styles.title}>{d.curso}</Text>
        <Text style={styles.subtitle}>{d.area}</Text>

        <View style={styles.datos}>
          <Dato valor={`${t.primer_cuat} de ${t.alumnos}`} etiqueta="1° cuatrimestre del área aprobado" />
          <Dato valor={`${t.area_aprobada} de ${t.alumnos}`} etiqueta="Área aprobada" />
          <Dato valor={String(t.adeudan_anteriores)} etiqueta="Adeudan años anteriores" />
        </View>

        <Text style={styles.seccion}>Materias del área</Text>
        {d.materias.map((m) => (
          <Pressable
            key={m.materia_id}
            style={({ pressed }) => [styles.card, pressed && { opacity: 0.85 }]}
            onPress={() =>
              router.push({
                pathname: '/teacher/area/[area]/[cursoId]/[materiaId]',
                params: { area, cursoId, materiaId: m.materia_id },
              })
            }
          >
            <View style={styles.filaEntre}>
              <Text style={styles.materia}>{m.nombre}</Text>
              <Text style={styles.pct}>{m.pct_asistencia == null ? '—' : `${m.pct_asistencia}%`}</Text>
            </View>
            <Text style={styles.detalle}>
              A cargo: {m.docente_a_cargo ?? 'sin asignar'} · {m.clases} clases · asistencia promedio
            </Text>
            {m.docentes && m.docentes !== m.docente_a_cargo && (
              <Text style={styles.detalle}>Docentes: {m.docentes}</Text>
            )}
            <Text style={styles.ver}>Ver alumnos de la materia ›</Text>
          </Pressable>
        ))}

        <Text style={styles.seccion}>Alumnos</Text>
        <View style={styles.tabla}>
          <View style={[styles.filaTabla, styles.cabecera]}>
            <Text style={[styles.th, { flex: 2 }]}>Alumno</Text>
            <Text style={styles.th}>Asist.</Text>
            <Text style={styles.th}>1° cuat.</Text>
            <Text style={styles.th}>Área</Text>
          </View>
          {d.alumnos.map((a) => (
            <View key={a.fk_alumno} style={[styles.filaTabla, a.adeuda_anteriores && styles.filaRoja]}>
              <Text style={[styles.td, { flex: 2 }, a.adeuda_anteriores && styles.blanco]}>
                {a.apellido}, {a.nombre}
              </Text>
              <Text style={[styles.td, a.adeuda_anteriores && styles.blanco]}>
                {a.pct_asistencia == null ? '—' : `${a.pct_asistencia}%`}
              </Text>
              <View style={styles.tdCentro}><Si ok={a.primer_cuat} /></View>
              <View style={styles.tdCentro}><Si ok={a.area_aprobada} /></View>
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
  error: { color: theme.colors.danger },
  datos: { flexDirection: 'row', flexWrap: 'wrap', gap: theme.spacing.sm, marginTop: theme.spacing.md },
  dato: { flexGrow: 1, minWidth: 140, backgroundColor: theme.colors.surface, borderWidth: 1, borderColor: theme.colors.border, borderRadius: theme.radius.md, padding: theme.spacing.sm },
  datoValor: { fontSize: 22, fontWeight: '800', color: theme.colors.text },
  datoEtiqueta: { fontSize: theme.typography.small, color: theme.colors.muted },
  seccion: { fontSize: theme.typography.subtitle, fontWeight: '800', color: theme.colors.text, marginTop: theme.spacing.lg, marginBottom: theme.spacing.sm },
  card: { backgroundColor: theme.colors.surface, borderWidth: 1, borderColor: theme.colors.border, borderRadius: theme.radius.md, padding: theme.spacing.md, marginBottom: theme.spacing.sm },
  filaEntre: { flexDirection: 'row', justifyContent: 'space-between', alignItems: 'center' },
  materia: { fontSize: theme.typography.subtitle, fontWeight: '700', color: theme.colors.text },
  pct: { fontSize: 20, fontWeight: '800', color: theme.colors.primary },
  detalle: { fontSize: theme.typography.small, color: theme.colors.muted, marginTop: 2 },
  ver: { fontSize: theme.typography.small, color: theme.colors.primary, fontWeight: '700', marginTop: theme.spacing.xs },
  tabla: { borderWidth: 1, borderColor: theme.colors.border, borderRadius: theme.radius.md, overflow: 'hidden', backgroundColor: theme.colors.surface },
  filaTabla: { flexDirection: 'row', alignItems: 'center', paddingVertical: 8, paddingHorizontal: theme.spacing.sm, borderBottomWidth: 1, borderBottomColor: theme.colors.background },
  cabecera: { backgroundColor: theme.colors.background },
  filaRoja: { backgroundColor: '#FEE2E2' }, // adeuda trayectoria: rojo suave
  th: { flex: 1, fontSize: 11, fontWeight: '800', color: theme.colors.text, textAlign: 'center' },
  td: { flex: 1, fontSize: theme.typography.small, color: theme.colors.text, textAlign: 'center' },
  tdCentro: { flex: 1, alignItems: 'center' },
  blanco: { color: '#7F1D1D', fontWeight: '700' },
  si: { fontSize: 11, fontWeight: '800', paddingHorizontal: 8, paddingVertical: 2, borderRadius: 8, overflow: 'hidden' },
  siOk: { backgroundColor: '#DCFCE7', color: theme.colors.success },
  siNo: { backgroundColor: '#F1F5F9', color: theme.colors.muted },
  nota: { fontSize: theme.typography.small, color: theme.colors.muted, marginTop: 4 },
});
