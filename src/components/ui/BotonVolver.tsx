// Botón "Volver" que va al FINAL de cada pantalla (no arriba: arriba choca con la
// barra de estado del celular). Las pantallas usan SafeAreaView de
// react-native-safe-area-context, así este botón nunca queda tapado por la barra
// de navegación de Android.
// Si no hay pantalla anterior (por ejemplo, se recargó la página en el navegador),
// lleva al inicio, así ninguna pantalla queda sin salida.
import React from 'react';
import { Pressable, Text, StyleSheet } from 'react-native';
import { useRouter } from 'expo-router';
import { theme } from '../../constants/theme';

// etiqueta: a dónde vuelve, por ejemplo "Mis materias" → "‹ Volver a Mis materias"
export function BotonVolver({ etiqueta }: { etiqueta?: string }) {
  const router = useRouter();
  const volver = () => {
    if (router.canGoBack()) {
      router.back();
    } else {
      router.replace('/');
    }
  };
  return (
    <Pressable
      onPress={volver}
      accessibilityRole="button"
      style={({ pressed }) => [styles.boton, pressed && { opacity: 0.85 }]}
    >
      <Text style={styles.texto}>‹ {etiqueta ? `Volver a ${etiqueta}` : 'Volver'}</Text>
    </Pressable>
  );
}

const styles = StyleSheet.create({
  boton: {
    alignSelf: 'stretch',
    backgroundColor: theme.colors.secondary,
    borderRadius: theme.radius.md,
    paddingVertical: 14,
    paddingHorizontal: theme.spacing.md,
    alignItems: 'center',
    marginTop: theme.spacing.lg,
    marginBottom: theme.spacing.md,
  },
  texto: { color: 'white', fontSize: theme.typography.subtitle, fontWeight: '700' },
});
