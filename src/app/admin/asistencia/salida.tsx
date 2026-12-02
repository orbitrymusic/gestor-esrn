// Admin · Motivo de una salida en una carga atrasada (con la hora escrita a mano).
import React from 'react';
import { Text, StyleSheet } from 'react-native';
import { SafeAreaView } from 'react-native-safe-area-context';
import { useLocalSearchParams, useRouter } from 'expo-router';
import { theme } from '../../../constants/theme';
import { MotivoSalidaForm } from '../../../components/asistencia/MotivoSalidaForm';

export default function SalidaAtrasadaScreen() {
  const { clase, alumnoId, nombre, hora } = useLocalSearchParams<{
    clase: string;
    alumnoId: string;
    nombre: string;
    hora: string;
  }>();
  const router = useRouter();

  return (
    <SafeAreaView style={styles.container}>
      <Text style={styles.title}>{nombre}</Text>
      <MotivoSalidaForm
        claseId={clase}
        alumnoId={alumnoId}
        hora={hora || undefined}
        onListo={() => router.back()}
        onCancelar={() => router.back()}
      />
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
});
