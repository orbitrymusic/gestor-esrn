// Lista de asistencia compartida por el docente (día de hoy) y el admin (cargas atrasadas).
//
// Docente: sin fecha ni hora → la base usa la fecha y la hora del servidor.
// Admin:   modoAdmin + fecha → aparece el campo "Hora", que se usa en cada
//          Presente / Salida / Regreso (para pasar planillas de papel).
import React, { useCallback, useState } from 'react';
import {
  View,
  Text,
  StyleSheet,
  FlatList,
  Pressable,
  ActivityIndicator,
  TextInput,
} from 'react-native';
import { useFocusEffect } from 'expo-router';
import { supabase } from '../../lib/supabase/client';
import { theme } from '../../constants/theme';
import {
  abrirClase,
  listaAsistencia,
  marcarAsistencia,
  marcarParticipa,
  marcarTrabaja,
  registrarRegreso,
} from '../../features/asistencia/asistencia.service';
import type { ClaseAbierta, FilaAsistencia } from '../../features/asistencia/asistencia.types';

const COLOR_SALIDA = { nunca: '#9CA3AF', afuera: theme.colors.danger, volvio: theme.colors.success };
const HORA_VALIDA = /^([01]\d|2[0-3]):[0-5]\d$/;

export function formatoFecha(iso: string): string {
  const [a, m, d] = iso.split('-');
  return a && m && d ? `${d}/${m}/${a}` : iso;
}

type Props = {
  cursoId: string;
  materiaId: string;
  fecha?: string; // AAAA-MM-DD (solo admin)
  modoAdmin?: boolean;
  // Salida: abrir la elección de motivo (obligatorio). hora solo en modo admin.
  onSalida: (fila: FilaAsistencia, claseId: string, hora?: string) => void;
  onInfo?: (fila: FilaAsistencia, claseId: string | null) => void; // sin onInfo no se muestra el botón
  onTps?: (titulo: string) => void; // sin onTps no se muestra el acceso a los TPs
  pie?: React.ReactNode; // va al final de la lista (por ejemplo, el botón Volver)
};

export function AsistenciaLista({ cursoId, materiaId, fecha, modoAdmin, onSalida, onInfo, onTps, pie }: Props) {
  const [titulo, setTitulo] = useState('');
  const [clase, setClase] = useState<ClaseAbierta | null>(null);
  const [filas, setFilas] = useState<FilaAsistencia[]>([]);
  const [cargando, setCargando] = useState(true);
  const [ocupado, setOcupado] = useState<string | null>(null); // alumno con una acción en curso
  const [error, setError] = useState<string | null>(null);
  const [hora, setHora] = useState('13:00'); // solo modo admin

  const cargar = useCallback(async () => {
    setError(null);
    try {
      const [m, c, abierta] = await Promise.all([
        supabase.from('materias').select('nombre').eq('id', materiaId).maybeSingle(),
        supabase.from('cursos').select('agrupamiento, turno').eq('id', cursoId).maybeSingle(),
        abrirClase(cursoId, materiaId, fecha),
      ]);
      setTitulo(
        `${m.data?.nombre ?? 'Materia'} — ${c.data ? `${c.data.agrupamiento} ${c.data.turno}` : 'Curso'}`
      );
      setClase(abierta);
      setFilas(await listaAsistencia(cursoId, materiaId, fecha));
    } catch (e) {
      setError(e instanceof Error ? e.message : 'No se pudo cargar la asistencia.');
    } finally {
      setCargando(false);
    }
  }, [cursoId, materiaId, fecha]);

  // Se recarga cada vez que se vuelve a la pantalla (por ejemplo, después de elegir el motivo de una salida).
  useFocusEffect(
    useCallback(() => {
      cargar();
    }, [cargar])
  );

  const puedeCargar = !!clase?.puedeCargar && !!clase?.claseId;
  const horaAdmin = modoAdmin ? hora.trim() : undefined;
  const horaOk = !modoAdmin || HORA_VALIDA.test(hora.trim());

  // Ejecuta una acción de un alumno y recarga la lista.
  const accion = async (alumnoId: string, fn: () => Promise<unknown>) => {
    if (!puedeCargar || ocupado) return;
    if (!horaOk) {
      setError('Escribí la hora con el formato HH:MM (por ejemplo 13:05).');
      return;
    }
    setOcupado(alumnoId);
    setError(null);
    try {
      await fn();
      setFilas(await listaAsistencia(cursoId, materiaId, fecha));
    } catch (e) {
      setError(e instanceof Error ? e.message : 'No se pudo guardar.');
    } finally {
      setOcupado(null);
    }
  };

  const tocarSalida = (f: FilaAsistencia) => {
    if (!puedeCargar || !f.presente || ocupado) return;
    if (!horaOk) {
      setError('Escribí la hora con el formato HH:MM (por ejemplo 13:05).');
      return;
    }
    if (f.estadoSalida === 'afuera') {
      accion(f.fkAlumno, () => registrarRegreso(clase!.claseId!, f.fkAlumno, horaAdmin));
    } else {
      onSalida(f, clase!.claseId!, horaAdmin); // el motivo es obligatorio: se elige en otra pantalla
    }
  };

  if (cargando) {
    return <ActivityIndicator style={{ marginTop: 40 }} size="large" color={theme.colors.primary} />;
  }

  return (
    <View style={{ flex: 1 }}>
      <View style={styles.header}>
        <Text style={styles.title}>{titulo}</Text>
        <Text style={styles.subtitle}>
          Asistencia del {clase?.fecha ? formatoFecha(clase.fecha) : 'día'}
          {' · '}
          {filas.filter((f) => f.presente).length} presentes de {filas.length}
        </Text>

        {onTps && (
          <Pressable onPress={() => onTps(titulo)} style={styles.tpsBoton}>
            <Text style={styles.tpsTxt}>📚 Trabajos prácticos</Text>
          </Pressable>
        )}

        {modoAdmin && puedeCargar && (
          <View style={styles.adminBox}>
            <Text style={styles.adminTxt}>Carga atrasada · Hora para cada registro:</Text>
            <TextInput
              style={[styles.horaInput, !horaOk && styles.horaMal]}
              value={hora}
              onChangeText={setHora}
              placeholder="HH:MM"
              maxLength={5}
              keyboardType="numbers-and-punctuation"
            />
          </View>
        )}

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
        ListFooterComponent={pie ? <View>{pie}</View> : null}
        renderItem={({ item: f }) => {
          const deshabilitado = !puedeCargar || ocupado === f.fkAlumno;
          const sinPresente = !f.presente;
          return (
            <View style={[styles.card, f.adeudaArea && styles.cardRoja]}>
              <View style={styles.fila}>
                <View style={{ flex: 1.6 }}>
                  <Text style={[styles.apellido, f.adeudaArea && styles.textoBlanco]}>{f.apellido}</Text>
                  <Text style={[styles.nombre, f.adeudaArea && styles.textoBlanco]}>{f.nombre}</Text>
                  {modoAdmin && f.horaAsistencia && (
                    <Text style={[styles.mini, f.adeudaArea && styles.textoBlanco, { textAlign: 'left' }]}>
                      {f.horaAsistencia.slice(0, 5)}
                    </Text>
                  )}
                </View>

                {/* Presente / Tarde */}
                <View style={styles.celda}>
                  <Pressable
                    disabled={deshabilitado}
                    onPress={() =>
                      accion(f.fkAlumno, () =>
                        marcarAsistencia(clase!.claseId!, f.fkAlumno, !f.presente, horaAdmin)
                      )
                    }
                    style={[styles.check, f.presente && (f.tarde ? styles.checkTarde : styles.checkOk)]}
                  >
                    {f.presente && <Text style={styles.checkTxt}>✓</Text>}
                  </Pressable>
                  <Text style={[styles.mini, f.adeudaArea && styles.textoBlanco]}>
                    {f.presente && f.tarde ? 'Tarde' : 'Presente'}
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

              {onInfo && (
                <Pressable onPress={() => onInfo(f, clase?.claseId ?? null)} style={styles.info}>
                  <Text style={styles.infoTxt}>INFORMACIÓN</Text>
                </Pressable>
              )}
              {f.adeudaArea && (
                <Text style={styles.adeuda}>Adeuda trayectoria de años anteriores del área</Text>
              )}
            </View>
          );
        }}
      />
    </View>
  );
}

const styles = StyleSheet.create({
  header: { paddingHorizontal: theme.spacing.md, paddingTop: theme.spacing.lg, paddingBottom: theme.spacing.sm },
  title: { fontSize: 20, fontWeight: '700', color: theme.colors.text },
  subtitle: { fontSize: theme.typography.body, color: theme.colors.muted, marginTop: 2 },
  tpsBoton: {
    alignSelf: 'flex-start',
    marginTop: theme.spacing.sm,
    borderWidth: 1.5,
    borderColor: theme.colors.primary,
    borderRadius: 18,
    paddingHorizontal: 12,
    paddingVertical: 6,
    backgroundColor: 'white',
  },
  tpsTxt: { color: theme.colors.primary, fontWeight: '800', fontSize: theme.typography.small },
  adminBox: {
    marginTop: theme.spacing.sm,
    flexDirection: 'row',
    alignItems: 'center',
    gap: theme.spacing.sm,
    backgroundColor: '#FEF3C7',
    padding: theme.spacing.sm,
    borderRadius: theme.radius.sm,
  },
  adminTxt: { flex: 1, fontSize: theme.typography.small, fontWeight: '700', color: theme.colors.text },
  horaInput: {
    width: 70,
    backgroundColor: 'white',
    borderWidth: 1,
    borderColor: theme.colors.border,
    borderRadius: theme.radius.sm,
    paddingHorizontal: 8,
    paddingVertical: 6,
    fontSize: theme.typography.body,
    textAlign: 'center',
    color: theme.colors.text,
  },
  horaMal: { borderColor: theme.colors.danger, borderWidth: 2 },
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
  // Adeuda trayectoria: rojo suave para que se sigan viendo los íconos y sus rebordes.
  cardRoja: { backgroundColor: '#FEE2E2', borderColor: '#F87171', borderWidth: 2 },
  fila: { flexDirection: 'row', alignItems: 'center' },
  apellido: { fontSize: 13, fontWeight: '800', color: theme.colors.text },
  nombre: { fontSize: 12, color: theme.colors.text },
  textoBlanco: { color: '#7F1D1D' }, // texto sobre la tarjeta roja suave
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
  adeuda: { color: '#B91C1C', fontSize: 11, fontWeight: '700', marginTop: 4, textAlign: 'center' },
});
