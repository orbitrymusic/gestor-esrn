// Admin · Cargar asistencia atrasada: elegir curso, materia y fecha.
import React, { useEffect, useMemo, useState } from 'react';
import {
  View,
  Text,
  TextInput,
  StyleSheet,
  SafeAreaView,
  ScrollView,
  Pressable,
  ActivityIndicator,
} from 'react-native';
import { useRouter } from 'expo-router';
import { supabase } from '../../../lib/supabase/client';
import { theme } from '../../../constants/theme';
import { BotonVolver } from '../../../components/ui/BotonVolver';
import { AppButton } from '../../../components/ui/AppButton';

type Opcion = { cursoId: string; cursoLabel: string; turno: string; materias: { id: string; nombre: string }[] };

type FilaRpc = {
  fk_curso: string;
  fk_materia: string;
  cursos: { agrupamiento: string; turno: string; anio_lectivo: number } | { agrupamiento: string; turno: string; anio_lectivo: number }[] | null;
  materias: { nombre: string } | { nombre: string }[] | null;
};

function uno<T>(v: T | T[] | null): T | null {
  return Array.isArray(v) ? v[0] ?? null : v;
}

function hoyTexto(): string {
  const d = new Date();
  const dos = (n: number) => String(n).padStart(2, '0');
  return `${dos(d.getDate())}/${dos(d.getMonth() + 1)}/${d.getFullYear()}`;
}

// "DD/MM/AAAA" → "AAAA-MM-DD" (o null si no es una fecha válida)
function aISO(texto: string): string | null {
  const m = texto.trim().match(/^(\d{1,2})\/(\d{1,2})\/(\d{4})$/);
  if (!m) return null;
  const [, d, mes, a] = m;
  const fecha = new Date(Number(a), Number(mes) - 1, Number(d));
  if (fecha.getDate() !== Number(d) || fecha.getMonth() !== Number(mes) - 1) return null;
  return `${a}-${mes.padStart(2, '0')}-${d.padStart(2, '0')}`;
}

export default function AsistenciaAtrasadaScreen() {
  const router = useRouter();
  const anio = new Date().getFullYear();

  const [opciones, setOpciones] = useState<Opcion[]>([]);
  const [cargando, setCargando] = useState(true);
  const [error, setError] = useState<string | null>(null);
  const [cursoId, setCursoId] = useState<string | null>(null);
  const [materiaId, setMateriaId] = useState<string | null>(null);
  const [fecha, setFecha] = useState(hoyTexto());

  // Cursos del año con al menos una materia asignada, y sus materias.
  useEffect(() => {
    (async () => {
      const { data, error: err } = await supabase
        .from('asignacion_dictado')
        .select('fk_curso, fk_materia, cursos(agrupamiento, turno, anio_lectivo), materias(nombre)')
        .is('fecha_inactivacion', null);
      if (err) {
        setError(err.message);
        setCargando(false);
        return;
      }
      const porCurso = new Map<string, Opcion>();
      for (const a of (data ?? []) as FilaRpc[]) {
        const c = uno(a.cursos);
        const m = uno(a.materias);
        if (!c || !m || c.anio_lectivo !== anio) continue;
        const op = porCurso.get(a.fk_curso) ?? {
          cursoId: a.fk_curso,
          cursoLabel: `${c.agrupamiento} ${c.turno}`,
          turno: c.turno,
          materias: [],
        };
        if (!op.materias.some((x) => x.id === a.fk_materia)) {
          op.materias.push({ id: a.fk_materia, nombre: m.nombre });
        }
        porCurso.set(a.fk_curso, op);
      }
      const lista = [...porCurso.values()].sort((x, y) => x.cursoLabel.localeCompare(y.cursoLabel));
      lista.forEach((o) => o.materias.sort((x, y) => x.nombre.localeCompare(y.nombre)));
      setOpciones(lista);
      setCargando(false);
    })();
  }, [anio]);

  const cursoElegido = useMemo(() => opciones.find((o) => o.cursoId === cursoId) ?? null, [opciones, cursoId]);

  const abrir = () => {
    setError(null);
    if (!cursoId || !materiaId) {
      setError('Elegí el curso y la materia.');
      return;
    }
    const iso = aISO(fecha);
    if (!iso) {
      setError('Escribí la fecha como DD/MM/AAAA (por ejemplo 10/11/2026).');
      return;
    }
    router.push({
      pathname: '/admin/asistencia/[cursoId]/[materiaId]',
      params: { cursoId, materiaId, fecha: iso },
    });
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
      <ScrollView contentContainerStyle={styles.contenido}>
        <BotonVolver etiqueta="Panel" />
        <Text style={styles.title}>Cargar asistencia atrasada</Text>
        <Text style={styles.subtitle}>
          Para pasar a la app las asistencias que se tomaron en papel. Las horas se escriben a mano en la
          pantalla siguiente.
        </Text>

        <Text style={styles.label}>1. Curso ({anio})</Text>
        <View style={styles.chips}>
          {opciones.map((o) => (
            <Pressable
              key={o.cursoId}
              onPress={() => {
                setCursoId(o.cursoId);
                setMateriaId(null);
              }}
              style={[styles.chip, cursoId === o.cursoId && styles.chipElegido]}
            >
              <Text style={[styles.chipTxt, cursoId === o.cursoId && styles.chipTxtElegido]}>{o.cursoLabel}</Text>
            </Pressable>
          ))}
          {opciones.length === 0 && <Text style={styles.vacio}>No hay cursos con materias asignadas.</Text>}
        </View>

        {cursoElegido && (
          <>
            <Text style={styles.label}>2. Materia</Text>
            <View style={styles.chips}>
              {cursoElegido.materias.map((m) => (
                <Pressable
                  key={m.id}
                  onPress={() => setMateriaId(m.id)}
                  style={[styles.chip, materiaId === m.id && styles.chipElegido]}
                >
                  <Text style={[styles.chipTxt, materiaId === m.id && styles.chipTxtElegido]}>{m.nombre}</Text>
                </Pressable>
              ))}
            </View>
          </>
        )}

        <Text style={styles.label}>3. Fecha de la clase</Text>
        <TextInput
          style={styles.input}
          value={fecha}
          onChangeText={setFecha}
          placeholder="DD/MM/AAAA"
          placeholderTextColor={theme.colors.muted}
          maxLength={10}
          keyboardType="numbers-and-punctuation"
        />
        <Text style={styles.ayuda}>No puede ser una fecha futura ni de otro año lectivo.</Text>

        {error && <Text style={styles.error}>{error}</Text>}

        <View style={styles.botones}>
          <AppButton title="Abrir asistencia" onPress={abrir} />
          <View style={{ height: theme.spacing.sm }} />
          <AppButton title="Volver" variant="secondary" onPress={() => router.back()} />
        </View>
      </ScrollView>
    </SafeAreaView>
  );
}

const styles = StyleSheet.create({
  container: { flex: 1, backgroundColor: theme.colors.background },
  contenido: { padding: theme.spacing.lg, width: '100%', maxWidth: 640, alignSelf: 'center' },
  title: { fontSize: theme.typography.title, fontWeight: '700', color: theme.colors.text },
  subtitle: { fontSize: theme.typography.body, color: theme.colors.muted, marginTop: theme.spacing.xs, lineHeight: 20 },
  label: { fontSize: theme.typography.subtitle, fontWeight: '700', color: theme.colors.text, marginTop: theme.spacing.lg },
  chips: { flexDirection: 'row', flexWrap: 'wrap', gap: theme.spacing.xs, marginTop: theme.spacing.sm },
  chip: {
    paddingVertical: 8,
    paddingHorizontal: 12,
    borderRadius: 20,
    borderWidth: 1.5,
    borderColor: theme.colors.primary,
    backgroundColor: 'white',
  },
  chipElegido: { backgroundColor: theme.colors.primary },
  chipTxt: { color: theme.colors.primary, fontWeight: '700', fontSize: theme.typography.small },
  chipTxtElegido: { color: 'white' },
  vacio: { color: theme.colors.muted },
  input: {
    marginTop: theme.spacing.sm,
    width: 160,
    backgroundColor: theme.colors.surface,
    borderWidth: 1,
    borderColor: theme.colors.border,
    borderRadius: theme.radius.md,
    paddingHorizontal: theme.spacing.md,
    paddingVertical: 10,
    fontSize: theme.typography.body,
    color: theme.colors.text,
  },
  ayuda: { fontSize: theme.typography.small, color: theme.colors.muted, marginTop: 4 },
  error: { color: theme.colors.danger, marginTop: theme.spacing.md, fontSize: theme.typography.body },
  botones: { marginTop: theme.spacing.lg },
});
