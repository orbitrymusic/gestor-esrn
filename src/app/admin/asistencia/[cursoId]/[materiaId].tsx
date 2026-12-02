// Admin · Asistencia de una fecha pasada, con hora escrita a mano.
import React from 'react';
import { SafeAreaView, StyleSheet, View } from 'react-native';
import { useLocalSearchParams, useRouter } from 'expo-router';
import { theme } from '../../../../constants/theme';
import { BotonVolver } from '../../../../components/ui/BotonVolver';
import { AppButton } from '../../../../components/ui/AppButton';
import { AsistenciaLista } from '../../../../components/asistencia/AsistenciaLista';

export default function AsistenciaAtrasadaListaScreen() {
  const { cursoId, materiaId, fecha } = useLocalSearchParams<{
    cursoId: string;
    materiaId: string;
    fecha: string;
  }>();
  const router = useRouter();

  return (
    <SafeAreaView style={styles.container}>
      <View style={styles.arriba}>
        <BotonVolver etiqueta="Elegir curso y fecha" />
      </View>
      <AsistenciaLista
        cursoId={cursoId}
        materiaId={materiaId}
        fecha={fecha}
        modoAdmin
        onSalida={(f, claseId, hora) =>
          router.push({
            pathname: '/admin/asistencia/salida',
            params: {
              clase: claseId,
              alumnoId: f.fkAlumno,
              nombre: `${f.apellido}, ${f.nombre}`,
              hora: hora ?? '',
            },
          })
        }
      />
      <View style={styles.footer}>
        <AppButton title="Volver" variant="secondary" onPress={() => router.back()} />
      </View>
    </SafeAreaView>
  );
}

const styles = StyleSheet.create({
  container: { flex: 1, backgroundColor: theme.colors.background },
  footer: { padding: theme.spacing.md },
  arriba: { paddingHorizontal: theme.spacing.md, paddingTop: theme.spacing.sm },
});
