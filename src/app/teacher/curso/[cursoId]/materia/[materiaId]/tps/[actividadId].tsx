// Entregas de un TP: estado de cada alumno y botones para cambiarlo.
//   Pendiente → [Entregó]
//   Entregado → [Devolver] [Aprobar] [Pendiente]
//   Devuelto  → [Reentregó] [Aprobar]
//   Aprobado  → nota; [Corregir] lo vuelve a "entregado"
import React, { useCallback, useState } from 'react';
import { View, Text, StyleSheet, FlatList, Pressable, ActivityIndicator } from 'react-native';
import { SafeAreaView } from 'react-native-safe-area-context';
import { useFocusEffect, useLocalSearchParams } from 'expo-router';
import { theme } from '../../../../../../../constants/theme';
import { BotonVolver } from '../../../../../../../components/ui/BotonVolver';
import {
  entregasTp,
  puedeCargar,
  registrarEntrega,
  type EntregaAlumno,
} from '../../../../../../../features/tps/tps.service';
import type { EstadoEntrega } from '../../../../../../../lib/data/mock/types';
import { generarHojasQr } from '../../../../../../../features/qr/qr.service';
import { armarHtmlHojasQr } from '../../../../../../../features/qr/hojasQr';
import { imprimirHtml } from '../../../../../../../features/qr/imprimir';

const ESTILO_ESTADO: Record<EstadoEntrega, { fondo: string; texto: string }> = {
  pendiente: { fondo: '#FEE2E2', texto: 'Pendiente' },
  entregado: { fondo: '#DBEAFE', texto: 'Entregado' },
  devuelto: { fondo: '#FEF3C7', texto: 'Devuelto' },
  aprobado: { fondo: '#DCFCE7', texto: 'Aprobado' },
};

function Boton({ titulo, onPress, color }: { titulo: string; onPress: () => void; color: string }) {
  return (
    <Pressable onPress={onPress} style={[styles.boton, { borderColor: color }]}>
      <Text style={[styles.botonTxt, { color }]}>{titulo}</Text>
    </Pressable>
  );
}

export default function EntregasTpScreen() {
  const { cursoId, materiaId, actividadId, nombreTp } = useLocalSearchParams<{
    cursoId: string;
    materiaId: string;
    actividadId: string;
    nombreTp: string;
  }>();

  const [filas, setFilas] = useState<EntregaAlumno[]>([]);
  const [cargar, setCargar] = useState(false);
  const [cargando, setCargando] = useState(true);
  const [ocupado, setOcupado] = useState<string | null>(null);
  const [eligiendoNota, setEligiendoNota] = useState<string | null>(null); // alumno al que se le está por aprobar
  const [error, setError] = useState<string | null>(null);
  const [imprimiendo, setImprimiendo] = useState(false);

  const recargar = useCallback(async () => {
    setError(null);
    try {
      const [lista, puede] = await Promise.all([entregasTp(actividadId), puedeCargar(materiaId, cursoId)]);
      setFilas(lista);
      setCargar(puede);
    } catch (e) {
      setError(e instanceof Error ? e.message : 'No se pudieron cargar las entregas.');
    } finally {
      setCargando(false);
    }
  }, [actividadId, cursoId, materiaId]);

  useFocusEffect(
    useCallback(() => {
      recargar();
    }, [recargar])
  );

  const cambiar = async (alumnoId: string, estado: EstadoEntrega, nota?: number) => {
    if (ocupado) return;
    setOcupado(alumnoId);
    setEligiendoNota(null);
    setError(null);
    try {
      await registrarEntrega(actividadId, alumnoId, estado, nota);
      setFilas(await entregasTp(actividadId));
    } catch (e) {
      setError(e instanceof Error ? e.message : 'No se pudo guardar.');
    } finally {
      setOcupado(null);
    }
  };

  // Hojas QR (opcional, a elección del docente): una por alumno o 4 etiquetas por hoja.
  const imprimirHojas = async (porHoja: 1 | 4) => {
    if (imprimiendo) return;
    setImprimiendo(true);
    setError(null);
    try {
      const hojas = await generarHojasQr(actividadId);
      if (hojas.length === 0) throw new Error('No hay alumnos con matrícula activa en este curso.');
      await imprimirHtml(armarHtmlHojasQr(hojas, porHoja));
    } catch (e) {
      setError(e instanceof Error ? e.message : 'No se pudieron generar las hojas QR.');
    } finally {
      setImprimiendo(false);
    }
  };

  if (cargando) {
    return (
      <SafeAreaView style={styles.container}>
        <ActivityIndicator style={{ marginTop: 40 }} size="large" color={theme.colors.primary} />
      </SafeAreaView>
    );
  }

  const adeudan = filas.filter((f) => f.estado === 'pendiente' || f.estado === 'devuelto').length;

  return (
    <SafeAreaView style={styles.container}>
      <FlatList
        data={filas}
        keyExtractor={(f) => f.fkAlumno}
        contentContainerStyle={styles.contenido}
        ListFooterComponent={<BotonVolver etiqueta="Trabajos prácticos" />}
        ListHeaderComponent={
          <View style={{ marginBottom: theme.spacing.md }}>
            <Text style={styles.title}>{nombreTp}</Text>
            <Text style={styles.subtitle}>
              {filas.length} alumnos · {adeudan} lo adeudan (pendiente o devuelto)
            </Text>
            {!cargar && (
              <Text style={styles.consulta}>Solo consulta: las entregas las registra el docente a cargo.</Text>
            )}
            {cargar && (
              <View style={styles.qrBox}>
                <Text style={styles.qrTitulo}>Hojas QR para abrochar a cada TP (opcional)</Text>
                {imprimiendo ? (
                  <ActivityIndicator color={theme.colors.primary} />
                ) : (
                  <View style={styles.acciones}>
                    <Boton titulo="🖨️ Una hoja por alumno" color={theme.colors.primary} onPress={() => imprimirHojas(1)} />
                    <Boton titulo="🖨️ 4 etiquetas por hoja" color={theme.colors.primary} onPress={() => imprimirHojas(4)} />
                  </View>
                )}
                <Text style={styles.detalle}>
                  En el diálogo de impresión podés elegir la impresora o "Guardar como PDF".
                </Text>
              </View>
            )}
            {error && <Text style={styles.error}>{error}</Text>}
          </View>
        }
        renderItem={({ item: f }) => {
          const est = ESTILO_ESTADO[f.estado];
          const busy = ocupado === f.fkAlumno;
          return (
            <View style={styles.card}>
              <View style={styles.fila}>
                <View style={{ flex: 1 }}>
                  <Text style={styles.apellido}>{f.apellido}</Text>
                  <Text style={styles.nombre}>{f.nombre}</Text>
                </View>
                <View style={[styles.estado, { backgroundColor: est.fondo }]}>
                  <Text style={styles.estadoTxt}>
                    {est.texto}
                    {f.estado === 'aprobado' && f.nota != null ? ` · ${f.nota}` : ''}
                  </Text>
                </View>
              </View>
              {f.devoluciones > 0 && (
                <Text style={styles.detalle}>
                  Devuelto {f.devoluciones} {f.devoluciones === 1 ? 'vez' : 'veces'}
                  {f.anotaciones ? ` · ${f.anotaciones}` : ''}
                </Text>
              )}

              {cargar && (
                <View style={styles.acciones}>
                  {busy ? (
                    <ActivityIndicator color={theme.colors.primary} />
                  ) : eligiendoNota === f.fkAlumno ? (
                    <>
                      <Text style={styles.detalle}>Nota:</Text>
                      {[7, 8, 9, 10].map((n) => (
                        <Boton key={n} titulo={String(n)} color={theme.colors.success} onPress={() => cambiar(f.fkAlumno, 'aprobado', n)} />
                      ))}
                      <Boton titulo="Cancelar" color={theme.colors.muted} onPress={() => setEligiendoNota(null)} />
                    </>
                  ) : (
                    <>
                      {f.estado === 'pendiente' && (
                        <Boton titulo="Entregó" color={theme.colors.primary} onPress={() => cambiar(f.fkAlumno, 'entregado')} />
                      )}
                      {f.estado === 'entregado' && (
                        <>
                          <Boton titulo="Devolver" color={theme.colors.warning} onPress={() => cambiar(f.fkAlumno, 'devuelto')} />
                          <Boton titulo="Aprobar" color={theme.colors.success} onPress={() => setEligiendoNota(f.fkAlumno)} />
                          <Boton titulo="Pendiente" color={theme.colors.muted} onPress={() => cambiar(f.fkAlumno, 'pendiente')} />
                        </>
                      )}
                      {f.estado === 'devuelto' && (
                        <>
                          <Boton titulo="Reentregó" color={theme.colors.primary} onPress={() => cambiar(f.fkAlumno, 'entregado')} />
                          <Boton titulo="Aprobar" color={theme.colors.success} onPress={() => setEligiendoNota(f.fkAlumno)} />
                        </>
                      )}
                      {f.estado === 'aprobado' && (
                        <Boton titulo="Corregir" color={theme.colors.muted} onPress={() => cambiar(f.fkAlumno, 'entregado')} />
                      )}
                    </>
                  )}
                </View>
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
  contenido: { padding: theme.spacing.lg, width: '100%', maxWidth: 720, alignSelf: 'center' },
  title: { fontSize: theme.typography.title, fontWeight: '700', color: theme.colors.text },
  subtitle: { fontSize: theme.typography.body, color: theme.colors.muted, marginTop: 2 },
  consulta: {
    marginTop: theme.spacing.sm,
    backgroundColor: theme.colors.badgeAdminBg,
    padding: theme.spacing.sm,
    borderRadius: theme.radius.sm,
    fontSize: theme.typography.small,
    color: theme.colors.text,
  },
  error: { color: theme.colors.danger, marginTop: theme.spacing.sm, fontSize: theme.typography.body },
  card: {
    backgroundColor: theme.colors.surface,
    borderWidth: 1,
    borderColor: theme.colors.border,
    borderRadius: theme.radius.md,
    padding: theme.spacing.sm,
    marginBottom: theme.spacing.sm,
  },
  fila: { flexDirection: 'row', alignItems: 'center' },
  apellido: { fontSize: 13, fontWeight: '800', color: theme.colors.text },
  nombre: { fontSize: 12, color: theme.colors.text },
  estado: { paddingHorizontal: 10, paddingVertical: 4, borderRadius: theme.radius.sm },
  estadoTxt: { fontSize: theme.typography.small, fontWeight: '800', color: theme.colors.text },
  detalle: { fontSize: theme.typography.small, color: theme.colors.muted, marginTop: 4 },
  acciones: { flexDirection: 'row', flexWrap: 'wrap', alignItems: 'center', gap: 6, marginTop: theme.spacing.sm },
  qrBox: {
    marginTop: theme.spacing.sm,
    padding: theme.spacing.sm,
    borderRadius: theme.radius.md,
    borderWidth: 1,
    borderColor: theme.colors.border,
    backgroundColor: theme.colors.surface,
  },
  qrTitulo: { fontSize: theme.typography.small, fontWeight: '800', color: theme.colors.text },
  boton: { borderWidth: 1.5, borderRadius: 16, paddingHorizontal: 12, paddingVertical: 5, backgroundColor: 'white' },
  botonTxt: { fontWeight: '800', fontSize: theme.typography.small },
});
