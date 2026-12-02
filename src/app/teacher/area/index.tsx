// Pantalla por Área: los cursos del área divididos en turno mañana y tarde.
// Acceden todos los docentes del área (solo consulta).
import React, { useCallback, useState } from 'react';
import { View, Text, StyleSheet, SafeAreaView, ScrollView, Pressable, ActivityIndicator } from 'react-native';
import { useFocusEffect, useRouter } from 'expo-router';
import { theme } from '../../../constants/theme';
import { BotonVolver } from '../../../components/ui/BotonVolver';
import { AppButton } from '../../../components/ui/AppButton';
import { areasDelDocente, cursosDelArea, type CursoArea } from '../../../features/dashboards/dashboards.service';

export default function AreaScreen() {
  const router = useRouter();
  const [areas, setAreas] = useState<string[]>([]);
  const [area, setArea] = useState<string | null>(null);
  const [cursos, setCursos] = useState<CursoArea[]>([]);
  const [cargando, setCargando] = useState(true);
  const [error, setError] = useState<string | null>(null);

  const elegirArea = useCallback(async (a: string) => {
    setArea(a);
    setError(null);
    try {
      setCursos(await cursosDelArea(a));
    } catch (e) {
      setError(e instanceof Error ? e.message : 'No se pudieron cargar los cursos.');
    }
  }, []);

  useFocusEffect(
    useCallback(() => {
      (async () => {
        try {
          const lista = await areasDelDocente();
          setAreas(lista);
          if (lista.length > 0) await elegirArea(area ?? lista[0]);
        } catch (e) {
          setError(e instanceof Error ? e.message : 'No se pudieron cargar las áreas.');
        } finally {
          setCargando(false);
        }
      })();
      // eslint-disable-next-line react-hooks/exhaustive-deps
    }, [])
  );

  const turno = (t: 'Mañana' | 'Tarde') => {
    const lista = cursos.filter((c) => c.turno === t);
    return (
      <View style={styles.turno}>
        <Text style={styles.turnoTitulo}>Turno {t.toLowerCase()}</Text>
        {lista.length === 0 && <Text style={styles.vacio}>Sin cursos del área.</Text>}
        <View style={styles.grilla}>
          {lista.map((c) => (
            <Pressable
              key={c.id}
              style={({ pressed }) => [styles.bloque, pressed && { opacity: 0.8 }]}
              onPress={() =>
                router.push({
                  pathname: '/teacher/area/[area]/[cursoId]',
                  params: { area: area!, cursoId: c.id },
                })
              }
            >
              <Text style={styles.bloqueCurso}>{c.agrupamiento}</Text>
              <Text style={styles.bloqueSub}>{c.alumnos} alumnos</Text>
            </Pressable>
          ))}
        </View>
      </View>
    );
  };

  return (
    <SafeAreaView style={styles.container}>
      <ScrollView contentContainerStyle={styles.contenido}>
        <BotonVolver etiqueta="Mis materias" />
        <Text style={styles.title}>Mi área</Text>
        {areas.length > 1 && (
          <View style={styles.chips}>
            {areas.map((a) => (
              <Pressable key={a} onPress={() => elegirArea(a)} style={[styles.chip, area === a && styles.chipOn]}>
                <Text style={[styles.chipTxt, area === a && styles.chipTxtOn]}>{a}</Text>
              </Pressable>
            ))}
          </View>
        )}
        {areas.length === 1 && <Text style={styles.subtitle}>{area}</Text>}
        {error && <Text style={styles.error}>{error}</Text>}

        {cargando ? (
          <ActivityIndicator style={{ marginTop: 30 }} size="large" color={theme.colors.primary} />
        ) : (
          <>
            {turno('Mañana')}
            {turno('Tarde')}
          </>
        )}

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
  chips: { flexDirection: 'row', flexWrap: 'wrap', gap: 6, marginTop: theme.spacing.sm },
  chip: { paddingVertical: 6, paddingHorizontal: 12, borderRadius: 18, borderWidth: 1.5, borderColor: theme.colors.primary, backgroundColor: 'white' },
  chipOn: { backgroundColor: theme.colors.primary },
  chipTxt: { color: theme.colors.primary, fontWeight: '700', fontSize: theme.typography.small },
  chipTxtOn: { color: 'white' },
  error: { color: theme.colors.danger, marginTop: theme.spacing.sm },
  turno: { marginTop: theme.spacing.lg },
  turnoTitulo: { fontSize: theme.typography.subtitle, fontWeight: '800', color: theme.colors.text, marginBottom: theme.spacing.sm },
  vacio: { color: theme.colors.muted },
  grilla: { flexDirection: 'row', flexWrap: 'wrap', gap: theme.spacing.sm },
  bloque: {
    width: 104,
    paddingVertical: theme.spacing.md,
    borderRadius: theme.radius.md,
    backgroundColor: theme.colors.primary,
    alignItems: 'center',
  },
  bloqueCurso: { color: 'white', fontSize: 22, fontWeight: '800' },
  bloqueSub: { color: 'white', fontSize: theme.typography.small, marginTop: 2 },
});
