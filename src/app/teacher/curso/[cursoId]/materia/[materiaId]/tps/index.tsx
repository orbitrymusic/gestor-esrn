// Trabajos prácticos de una materia en un curso: lista con el resumen de entregas
// y alta de TPs nuevos (solo el docente a cargo).
import React, { useCallback, useState } from 'react';
import {
  View,
  Text,
  TextInput,
  StyleSheet,
  FlatList,
  ActivityIndicator,
} from 'react-native';
import { SafeAreaView } from 'react-native-safe-area-context';
import { useFocusEffect, useLocalSearchParams, useRouter } from 'expo-router';
import { theme } from '../../../../../../../constants/theme';
import { BotonVolver } from '../../../../../../../components/ui/BotonVolver';
import { Card } from '../../../../../../../components/ui/Card';
import { AppButton } from '../../../../../../../components/ui/AppButton';
import { crearTp, listaTps, puedeCargar, type ResumenTp } from '../../../../../../../features/tps/tps.service';

export default function TpsScreen() {
  const { cursoId, materiaId, titulo } = useLocalSearchParams<{ cursoId: string; materiaId: string; titulo: string }>();
  const router = useRouter();

  const [tps, setTps] = useState<ResumenTp[]>([]);
  const [cargar, setCargar] = useState(false);
  const [cargando, setCargando] = useState(true);
  const [error, setError] = useState<string | null>(null);
  const [nombre, setNombre] = useState('');
  const [contenidos, setContenidos] = useState('');
  const [creando, setCreando] = useState(false);

  const recargar = useCallback(async () => {
    setError(null);
    try {
      const [lista, puede] = await Promise.all([listaTps(cursoId, materiaId), puedeCargar(materiaId, cursoId)]);
      setTps(lista);
      setCargar(puede);
    } catch (e) {
      setError(e instanceof Error ? e.message : 'No se pudieron cargar los trabajos prácticos.');
    } finally {
      setCargando(false);
    }
  }, [cursoId, materiaId]);

  useFocusEffect(
    useCallback(() => {
      recargar();
    }, [recargar])
  );

  const crear = async () => {
    setError(null);
    if (!nombre.trim()) {
      setError('Escribí el nombre del trabajo práctico.');
      return;
    }
    setCreando(true);
    try {
      await crearTp(cursoId, materiaId, nombre, contenidos);
      setNombre('');
      setContenidos('');
      await recargar();
    } catch (e) {
      setError(e instanceof Error ? e.message : 'No se pudo crear el trabajo práctico.');
    } finally {
      setCreando(false);
    }
  };

  if (cargando) {
    return (
      <SafeAreaView style={styles.container}>
        <ActivityIndicator style={{ marginTop: 40 }} size="large" color={theme.colors.primary} />
      </SafeAreaView>
    );
  }

  return (
    <SafeAreaView style={styles.container}>
      <FlatList
        data={tps}
        keyExtractor={(t) => t.id}
        contentContainerStyle={styles.contenido}
        ListFooterComponent={<BotonVolver etiqueta="Asistencia" />}
        ListHeaderComponent={
          <View>
            <Text style={styles.title}>Trabajos prácticos</Text>
            {!!titulo && <Text style={styles.subtitle}>{titulo}</Text>}

            {cargar && (
              <View style={{ marginTop: theme.spacing.sm }}>
                <AppButton title="📷 Escanear entregas (QR)" variant="secondary" onPress={() => router.push('/teacher/escanear')} />
              </View>
            )}
            {cargar ? (
              <View style={styles.nuevo}>
                <Text style={styles.label}>Nuevo trabajo práctico</Text>
                <TextInput
                  style={styles.input}
                  value={nombre}
                  onChangeText={setNombre}
                  placeholder="Nombre (ej. TP N°2: La célula)"
                  placeholderTextColor={theme.colors.muted}
                  editable={!creando}
                />
                <TextInput
                  style={[styles.input, { marginTop: theme.spacing.xs }]}
                  value={contenidos}
                  onChangeText={setContenidos}
                  placeholder="Contenidos (opcional)"
                  placeholderTextColor={theme.colors.muted}
                  editable={!creando}
                />
                <View style={{ marginTop: theme.spacing.sm }}>
                  {creando ? (
                    <ActivityIndicator color={theme.colors.primary} />
                  ) : (
                    <AppButton title="Crear trabajo práctico" onPress={crear} />
                  )}
                </View>
              </View>
            ) : (
              <Text style={styles.consulta}>Solo consulta: los TPs los carga el docente a cargo.</Text>
            )}
            {error && <Text style={styles.error}>{error}</Text>}
          </View>
        }
        ListEmptyComponent={<Text style={styles.vacio}>Todavía no hay trabajos prácticos.</Text>}
        renderItem={({ item: t }) => (
          <Card
            onPress={() =>
              router.push({
                pathname: '/teacher/curso/[cursoId]/materia/[materiaId]/tps/[actividadId]',
                params: { cursoId, materiaId, actividadId: t.id, nombreTp: t.nombre },
              })
            }
          >
            <Text style={styles.tpNombre}>{t.nombre}</Text>
            {!!t.contenidos && <Text style={styles.tpContenidos}>{t.contenidos}</Text>}
            <View style={styles.chips}>
              <Text style={[styles.chip, { backgroundColor: '#FEE2E2' }]}>Pendientes {t.pendientes}</Text>
              <Text style={[styles.chip, { backgroundColor: '#DBEAFE' }]}>Entregados {t.entregados}</Text>
              <Text style={[styles.chip, { backgroundColor: '#FEF3C7' }]}>Devueltos {t.devueltos}</Text>
              <Text style={[styles.chip, { backgroundColor: '#DCFCE7' }]}>Aprobados {t.aprobados}</Text>
            </View>
          </Card>
        )}
      />
    </SafeAreaView>
  );
}

const styles = StyleSheet.create({
  container: { flex: 1, backgroundColor: theme.colors.background },
  contenido: { padding: theme.spacing.lg, width: '100%', maxWidth: 720, alignSelf: 'center' },
  title: { fontSize: theme.typography.title, fontWeight: '700', color: theme.colors.text },
  subtitle: { fontSize: theme.typography.subtitle, color: theme.colors.primary, fontWeight: '600', marginTop: 2 },
  nuevo: {
    marginTop: theme.spacing.md,
    marginBottom: theme.spacing.md,
    padding: theme.spacing.md,
    backgroundColor: theme.colors.surface,
    borderRadius: theme.radius.md,
    borderWidth: 1,
    borderColor: theme.colors.border,
  },
  label: { fontWeight: '700', color: theme.colors.text, marginBottom: theme.spacing.xs },
  input: {
    backgroundColor: 'white',
    borderWidth: 1,
    borderColor: theme.colors.border,
    borderRadius: theme.radius.sm,
    paddingHorizontal: theme.spacing.sm,
    paddingVertical: 10,
    fontSize: theme.typography.body,
    color: theme.colors.text,
  },
  consulta: {
    marginVertical: theme.spacing.md,
    backgroundColor: theme.colors.badgeAdminBg,
    padding: theme.spacing.sm,
    borderRadius: theme.radius.sm,
    fontSize: theme.typography.small,
    color: theme.colors.text,
  },
  error: { color: theme.colors.danger, marginBottom: theme.spacing.md, fontSize: theme.typography.body },
  vacio: { color: theme.colors.muted },
  tpNombre: { fontSize: theme.typography.subtitle, fontWeight: '700', color: theme.colors.text },
  tpContenidos: { fontSize: theme.typography.small, color: theme.colors.muted, marginTop: 2 },
  chips: { flexDirection: 'row', flexWrap: 'wrap', gap: 6, marginTop: theme.spacing.sm },
  chip: {
    fontSize: theme.typography.small,
    fontWeight: '700',
    color: theme.colors.text,
    paddingHorizontal: 8,
    paddingVertical: 3,
    borderRadius: theme.radius.sm,
    overflow: 'hidden',
  },
});
