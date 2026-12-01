import React, { useCallback, useState } from 'react';
import {
  View,
  Text,
  StyleSheet,
  SafeAreaView,
  FlatList,
  Pressable,
  ActivityIndicator,
} from 'react-native';
import { useFocusEffect, useLocalSearchParams, useRouter } from 'expo-router';
import { supabase } from '../../../../../../lib/supabase/client';
import { theme } from '../../../../../../constants/theme';
import {
  abrirClase,
  listaAsistencia,
  marcarAsistencia,
  marcarParticipa,
  marcarTrabaja,
  registrarRegreso,
} from '../../../../../../features/asistencia/asistencia.service';
import type { ClaseAbierta, FilaAsistencia } from '../../../../../../features/asistencia/asistencia.types';

const COLOR_SALIDA = { nunca: '#9CA3AF', afuera: theme.colors.danger, volvio: theme.colors.success };

function formatoFecha(iso: string): string {
  const [a, m, d] = iso.split('-');
  return a && m && d ? `${d}/${m}/${a}` : iso;
}

export default function AsistenciaScreen() {
  const { cursoId, materiaId } = useLocalSearchParams<{ cursoId: string; materiaId: string }>();
  const router = useRouter();

  const [titulo, setTitulo] = useState('');
  const [clase, setClase] = useState<ClaseAbierta | null>(null);
  const [filas, setFilas] = useState<FilaAsistencia[]>([]);
  const [cargando, setCargando] = useState(true);
  const [ocupado, setOcupado] = useState<string | null>(null); // alumno con una acción en curso
  const [error, setError] = useState<string | null>(null);

  const cargar = useCallback(async () => {
    setError(null);
    try {
      const [m, c, abierta] = await Promise.all([
        supabase.from('materias').select('nombre').eq('id', materiaId).maybeSingle(),
        supabase.from('cursos').select('agrupamiento, turno').eq('id', cursoId).maybeSingle(),
        abrirClase(cursoId, materiaId),
      ]);
      setTitulo(
        `${m.data?.nombre ?? 'Materia'} — ${c.data ? `${c.data.agrupamiento} ${c.data.turno}` : 'Curso'}`
      );
      setClase(abierta);
      setFilas(await listaAsistencia(cursoId, materiaId));
    } catch (e) {
      setError(e instanceof Error ? e.message : 'No se pudo cargar la asistencia.');
    } finally {
      setCargando(false);
    }
  }, [cursoId, materiaId]);

  // Se recarga cada vez que se vuelve a esta pantalla (por ejemplo, después de elegir el motivo de una salida).
  useFocusEffect(
    useCallback(() => {
      cargar();
    }, [cargar])
  );

  const puedeCargar = !!clase?.puedeCargar && !!clase?.claseId;

  // Ejecuta una acción de un alumno y recarga la lista.
  const accion = async (alumnoId: string, fn: () => Promise<unknown>) => {
    if (!puedeCargar || ocupado) return;
    setOcupado(alumnoId);
    setError(null);
    try {
      await fn();
      setFilas(await listaAsistencia(cursoId, materiaId));
    } catch (e) {
      setError(e instanceof Error ? e.message : 'No se pudo guardar.');
    } finally {
      setOcupado(null);
    }
  };

  const irAAlumno = (f: FilaAsistencia, salida: boolean) => {
    router.push({
      pathname: '/teacher/curso/[cursoId]/materia/[materiaId]/alumno/[alumnoId]',
      params: {
        cursoId,
        materiaId,
        alumnoId: f.fkAlumno,
        nombre: `${f.apellido}, ${f.nombre}`,
        clase: clase?.claseId ?? '',
        salida: salida ? '1' : '0',
      },
    });
  };

  const tocarSalida = (f: FilaAsistencia) => {
    if (!puedeCargar || !f.presente || ocupado) return;
    if (f.estadoSalida === 'afuera') {
      accion(f.fkAlumno, () => registrarRegreso(clase!.claseId!, f.fkAlumno));
    } else {
      irAAlumno(f, true); // el motivo es obligatorio: se elige en la pantalla del alumno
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
      <View style={styles.header}>
        <Text style={styles.title}>{titulo}</Text>
        <Text style={styles.subtitle}>
          Asistencia del {clase?.fecha ? formatoFecha(clase.fecha) : 'día'}
          {' · '}
          {filas.filter((f) => f.presente).length} presentes de {filas.length}
        </Text>
        {!puedeCargar && (
          <Text style={styles.consulta}>
            Solo consulta: la carga la hace el docente a cargo de esta materia.
          </Text>
        )}
        {error && <Text style={styles.error}>{error}</Text>}
      </View>

      <View style={styles.columnas}>
        <Text style={[styles.colTxt, { flex: 1.6 }]}>ALUMNO</Text>
        <Text style={styles.colTxt}>ASISTENCIA</Text>
        <Text style={styles.colTxt}>SALIDA</Text>
        <Text style={[styles.colTxt, { flex: 1.6 }]}>DESEMPEÑO</Text>
      </View>

      <FlatList
        data={filas}
        keyExtractor={(f) => f.fkAlumno}
        contentContainerStyle={styles.lista}
        ListEmptyComponent={<Text style={styles.vacio}>No hay alumnos matriculados en este curso.</Text>}
        renderItem={({ item: f }) => {
          const deshabilitado = !puedeCargar || ocupado === f.fkAlumno;
          const sinPresente = !f.presente;
          return (
            <View style={[styles.card, f.adeudaArea && styles.cardRoja]}>
              <View style={styles.fila}>
                <View style={{ flex: 1.6 }}>
                  <Text style={[styles.apellido, f.adeudaArea && styles.textoBlanco]}>{f.apellido}</Text>
                  <Text style={[styles.nombre, f.adeudaArea && styles.textoBlanco]}>{f.nombre}</Text>
                </View>

                {/* Presente / Tarde */}
                <View style={styles.celda}>
                  <Pressable
                    disabled={deshabilitado}
                    onPress={() =>
                      accion(f.fkAlumno, () => marcarAsistencia(clase!.claseId!, f.fkAlumno, !f.presente))
                    }
                    style={[styles.check, f.presente && (f.tarde ? styles.checkTarde : styles.checkOk)]}
                  >
                    {f.presente && <Text style={styles.checkTxt}>✓</Text>}
                  </Pressable>
                  <Text style={[styles.mini, f.adeudaArea && styles.textoBlanco]}>
                    {f.presente ? (f.tarde ? 'Tarde' : 'Presente') : 'Presente'}
                  </Text>
                </View>

                {/* Salida / Regreso */}
                <View style={styles.celda}>
                  <Pressable
                    disabled={deshabilitado || sinPresente}
                    onPress={() => tocarSalida(f)}
                    style={[
                      styles.salida,
                      { backgroundColor: COLOR_SALIDA[f.estadoSalida] },
                      sinPresente && styles.apagado,
                    ]}
                  />
                  <Text style={[styles.mini, f.adeudaArea && styles.textoBlanco]}>
                    {f.estadoSalida === 'afuera' ? 'Regreso' : 'Salida'}
                    {f.salidas > 0 ? ` (${f.salidas})` : ''}
                  </Text>
                </View>

                {/* No trabaja */}
                <View style={styles.celda}>
                  <Pressable
                    disabled={deshabilitado || sinPresente}
                    onPress={() => accion(f.fkAlumno, () => marcarTrabaja(clase!.claseId!, f.fkAlumno, !f.trabaja))}
                    style={[styles.toggle, !f.trabaja && styles.toggleNoTrabaja, sinPresente && styles.apagado]}
                  >
                    <Text style={styles.emoji}>✏️</Text>
                  </Pressable>
                  <Text style={[styles.mini, f.adeudaArea && styles.textoBlanco]}>No trabaja</Text>
                </View>

                {/* Participa */}
                <View style={styles.celda}>
                  <Pressable
                    disabled={deshabilitado || sinPresente}
                    onPress={() =>
                      accion(f.fkAlumno, () => marcarParticipa(clase!.claseId!, f.fkAlumno, !f.participa))
                    }
                    style={[styles.toggle, f.participa && styles.toggleParticipa, sinPresente && styles.apagado]}
                  >
                    <Text style={styles.emoji}>🗣️</Text>
                  </Pressable>
                  <Text style={[styles.mini, f.adeudaArea && styles.textoBlanco]}>Participa</Text>
                </View>
              </View>

              <Pressable onPress={() => irAAlumno(f, false)} style={styles.info}>
                <Text style={styles.infoTxt}>INFORMACIÓN</Text>
              </Pressable>
              {f.adeudaArea && (
                <Text style={styles.adeuda}>Adeuda trayectoria de años anteriores del área</Text>
              )}
            </View>
          );
        }}
      />
    </SafeAreaView>
  );
}

const styles = StyleSheet.create({
  container: { flex: 1, backgroundColor: theme.colors.background },
  header: { paddingHorizontal: theme.spacing.md, paddingTop: theme.spacing.lg, paddingBottom: theme.spacing.sm },
  title: { fontSize: 20, fontWeight: '700', color: theme.colors.text },
  subtitle: { fontSize: theme.typography.body, color: theme.colors.muted, marginTop: 2 },
  consulta: {
    marginTop: theme.spacing.sm,
    backgroundColor: theme.colors.badgeAdminBg,
    color: theme.colors.text,
    padding: theme.spacing.sm,
    borderRadius: theme.radius.sm,
    fontSize: theme.typography.small,
  },
  error: { marginTop: theme.spacing.sm, color: theme.colors.danger, fontSize: theme.typography.body },
  columnas: { flexDirection: 'row', paddingHorizontal: theme.spacing.md, paddingVertical: 4 },
  colTxt: { flex: 1, fontSize: 11, fontWeight: '800', color: theme.colors.text, textAlign: 'center' },
  lista: { paddingHorizontal: theme.spacing.md, paddingBottom: theme.spacing.xl },
  vacio: { color: theme.colors.muted, marginTop: theme.spacing.lg },
  card: {
    backgroundColor: theme.colors.surface,
    borderWidth: 1,
    borderColor: theme.colors.border,
    borderRadius: theme.radius.md,
    padding: theme.spacing.sm,
    marginBottom: theme.spacing.sm,
  },
  cardRoja: { backgroundColor: '#DC2626', borderColor: '#991B1B' },
  fila: { flexDirection: 'row', alignItems: 'center' },
  apellido: { fontSize: 13, fontWeight: '800', color: theme.colors.text },
  nombre: { fontSize: 12, color: theme.colors.text },
  textoBlanco: { color: 'white' },
  celda: { flex: 1, alignItems: 'center' },
  mini: { fontSize: 10, color: theme.colors.text, marginTop: 3, textAlign: 'center' },
  check: {
    width: 34,
    height: 34,
    borderWidth: 2,
    borderColor: theme.colors.text,
    borderRadius: 4,
    backgroundColor: 'white',
    alignItems: 'center',
    justifyContent: 'center',
  },
  checkOk: { backgroundColor: theme.colors.success, borderColor: theme.colors.success },
  checkTarde: { backgroundColor: theme.colors.warning, borderColor: theme.colors.warning },
  checkTxt: { color: 'white', fontSize: 20, fontWeight: '800' },
  salida: { width: 44, height: 26, borderRadius: 6, borderWidth: 1, borderColor: '#6B7280' },
  toggle: {
    width: 38,
    height: 34,
    borderRadius: 17,
    borderWidth: 2,
    borderColor: theme.colors.border,
    backgroundColor: 'white',
    alignItems: 'center',
    justifyContent: 'center',
  },
  toggleNoTrabaja: { borderColor: theme.colors.danger, backgroundColor: '#FEE2E2' },
  toggleParticipa: { borderColor: theme.colors.success, backgroundColor: '#DCFCE7' },
  emoji: { fontSize: 17 },
  apagado: { opacity: 0.35 },
  info: {
    marginTop: theme.spacing.sm,
    borderWidth: 1,
    borderColor: theme.colors.text,
    borderRadius: 20,
    paddingVertical: 5,
    alignItems: 'center',
    backgroundColor: 'white',
  },
  infoTxt: { fontSize: 11, fontWeight: '800', color: theme.colors.text },
  adeuda: { color: 'white', fontSize: 11, fontWeight: '700', marginTop: 4, textAlign: 'center' },
});
