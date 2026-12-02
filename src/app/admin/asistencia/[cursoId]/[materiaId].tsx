// Admin · Asistencia de una fecha pasada, con hora escrita a mano.
import React from 'react';
import { StyleSheet } from 'react-native';
import { SafeAreaView } from 'react-native-safe-area-context';
import { useLocalSearchParams, useRouter } from 'expo-router';
import { theme } from '../../../../constants/theme';
import { BotonVolver } from '../../../../components/ui/BotonVolver';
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
      <AsistenciaLista
        cursoId={cursoId}
        materiaId={materiaId}
        fecha={fecha}
        modoAdmin
        pie={<BotonVolver etiqueta="elegir curso y fecha" />}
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
    </SafeAreaView>
  );
}

const styles = StyleSheet.create({
  container: { flex: 1, backgroundColor: theme.colors.background },
  footer: { padding: theme.spacing.md },
  arriba: { paddingHorizontal: theme.spacing.md, paddingTop: theme.spacing.sm },
});
