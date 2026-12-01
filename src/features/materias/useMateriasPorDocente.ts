import { useCallback, useEffect, useState } from 'react';
import { useSession } from '../auth/session.provider';
import { listMateriasPorDocente } from './materias.service';
import type { MateriaDictada } from './materias.types';

export function useMateriasPorDocente() {
  const { user } = useSession();
  const [materias, setMaterias] = useState<MateriaDictada[]>([]);
  const [isLoading, setIsLoading] = useState(true);
  const [error, setError] = useState<string | null>(null);

  const cargar = useCallback(async () => {
    if (!user) return;
    setIsLoading(true);
    setError(null);
    try {
      setMaterias(await listMateriasPorDocente(user.id));
    } catch (e) {
      setError(e instanceof Error ? e.message : 'No se pudieron cargar las materias.');
    } finally {
      setIsLoading(false);
    }
  }, [user]);

  useEffect(() => {
    cargar();
  }, [cargar]);

  return { materias, isLoading, error, recargar: cargar };
}
