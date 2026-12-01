import React, { useEffect, useState } from 'react';
import { View, Text, StyleSheet, SafeAreaView } from 'react-native';
import { useLocalSearchParams } from 'expo-router';
import { supabase } from '../../../../../../lib/supabase/client';
import { theme } from '../../../../../../constants/theme';

export default function AsistenciaScreen() {
  const { cursoId, materiaId } = useLocalSearchParams<{ cursoId: string; materiaId: string }>();
  const [titulo, setTitulo] = useState('');

  // Nombre de la materia y del curso, leídos de la base.
  useEffect(() => {
    let montado = true;
    Promise.all([
      supabase.from('materias').select('nombre').eq('id', materiaId).maybeSingle(),
      supabase.from('cursos').select('agrupamiento, turno').eq('id', cursoId).maybeSingle(),
    ]).then(([m, c]) => {
      if (!montado) return;
      const materia = m.data?.nombre ?? 'Materia';
      const curso = c.data ? `${c.data.agrupamiento} ${c.data.turno}` : 'Curso';
      setTitulo(`${materia} — ${curso}`);
    });
    return () => {
      montado = false;
    };
  }, [cursoId, materiaId]);

  return (
    <SafeAreaView style={styles.container}>
      <View style={styles.badge}>
        <Text style={styles.badgeText}>Próximamente</Text>
      </View>
      <Text style={styles.title}>Pantalla de Asistencia</Text>
      <Text style={styles.subtitle}>{titulo}</Text>
      <Text style={styles.hint}>
        Acá va a vivir la carga de Presente / Salida-Regreso / No trabaja / Participa,
        con la lógica de Clase_Dictada y el cálculo automático de Tarde.
      </Text>
    </SafeAreaView>
  );
}

const styles = StyleSheet.create({
  container: { flex: 1, backgroundColor: theme.colors.background, padding: theme.spacing.lg },
  badge: {
    alignSelf: 'flex-start',
    backgroundColor: theme.colors.warning,
    paddingHorizontal: theme.spacing.sm,
    paddingVertical: 4,
    borderRadius: theme.radius.sm,
    marginTop: theme.spacing.lg,
  },
  badgeText: { color: 'white', fontWeight: '700', fontSize: theme.typography.small },
  title: {
    fontSize: theme.typography.title,
    fontWeight: '700',
    color: theme.colors.text,
    marginTop: theme.spacing.md,
  },
  subtitle: {
    fontSize: theme.typography.subtitle,
    color: theme.colors.primary,
    fontWeight: '600',
    marginTop: theme.spacing.xs,
  },
  hint: {
    fontSize: theme.typography.body,
    color: theme.colors.muted,
    marginTop: theme.spacing.lg,
    lineHeight: 20,
  },
});
