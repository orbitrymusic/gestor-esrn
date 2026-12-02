import React, { useState } from 'react';
import {
  View,
  Text,
  TextInput,
  StyleSheet,
  Pressable,
  ActivityIndicator,
  KeyboardAvoidingView,
  Platform,
} from 'react-native';
import { SafeAreaView } from 'react-native-safe-area-context';
import { useRouter } from 'expo-router';
import { useSession } from '../features/auth/session.provider';
import { enviarRecuperacion } from '../features/auth/auth.service';
import { AppButton } from '../components/ui/AppButton';
import { theme } from '../constants/theme';

export default function LoginScreen() {
  const { login } = useSession();
  const router = useRouter();

  const [email, setEmail] = useState('');
  const [password, setPassword] = useState('');
  const [enviando, setEnviando] = useState(false);
  const [error, setError] = useState<string | null>(null);
  const [aviso, setAviso] = useState<string | null>(null);

  const handleLogin = async () => {
    setError(null);
    setAviso(null);
    if (!email.trim() || !password) {
      setError('Completá tu email y tu contraseña.');
      return;
    }
    setEnviando(true);
    try {
      await login(email, password);
      router.replace('/'); // "/" redirige según el rol (admin o profesor)
    } catch (e) {
      setError(e instanceof Error ? e.message : 'No se pudo iniciar sesión.');
    } finally {
      setEnviando(false);
    }
  };

  const handleOlvide = async () => {
    setError(null);
    setAviso(null);
    if (!email.trim()) {
      setError('Escribí tu email arriba y volvé a tocar "¿Olvidaste tu contraseña?".');
      return;
    }
    setEnviando(true);
    try {
      await enviarRecuperacion(email);
      setAviso('Si el email está registrado, te enviamos un correo para elegir una nueva contraseña.');
    } catch (e) {
      setError(e instanceof Error ? e.message : 'No se pudo enviar el correo.');
    } finally {
      setEnviando(false);
    }
  };

  const handleNuevoDocente = () => {
    setError(null);
    setAviso('Próximamente: el registro de docentes nuevos con aprobación del administrador.');
  };

  return (
    <SafeAreaView style={styles.container}>
      <KeyboardAvoidingView
        style={styles.inner}
        behavior={Platform.OS === 'ios' ? 'padding' : undefined}
      >
        <Text style={styles.title}>GestorESRN</Text>
        <Text style={styles.subtitle}>Ingresá con tu email y contraseña</Text>

        <Text style={styles.label}>Email</Text>
        <TextInput
          style={styles.input}
          value={email}
          onChangeText={setEmail}
          placeholder="nombre@escuela.edu.ar"
          placeholderTextColor={theme.colors.muted}
          autoCapitalize="none"
          autoCorrect={false}
          keyboardType="email-address"
          textContentType="emailAddress"
          autoComplete="email"
          editable={!enviando}
        />

        <Text style={styles.label}>Contraseña</Text>
        <TextInput
          style={styles.input}
          value={password}
          onChangeText={setPassword}
          placeholder="Tu contraseña"
          placeholderTextColor={theme.colors.muted}
          secureTextEntry
          textContentType="password"
          autoComplete="password"
          editable={!enviando}
          onSubmitEditing={handleLogin}
        />

        {error && <Text style={styles.error}>{error}</Text>}
        {aviso && <Text style={styles.aviso}>{aviso}</Text>}

        <View style={styles.button}>
          {enviando ? (
            <ActivityIndicator size="large" color={theme.colors.secondary} />
          ) : (
            <AppButton title="Ingresar" variant="secondary" onPress={handleLogin} />
          )}
        </View>

        <Pressable onPress={handleOlvide} disabled={enviando} style={styles.link}>
          <Text style={styles.linkText}>¿Olvidaste tu contraseña?</Text>
        </Pressable>

        <Pressable onPress={handleNuevoDocente} disabled={enviando} style={styles.link}>
          <Text style={styles.linkMuted}>
            ¿Sos docente nuevo? <Text style={styles.linkText}>Creá tu cuenta</Text>
          </Text>
        </Pressable>
      </KeyboardAvoidingView>
    </SafeAreaView>
  );
}

const styles = StyleSheet.create({
  container: { flex: 1, backgroundColor: theme.colors.background },
  inner: {
    flex: 1,
    justifyContent: 'center',
    padding: theme.spacing.lg,
    width: '100%',
    maxWidth: 440,
    alignSelf: 'center',
  },
  title: { fontSize: 30, fontWeight: '800', color: theme.colors.secondary, textAlign: 'center' },
  subtitle: {
    fontSize: theme.typography.body,
    color: theme.colors.muted,
    textAlign: 'center',
    marginTop: theme.spacing.xs,
    marginBottom: theme.spacing.lg,
  },
  label: {
    fontSize: theme.typography.small,
    fontWeight: '700',
    color: theme.colors.text,
    marginTop: theme.spacing.sm,
    marginBottom: 4,
  },
  input: {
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
  aviso: { color: theme.colors.success, marginTop: theme.spacing.md, fontSize: theme.typography.body },
  button: { marginTop: theme.spacing.lg, minHeight: 46, justifyContent: 'center' },
  link: { marginTop: theme.spacing.md, alignItems: 'center' },
  linkText: { color: theme.colors.primary, fontWeight: '700', fontSize: theme.typography.body },
  linkMuted: { color: theme.colors.muted, fontSize: theme.typography.body },
});
