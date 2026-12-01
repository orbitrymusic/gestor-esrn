import React, { createContext, useCallback, useContext, useEffect, useState } from 'react';
import { supabase } from '../../lib/supabase/client';
import type { SessionUser } from './auth.types';
import { cerrarSesion, iniciarSesion, obtenerPersonalDeSesion } from './auth.service';

type SessionContextValue = {
  user: SessionUser | null;
  // true mientras se recupera una sesión guardada al abrir la app
  isLoading: boolean;
  login: (email: string, password: string) => Promise<void>;
  logout: () => Promise<void>;
};

const SessionContext = createContext<SessionContextValue | undefined>(undefined);

export function SessionProvider({ children }: { children: React.ReactNode }) {
  const [user, setUser] = useState<SessionUser | null>(null);
  const [isLoading, setIsLoading] = useState(true);

  useEffect(() => {
    let montado = true;

    // 1) Al abrir la app: si quedó una sesión guardada, recuperar el usuario.
    supabase.auth.getSession().then(async ({ data }) => {
      if (data.session) {
        try {
          const personal = await obtenerPersonalDeSesion(data.session.user.id);
          if (montado) setUser(personal);
        } catch {
          // la cuenta ya no está habilitada o no hay conexión: se pide login de nuevo
          await supabase.auth.signOut().catch(() => {});
        }
      }
      if (montado) setIsLoading(false);
    });

    // 2) Si la sesión se cierra (logout, token vencido), volver al login.
    const { data: sub } = supabase.auth.onAuthStateChange((event, session) => {
      if (event === 'SIGNED_OUT' || !session) {
        setUser(null);
      }
    });

    return () => {
      montado = false;
      sub.subscription.unsubscribe();
    };
  }, []);

  const login = useCallback(async (email: string, password: string) => {
    const authUserId = await iniciarSesion(email, password);
    try {
      setUser(await obtenerPersonalDeSesion(authUserId));
    } catch (e) {
      await supabase.auth.signOut().catch(() => {});
      throw e;
    }
  }, []);

  const logout = useCallback(async () => {
    await cerrarSesion();
    setUser(null);
  }, []);

  return (
    <SessionContext.Provider value={{ user, isLoading, login, logout }}>
      {children}
    </SessionContext.Provider>
  );
}

export function useSession() {
  const ctx = useContext(SessionContext);
  if (!ctx) {
    throw new Error('useSession debe usarse dentro de un <SessionProvider>');
  }
  return ctx;
}
