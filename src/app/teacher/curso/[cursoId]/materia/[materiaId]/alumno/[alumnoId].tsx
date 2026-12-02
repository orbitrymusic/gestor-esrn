import React, { useCallback, useState } from 'react';
import { View, Text, StyleSheet, SafeAreaView, ScrollView, ActivityIndicator } from 'react-native';
import { useFocusEffect, useLocalSearchParams, useRouter } from 'expo-router';
import { theme } from '../../../../../../../constants/theme';
import { BotonVolver } from '../../../../../../../components/ui/BotonVolver';
import { AppButton } from '../../../../../../../components/ui/AppButton';
import { MotivoSalidaForm } from '../../../../../../../components/asistencia/MotivoSalidaForm';
import { FichaAlumnoVista } from '../../../../../../../components/alumnos/FichaAlumnoVista';
import { obtenerFicha, type FichaAlumno } from '../../../../../../../features/alumnos/ficha.service';

// Pantalla Información del Alumno.
//   salida=1 → elegir el MOTIVO de una salida (obligatorio); se registra al confirmar.
//   si no    → ficha del alumno: lo acumulado en esta materia, TPs, trayectorias, salidas.
export default function AlumnoScreen() {
  const { cursoId, materiaId, alumnoId, nombre, clase, salida } = useLocalSearchParams<{
    cursoId: string;
    materiaId: string;
    alumnoId: string;
    nombre: string;
    clase: string;
    salida: string;
  }>();
  const router = useRouter();
  const modoSalida = salida === '1' && !!clase;

  const [ficha, setFicha] = useState<FichaAlumno | null>(null);
  const [error, setError] = useState<string | null>(null);

  useFocusEffect(
    useCallback(() => {
      if (modoSalida) return;
      setError(null);
      obtenerFicha(alumnoId, cursoId, materiaId)
        .then(setFicha)
        .catch((e) => setError(e instanceof Error ? e.message : 'No se pudo cargar la ficha.'));
    }, [modoSalida, alumnoId, cursoId, materiaId])
  );

  if (modoSalida) {
    return (
      <SafeAreaView style={styles.container}>
        <View style={styles.contenido}>
          <BotonVolver />
          <Text style={styles.title}>{nombre}</Text>
          <MotivoSalidaForm
            claseId={clase}
            alumnoId={alumnoId}
            onListo={() => router.back()} // vuelve a la asistencia, que se recarga sola
            onCancelar={() => router.back()}
          />
        </View>
      </SafeAreaView>
    );
  }

  return (
    <SafeAreaView style={styles.container}>
      <ScrollView contentContainerStyle={styles.contenido}>
        <BotonVolver />
        <Text style={styles.title}>{nombre}</Text>
        {error && <Text style={styles.error}>{error}</Text>}
        {!ficha && !error && <ActivityIndicator style={{ marginTop: 30 }} size="large" color={theme.colors.primary} />}
        {ficha && <FichaAlumnoVista ficha={ficha} />}
        <View style={styles.botones}>
          <AppButton title="Volver" variant="secondary" onPress={() => router.back()} />
        </View>
      </ScrollView>
    </SafeAreaView>
  );
}

const styles = StyleSheet.create({
  container: { flex: 1, backgroundColor: theme.colors.background },
  contenido: { padding: theme.spacing.lg, width: '100%', maxWidth: 720, alignSelf: 'center' },
  title: { fontSize: theme.typography.title, fontWeight: '700', color: theme.colors.text, marginTop: theme.spacing.sm },
  error: { color: theme.colors.danger, marginTop: theme.spacing.md, fontSize: theme.typography.body },
  botones: { marginTop: theme.spacing.lg, marginBottom: theme.spacing.lg },
});
