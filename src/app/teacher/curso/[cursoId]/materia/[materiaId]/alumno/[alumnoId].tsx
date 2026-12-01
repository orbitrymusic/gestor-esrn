import React from 'react';
import { View, Text, StyleSheet, SafeAreaView } from 'react-native';
import { useLocalSearchParams, useRouter } from 'expo-router';
import { theme } from '../../../../../../../constants/theme';
import { AppButton } from '../../../../../../../components/ui/AppButton';
import { MotivoSalidaForm } from '../../../../../../../components/asistencia/MotivoSalidaForm';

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

  return (
    <SafeAreaView style={styles.container}>
      <Text style={styles.title}>{nombre}</Text>

      {modoSalida ? (
        <MotivoSalidaForm
          claseId={clase}
          alumnoId={alumnoId}
          onListo={() => router.back()} // vuelve a la asistencia, que se recarga sola
          onCancelar={() => router.back()}
        />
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
  hint: { fontSize: theme.typography.body, color: theme.colors.muted, marginTop: theme.spacing.md, lineHeight: 20 },
  botones: { marginTop: theme.spacing.lg },
});
