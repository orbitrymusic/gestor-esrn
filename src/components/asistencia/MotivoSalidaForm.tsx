// Elección del motivo de una salida (obligatorio). La salida se registra recién
// al confirmar. Lo usan el docente (hora del servidor) y el admin (hora escrita a mano).
import React, { useState } from 'react';
import { View, Text, TextInput, StyleSheet, Pressable, ActivityIndicator } from 'react-native';
import { theme } from '../../constants/theme';
import { AppButton } from '../ui/AppButton';
import { registrarSalida } from '../../features/asistencia/asistencia.service';
import type { MotivoSalida } from '../../features/asistencia/asistencia.types';

const MOTIVOS: MotivoSalida[] = ['Baño', 'Fotocopias', 'Otro'];

type Props = {
  claseId: string;
  alumnoId: string;
  hora?: string; // HH:MM, solo admin
  onListo: () => void;
  onCancelar: () => void;
};

export function MotivoSalidaForm({ claseId, alumnoId, hora, onListo, onCancelar }: Props) {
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
      await registrarSalida(claseId, alumnoId, motivo, motivo === 'Otro' ? otro : undefined, hora);
      onListo();
    } catch (e) {
      setError(e instanceof Error ? e.message : 'No se pudo registrar la salida.');
      setEnviando(false);
    }
  };

  return (
    <View>
      <Text style={styles.subtitle}>
        Motivo de la salida (obligatorio){hora ? ` · hora ${hora}` : ''}
      </Text>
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
            <AppButton title="Cancelar" variant="secondary" onPress={onCancelar} />
          </>
        )}
      </View>
    </View>
  );
}

const styles = StyleSheet.create({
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
  botones: { marginTop: theme.spacing.lg },
});
