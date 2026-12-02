// Vista de la ficha del alumno: lo acumulado en la materia, TPs, trayectorias
// del área, salidas con motivo, detalle por día y contacto de la familia.
import React from 'react';
import { View, Text, StyleSheet } from 'react-native';
import { theme } from '../../constants/theme';
import type { FichaAlumno } from '../../features/alumnos/ficha.service';

const ESTADO_TP: Record<string, { fondo: string; texto: string }> = {
  pendiente: { fondo: '#FEE2E2', texto: 'Pendiente' },
  entregado: { fondo: '#DBEAFE', texto: 'Entregado' },
  devuelto: { fondo: '#FEF3C7', texto: 'Devuelto' },
  aprobado: { fondo: '#DCFCE7', texto: 'Aprobado' },
};

const SITUACION: Record<string, { fondo: string; texto: string }> = {
  aprobada: { fondo: '#DCFCE7', texto: 'Aprobada' },
  adeudada: { fondo: '#FEE2E2', texto: 'Adeudada' },
  cursando: { fondo: '#DBEAFE', texto: 'Cursando' },
};

const VIA: Record<string, string> = {
  cursada: 'por cursada',
  regularizacion: 'por guía y defensa',
  externa: 'por vía externa',
  forzada_sage: '⚠️ forzada por SAGE',
};

const CONTACTO: Record<string, string> = {
  email_padre: 'Email padre',
  tel_padre: 'Teléfono padre',
  email_madre: 'Email madre',
  tel_madre: 'Teléfono madre',
  email_tutor: 'Email tutor',
  tel_tutor: 'Teléfono tutor',
  email_personal: 'Email del alumno',
};

function fecha(iso: string): string {
  const [a, m, d] = iso.slice(0, 10).split('-');
  return `${d}/${m}/${a}`;
}

function Dato({ valor, etiqueta, alerta }: { valor: string | number; etiqueta: string; alerta?: boolean }) {
  return (
    <View style={[styles.dato, alerta && styles.datoAlerta]}>
      <Text style={styles.datoValor}>{valor}</Text>
      <Text style={styles.datoEtiqueta}>{etiqueta}</Text>
    </View>
  );
}

function Seccion({ titulo, children }: { titulo: string; children: React.ReactNode }) {
  return (
    <View style={styles.seccion}>
      <Text style={styles.seccionTitulo}>{titulo}</Text>
      {children}
    </View>
  );
}

export function FichaAlumnoVista({ ficha }: { ficha: FichaAlumno }) {
  const r = ficha.resumen;
  const tpsAdeudados = ficha.tps.filter((t) => t.estado === 'pendiente' || t.estado === 'devuelto');
  const adeudaArea = ficha.trayectorias.some((t) => t.situacion === 'adeudada');
  const contacto = ficha.contacto
    ? Object.entries(ficha.contacto).filter(([, v]) => v)
    : [];

  return (
    <View>
      <Text style={styles.curso}>
        {ficha.alumno.curso_actual ? `Curso actual: ${ficha.alumno.curso_actual}` : 'Sin matrícula activa'}
        {!ficha.alumno.activo ? ' · dado de baja' : ''}
      </Text>
      {adeudaArea && (
        <Text style={styles.alertaArea}>Adeuda trayectoria de años anteriores de {ficha.area}</Text>
      )}

      <Seccion titulo="Asistencia y desempeño acumulados en esta materia">
        <View style={styles.datos}>
          <Dato
            valor={r.pct_asistencia == null ? '—' : `${r.pct_asistencia}%`}
            etiqueta={`Asistencia (${r.presentes} de ${r.clases} clases)`}
            alerta={r.pct_asistencia != null && r.pct_asistencia < 75}
          />
          <Dato valor={r.tardes} etiqueta="Llegadas tarde" />
          <Dato valor={r.no_trabaja} etiqueta="Veces que no trabajó" alerta={r.no_trabaja > 0} />
          <Dato valor={r.participa} etiqueta="Veces que participó" />
          <Dato valor={r.salidas} etiqueta="Salidas del aula" />
        </View>
      </Seccion>

      <Seccion titulo={`Trabajos prácticos · adeuda ${tpsAdeudados.length} de ${ficha.tps.length}`}>
        {ficha.tps.length === 0 && <Text style={styles.vacio}>Todavía no hay trabajos prácticos.</Text>}
        {ficha.tps.map((t) => (
          <View key={t.nombre} style={styles.linea}>
            <Text style={styles.lineaTxt}>{t.nombre}</Text>
            <Text style={[styles.badge, { backgroundColor: ESTADO_TP[t.estado]?.fondo }]}>
              {ESTADO_TP[t.estado]?.texto}
              {t.estado === 'aprobado' && t.nota != null ? ` · ${t.nota}` : ''}
              {t.devoluciones > 0 ? ` · ${t.devoluciones} dev.` : ''}
            </Text>
          </View>
        ))}
      </Seccion>

      <Seccion titulo={`Trayectorias de ${ficha.area}`}>
        {ficha.trayectorias.length === 0 && <Text style={styles.vacio}>Sin trayectorias cargadas.</Text>}
        {ficha.trayectorias.map((t) => (
          <View key={t.anio_del_ciclo} style={styles.linea}>
            <Text style={styles.lineaTxt}>
              {t.anio_del_ciclo}° año{t.anio_lectivo ? ` (${t.anio_lectivo})` : ''}
              {t.via ? ` · ${VIA[t.via]}` : ''}
              {t.origen === 'pase' ? ' · pase' : ''}
              {t.perdida_por_correlatividad ? ' · perdida por correlatividad' : ''}
              {t.proxima_a_rendir ? ' · próxima a rendir' : ''}
            </Text>
            <Text style={[styles.badge, { backgroundColor: SITUACION[t.situacion]?.fondo }]}>
              {SITUACION[t.situacion]?.texto}
            </Text>
          </View>
        ))}
      </Seccion>

      <Seccion titulo={`Salidas con motivo (${ficha.salidas.length})`}>
        {ficha.salidas.length === 0 && <Text style={styles.vacio}>No registra salidas.</Text>}
        {ficha.salidas.map((s, i) => (
          <View key={i} style={styles.linea}>
            <Text style={styles.lineaTxt}>
              {fecha(s.fecha)} · {s.salida} → {s.regreso ?? 'sin regreso'}
              {s.minutos != null ? ` (${s.minutos} min)` : ''}
            </Text>
            <Text style={styles.motivo}>{s.motivo === 'Otro' ? `Otro: ${s.otro_motivo}` : s.motivo}</Text>
          </View>
        ))}
      </Seccion>

      <Seccion titulo="Detalle por día">
        {ficha.dias.length === 0 && <Text style={styles.vacio}>Todavía no hay clases registradas.</Text>}
        {ficha.dias.map((d) => (
          <View key={d.fecha} style={styles.linea}>
            <Text style={styles.lineaTxt}>{fecha(d.fecha)}</Text>
            <Text style={styles.dia}>
              {d.presente ? (d.tarde ? `✓ Tarde ${d.hora ?? ''}` : `✓ ${d.hora ?? ''}`) : '✗ Ausente'}
              {d.presente && !d.trabaja ? '  ✏️ No trabajó' : ''}
              {d.presente && d.participa ? '  🗣️ Participó' : ''}
              {d.salidas > 0 ? `  🚪 ${d.salidas}` : ''}
            </Text>
          </View>
        ))}
      </Seccion>

      {ficha.contacto && (
        <Seccion titulo="Contacto de la familia">
          {contacto.length === 0 && <Text style={styles.vacio}>Sin datos de contacto cargados.</Text>}
          {contacto.map(([k, v]) => (
            <View key={k} style={styles.linea}>
              <Text style={styles.lineaTxt}>{CONTACTO[k] ?? k}</Text>
              <Text style={styles.motivo}>{v}</Text>
            </View>
          ))}
        </Seccion>
      )}

      {!!ficha.alumno.observaciones && (
        <Seccion titulo="Observaciones">
          <Text style={styles.lineaTxt}>{ficha.alumno.observaciones}</Text>
        </Seccion>
      )}
    </View>
  );
}

const styles = StyleSheet.create({
  curso: { fontSize: theme.typography.body, color: theme.colors.primary, fontWeight: '600', marginTop: 2 },
  alertaArea: {
    marginTop: theme.spacing.sm,
    backgroundColor: '#FEE2E2',
    borderWidth: 1,
    borderColor: '#F87171',
    color: '#B91C1C',
    fontWeight: '800',
    padding: theme.spacing.sm,
    borderRadius: theme.radius.sm,
    overflow: 'hidden',
  },
  seccion: {
    marginTop: theme.spacing.md,
    backgroundColor: theme.colors.surface,
    borderWidth: 1,
    borderColor: theme.colors.border,
    borderRadius: theme.radius.md,
    padding: theme.spacing.md,
  },
  seccionTitulo: { fontSize: theme.typography.subtitle, fontWeight: '800', color: theme.colors.text, marginBottom: theme.spacing.sm },
  datos: { flexDirection: 'row', flexWrap: 'wrap', gap: theme.spacing.sm },
  dato: {
    minWidth: 120,
    flexGrow: 1,
    backgroundColor: theme.colors.background,
    borderRadius: theme.radius.sm,
    padding: theme.spacing.sm,
  },
  datoAlerta: { backgroundColor: '#FEE2E2' },
  datoValor: { fontSize: 22, fontWeight: '800', color: theme.colors.text },
  datoEtiqueta: { fontSize: theme.typography.small, color: theme.colors.muted },
  linea: {
    flexDirection: 'row',
    justifyContent: 'space-between',
    alignItems: 'center',
    gap: theme.spacing.sm,
    paddingVertical: 6,
    borderBottomWidth: 1,
    borderBottomColor: theme.colors.background,
  },
  lineaTxt: { flex: 1, fontSize: theme.typography.body, color: theme.colors.text },
  badge: {
    fontSize: theme.typography.small,
    fontWeight: '800',
    color: theme.colors.text,
    paddingHorizontal: 8,
    paddingVertical: 3,
    borderRadius: theme.radius.sm,
    overflow: 'hidden',
  },
  motivo: { fontSize: theme.typography.small, color: theme.colors.text, fontWeight: '700' },
  dia: { fontSize: theme.typography.small, color: theme.colors.text },
  vacio: { color: theme.colors.muted, fontSize: theme.typography.body },
});
