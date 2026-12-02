import React from 'react';
import { StyleSheet } from 'react-native';
import { SafeAreaView } from 'react-native-safe-area-context';
import { useLocalSearchParams, useRouter } from 'expo-router';
import { theme } from '../../../../../../constants/theme';
import { BotonVolver } from '../../../../../../components/ui/BotonVolver';
import { AsistenciaLista } from '../../../../../../components/asistencia/AsistenciaLista';
import type { FilaAsistencia } from '../../../../../../features/asistencia/asistencia.types';

// Asistencia del día para el docente (fecha y hora las pone la base).
export default function AsistenciaScreen() {
  const { cursoId, materiaId } = useLocalSearchParams<{ cursoId: string; materiaId: string }>();
  const router = useRouter();

  const irAAlumno = (f: FilaAsistencia, claseId: string | null, salida: boolean) => {
    router.push({
      pathname: '/teacher/curso/[cursoId]/materia/[materiaId]/alumno/[alumnoId]',
      params: {
        cursoId,
        materiaId,
        alumnoId: f.fkAlumno,
        nombre: `${f.apellido}, ${f.nombre}`,
        clase: claseId ?? '',
        salida: salida ? '1' : '0',
      },
    });
  };

  return (
    <SafeAreaView style={styles.container}>
      <AsistenciaLista
        cursoId={cursoId}
        materiaId={materiaId}
        pie={<BotonVolver etiqueta="Mis materias" />}
        onSalida={(f, claseId) => irAAlumno(f, claseId, true)}
        onInfo={(f, claseId) => irAAlumno(f, claseId, false)}
        onTps={(titulo) =>
          router.push({
            pathname: '/teacher/curso/[cursoId]/materia/[materiaId]/tps',
            params: { cursoId, materiaId, titulo },
          })
        }
      />
    </SafeAreaView>
  );
}

const styles = StyleSheet.create({
  container: { flex: 1, backgroundColor: theme.colors.background },
});
