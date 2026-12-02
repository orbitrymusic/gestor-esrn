// Web (PC): imprime el HTML en un marco oculto. En el diálogo de impresión del
// navegador se elige la impresora o "Guardar como PDF".
// (expo-print en web imprime la página actual, no un HTML propio; por eso se hace así.)
// En Android / iOS se usa imprimir.native.ts.
export async function imprimirHtml(html: string): Promise<void> {
  const marco = document.createElement('iframe');
  marco.style.position = 'fixed';
  marco.style.right = '0';
  marco.style.bottom = '0';
  marco.style.width = '0';
  marco.style.height = '0';
  marco.style.border = '0';
  document.body.appendChild(marco);

  const doc = marco.contentWindow?.document;
  if (!doc || !marco.contentWindow) {
    document.body.removeChild(marco);
    throw new Error('El navegador no permitió preparar la impresión.');
  }
  doc.open();
  doc.write(html);
  doc.close();

  await new Promise((r) => setTimeout(r, 300)); // que termine de dibujar los QR
  marco.contentWindow.focus();
  marco.contentWindow.print();
  setTimeout(() => document.body.removeChild(marco), 60_000);
}
