// Botón "‹ Volver" para la parte de arriba de las pantallas.
// Si no hay pantalla anterior (por ejemplo, se recargó la página en el navegador),
// lleva al inicio, así ninguna pantalla queda sin salida.
import React from 'react';
import { Pressable, Text, StyleSheet } from 'react-native';
import { useRouter } from 'expo-router';
import { theme } from '../../constants/theme';

export function BotonVolver({ etiqueta = 'Volver' }: { etiqueta?: string }) {
  const router = useRouter();
  const volver = () => {
    if (router.canGoBack()) {
      router.back();
    } else {
      router.replace('/');
    }
  };
  return (
    <Pressable onPress={volver} hitSlop={8} style={({ pressed }) => [styles.boton, pressed && { opacity: 0.6 }]}>
      <Text style={styles.texto}>‹ {etiqueta}</Text>
    </Pressable>
  );
}

const styles = StyleSheet.create({
  boton: { alignSelf: 'flex-start', paddingVertical: 6, paddingRight: 12 },
  texto: { color: theme.colors.primary, fontSize: theme.typography.subtitle, fontWeight: '700' },
});
