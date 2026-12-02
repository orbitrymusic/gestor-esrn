// Android / iOS: diálogo de impresión del sistema (también permite guardar como PDF).
import * as Print from 'expo-print';

export async function imprimirHtml(html: string): Promise<void> {
  await Print.printAsync({ html });
}
