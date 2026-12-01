import React, { useState } from 'react';
import {
  View,
  Text,
  TextInput,
  StyleSheet,
  SafeAreaView,
  Pressable,
  ActivityIndicator,
} from 'react-native';
import { useLocalSearchParams, useRouter } from 'expo-router';
import { theme } from '../../../../../../../constants/theme';
import { AppButton } from '../../../../../../../components/ui/AppButton';
import { registrarSalida } from '../../../../../../../features/asistencia/asistencia.service';
import type { MotivoSalida } from '../../../../../../../features/asistencia/asistencia.types';

const MOTIVOS: MotivoSalida[] = ['Baño', 'Fotocopias', 'Otro'];

// Pantalla Información del Alumno.
// Por ahora: elegir el MOTIVO de una salida (obligatorio). La salida se registra
// recién al confirmar el motivo, con la hora del servidor.
// La ficha completa (trayectorias, TPs adeudados, salidas) llega en la próxima etapa.
export default function AlumnoScreen() {
  const { alumnoId, nombre, clase, salida } = useLocalSearchParams<{
    alumnoId: string;
    nombre: string;
    clase: string;
    salida: string;
  }>();
  const router = useRouter();
  const modoSalida = salida === '1' && !!clase;

  const [motivo, setMotivo] = useState<MotivoSalida | null>(null);
  const [otro, setOtro] = useState('');
  const [enviando, setEnviando] = useState(false);
  const [error, setError] = useState<string | null>(null);

  const confirmar = async () => {
    setError(null);
    if (!motivo) {
      setError('Elegí el motivo de la salida.');
      return;
    }
    if (motivo === 'Otro' && !otro.trim()) {
      setError('Escribí cuál es el motivo.');
      return;
    }
    setEnviando(true);
    try {
      await registrarSalida(clase, alumnoId, motivo, motivo === 'Otro' ? otro : undefined);
      router.back(); // vuelve a la asistencia, que se recarga sola
    } catch (e) {
      setError(e instanceof Error ? e.message : 'No se pudo registrar la salida.');
      setEnviando(false);
    }
  };

  return (
    <SafeAreaView style={styles.container}>
      <Text style={styles.title}>{nombre}</Text>

      {modoSalida ? (
        <>
          <Text style={styles.subtitle}>Motivo de la salida (obligatorio)</Text>
          <View style={styles.motivos}>
            {MOTIVOS.map((m) => (
              <Pressable
                key={m}
                onPress={() => setMotivo(m)}
                disabled={enviando}
                style={[styles.motivo, motivo === m && styles.motivoElegido]}
              >
                <Text style={[styles.motivoTxt, motivo === m && styles.motivoTxtElegido]}>
                  {m === 'Otro' ? 'Otros' : m}
                </Text>
              </Pressable>
            ))}
          </View>

          {motivo === 'Otro' && (
            <TextInput
              style={styles.input}
              value={otro}
              onChangeText={setOtro}
              placeholder="¿A dónde va?"
              placeholderTextColor={theme.colors.muted}
              editable={!enviando}
            />
          )}

          {error && <Text style={styles.error}>{error}</Text>}

          <View style={styles.botones}>
            {enviando ? (
              <ActivityIndicator size="large" color={theme.colors.primary} />
            ) : (
              <>
                <AppButton title="Registrar salida" onPress={confirmar} />
                <View style={{ height: theme.spacing.sm }} />
                <AppButton title="Cancelar" variant="secondary" onPress={() => router.back()} />
              </>
            )}
          </View>
        </>
      ) : (
        <>
          <Text style={styles.hint}>
            La ficha completa del alumno (trayectorias, trabajos adeudados y salidas con motivo)
            llega en la próxima etapa.
          </Text>
          <View style={styles.botones}>
            <AppButton title="Volver" variant="secondary" onPress={() => router.back()} />
          </View>
        </>
      )}
    </SafeAreaView>
  );
}

const styles = StyleSheet.create({
  container: {
    flex: 1,
    backgroundColor: theme.colors.background,
    padding: theme.spacing.lg,
    width: '100%',
    maxWidth: 520,
    alignSelf: 'center',
  },
  title: { fontSize: theme.typography.title, fontWeight: '700', color: theme.colors.text, marginTop: theme.spacing.md },
  subtitle: { fontSize: theme.typography.subtitle, color: theme.colors.muted, marginTop: theme.spacing.sm },
  motivos: { flexDirection: 'row', flexWrap: 'wrap', gap: theme.spacing.sm, marginTop: theme.spacing.md },
  motivo: {
    paddingVertical: 12,
    paddingHorizontal: theme.spacing.md,
    borderRadius: theme.radius.md,
    borderWidth: 2,
    borderColor: theme.colors.primary,
    backgroundColor: 'white',
  },
  motivoElegido: { backgroundColor: theme.colors.primary },
  motivoTxt: { fontWeight: '700', color: theme.colors.primary, fontSize: theme.typography.body },
  motivoTxtElegido: { color: 'white' },
  input: {
    marginTop: theme.spacing.md,
    backgroundColor: theme.colors.surface,
    borderWidth: 1,
    borderColor: theme.colors.border,
    borderRadius: theme.radius.md,
    paddingHorizontal: theme.spacing.md,
    paddingVertical: 12,
    fontSize: theme.typography.body,
    color: theme.colors.text,
  },
  error: { color: theme.colors.danger, marginTop: theme.spacing.md, fontSize: theme.typography.body },
  hint: { fontSize: theme.typography.body, color: theme.colors.muted, marginTop: theme.spacing.md, lineHeight: 20 },
  botones: { marginTop: theme.spacing.lg },
});
