// Escanear entregas: el docente apunta la cámara a la hoja QR abrochada al TP y
// la entrega queda registrada (hora del servidor). Sirve para cualquier TP de las
// materias que tiene a cargo; la base rechaza el resto.
import React, { useRef, useState } from 'react';
import { View, Text, StyleSheet, ScrollView, Platform } from 'react-native';
import { SafeAreaView } from 'react-native-safe-area-context';
import { CameraView, useCameraPermissions, type BarcodeScanningResult } from 'expo-camera';
import { theme } from '../../constants/theme';
import { BotonVolver } from '../../components/ui/BotonVolver';
import { AppButton } from '../../components/ui/AppButton';
import { registrarEntregaQr } from '../../features/qr/qr.service';

type Registro = { id: number; tipo: 'ok' | 'info' | 'error'; titulo: string; detalle: string; hora: string };

const TEXTO: Record<string, { tipo: Registro['tipo']; titulo: string }> = {
  entregado: { tipo: 'ok', titulo: '✓ Entregado' },
  reentregado: { tipo: 'ok', titulo: '✓ Reentregado (estaba devuelto)' },
  ya_entregado: { tipo: 'info', titulo: 'Ya estaba entregado' },
  ya_aprobado: { tipo: 'info', titulo: 'Ya estaba aprobado' },
};

const COLOR = { ok: '#DCFCE7', info: '#E2E8F0', error: '#FEE2E2' };

function horaAhora(): string {
  const d = new Date();
  return `${String(d.getHours()).padStart(2, '0')}:${String(d.getMinutes()).padStart(2, '0')}`;
}

export default function EscanearScreen() {
  const [permiso, pedirPermiso] = useCameraPermissions();
  const [registros, setRegistros] = useState<Registro[]>([]);
  const [pausa, setPausa] = useState(false);
  const ultimo = useRef<{ codigo: string; cuando: number } | null>(null);
  const contador = useRef(0);

  const agregar = (r: Omit<Registro, 'id' | 'hora'>) => {
    contador.current += 1;
    setRegistros((prev) => [{ ...r, id: contador.current, hora: horaAhora() }, ...prev].slice(0, 30));
  };

  const alEscanear = async ({ data }: BarcodeScanningResult) => {
    const ahora = Date.now();
    // La cámara lee el mismo código muchas veces por segundo: se ignora por 4 segundos.
    if (pausa || (ultimo.current && ultimo.current.codigo === data && ahora - ultimo.current.cuando < 4000)) return;
    ultimo.current = { codigo: data, cuando: ahora };
    setPausa(true);
    try {
      const r = await registrarEntregaQr(data);
      const t = TEXTO[r.resultado];
      agregar({ tipo: t.tipo, titulo: `${t.titulo} · ${r.alumno}`, detalle: r.tp });
    } catch (e) {
      agregar({ tipo: 'error', titulo: 'No se registró', detalle: e instanceof Error ? e.message : String(e) });
    } finally {
      setTimeout(() => setPausa(false), 1200);
    }
  };

  let camara: React.ReactNode;
  if (!permiso) {
    camara = <Text style={styles.aviso}>Preparando la cámara…</Text>;
  } else if (!permiso.granted) {
    camara = (
      <View style={styles.permiso}>
        <Text style={styles.aviso}>Para escanear las hojas QR, la app necesita usar la cámara.</Text>
        <AppButton title="Permitir cámara" onPress={pedirPermiso} />
      </View>
    );
  } else {
    camara = (
      <View style={styles.marcoCamara}>
        <CameraView
          style={StyleSheet.absoluteFill}
          facing="back"
          barcodeScannerSettings={{ barcodeTypes: ['qr'] }}
          onBarcodeScanned={pausa ? undefined : alEscanear}
        />
        <View style={styles.mira} pointerEvents="none" />
      </View>
    );
  }

  return (
    <SafeAreaView style={styles.container}>
      <ScrollView contentContainerStyle={styles.contenido}>
        <Text style={styles.title}>Escanear entregas</Text>
        <Text style={styles.subtitle}>
          Apuntá la cámara al QR de la hoja abrochada al trabajo práctico. Cada TP escaneado queda como entregado.
        </Text>
        {Platform.OS === 'web' && (
          <Text style={styles.web}>En la PC usa la cámara web si hay una; lo ideal es el celular.</Text>
        )}

        {camara}

        <Text style={styles.seccion}>Últimos escaneos</Text>
        {registros.length === 0 && <Text style={styles.vacio}>Todavía no escaneaste ninguna hoja.</Text>}
        {registros.map((r) => (
          <View key={r.id} style={[styles.registro, { backgroundColor: COLOR[r.tipo] }]}>
            <Text style={styles.regTitulo}>
              {r.hora} · {r.titulo}
            </Text>
            <Text style={styles.regDetalle}>{r.detalle}</Text>
          </View>
        ))}
        <BotonVolver />
      </ScrollView>
    </SafeAreaView>
  );
}

const styles = StyleSheet.create({
  container: { flex: 1, backgroundColor: theme.colors.background },
  contenido: { padding: theme.spacing.lg, width: '100%', maxWidth: 560, alignSelf: 'center' },
  title: { fontSize: theme.typography.title, fontWeight: '700', color: theme.colors.text },
  subtitle: { fontSize: theme.typography.body, color: theme.colors.muted, marginTop: 2, lineHeight: 20 },
  web: { fontSize: theme.typography.small, color: theme.colors.muted, marginTop: theme.spacing.xs },
  aviso: { fontSize: theme.typography.body, color: theme.colors.text, marginVertical: theme.spacing.md },
  permiso: { marginTop: theme.spacing.md },
  marcoCamara: {
    marginTop: theme.spacing.md,
    width: '100%',
    aspectRatio: 1,
    borderRadius: theme.radius.lg,
    overflow: 'hidden',
    backgroundColor: 'black',
    alignItems: 'center',
    justifyContent: 'center',
  },
  mira: { width: '62%', aspectRatio: 1, borderWidth: 3, borderColor: 'white', borderRadius: 16, opacity: 0.85 },
  seccion: { fontSize: theme.typography.subtitle, fontWeight: '800', color: theme.colors.text, marginTop: theme.spacing.lg, marginBottom: theme.spacing.sm },
  vacio: { color: theme.colors.muted },
  registro: { borderRadius: theme.radius.sm, padding: theme.spacing.sm, marginBottom: 6 },
  regTitulo: { fontSize: theme.typography.body, fontWeight: '800', color: theme.colors.text },
  regDetalle: { fontSize: theme.typography.small, color: theme.colors.text, marginTop: 2 },
});
