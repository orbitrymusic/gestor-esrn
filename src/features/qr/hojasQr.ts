// Arma el HTML imprimible de las hojas QR de un TP.
//   porHoja = 1 → una hoja A4 por alumno
//   porHoja = 4 → cuatro etiquetas por hoja A4 (ahorra papel; se recortan)
// Cada una lleva: QR, nombre del alumno, TP, materia, curso y año.
import qrcode from 'qrcode-generator';
import type { HojaQr } from './qr.service';

function escapar(texto: string): string {
  return texto
    .replace(/&/g, '&amp;')
    .replace(/</g, '&lt;')
    .replace(/>/g, '&gt;')
    .replace(/"/g, '&quot;');
}

function qrSvg(codigo: string, tamanoCelda: number): string {
  const qr = qrcode(0, 'M'); // tamaño automático, corrección de errores media
  qr.addData(codigo);
  qr.make();
  return qr.createSvgTag({ cellSize: tamanoCelda, margin: 2, scalable: true });
}

function tarjeta(h: HojaQr, grande: boolean): string {
  return `
  <div class="tarjeta ${grande ? 'grande' : 'chica'}">
    <div class="marca">GestorESRN · Entrega de trabajo práctico</div>
    <div class="qr">${qrSvg(h.codigo, grande ? 8 : 4)}</div>
    <div class="alumno">${escapar(h.apellido)}, ${escapar(h.nombre)}</div>
    <div class="tp">${escapar(h.tp)}</div>
    <div class="datos">${escapar(h.materia)} · ${escapar(h.curso)} · ${h.anioLectivo}</div>
    <div class="ayuda">Abrochar al trabajo práctico. El docente escanea este código al recibirlo.</div>
  </div>`;
}

export function armarHtmlHojasQr(hojas: HojaQr[], porHoja: 1 | 4): string {
  const grande = porHoja === 1;
  const paginas: string[] = [];
  for (let i = 0; i < hojas.length; i += porHoja) {
    const grupo = hojas.slice(i, i + porHoja).map((h) => tarjeta(h, grande)).join('');
    paginas.push(`<section class="pagina ${grande ? 'una' : 'cuatro'}">${grupo}</section>`);
  }

  return `<!DOCTYPE html>
<html lang="es">
<head>
<meta charset="utf-8">
<title>Hojas QR · ${hojas[0] ? escapar(hojas[0].tp) : 'Trabajo práctico'}</title>
<style>
  @page { size: A4; margin: 12mm; }
  * { box-sizing: border-box; }
  body { margin: 0; font-family: Arial, Helvetica, sans-serif; color: #0F172A; }
  .pagina { page-break-after: always; break-after: page; width: 100%; }
  .pagina:last-child { page-break-after: auto; break-after: auto; }
  .pagina.una { height: 270mm; display: flex; align-items: center; justify-content: center; }
  .pagina.cuatro { display: grid; grid-template-columns: repeat(2, minmax(0, 1fr)); grid-template-rows: 132mm 132mm; gap: 4mm; padding: 1mm; }
  .tarjeta { border: 1.5px dashed #64748B; border-radius: 6mm; text-align: center;
             display: flex; flex-direction: column; align-items: center; justify-content: center; }
  .tarjeta.grande { width: 170mm; height: 230mm; padding: 12mm; }
  .tarjeta.chica { padding: 5mm; min-width: 0; overflow: hidden; }
  .marca { font-size: 10pt; color: #0E6FB8; font-weight: bold; letter-spacing: 0.5px; }
  .qr svg { display: block; }
  .tarjeta.grande .qr svg { width: 110mm; height: 110mm; margin: 8mm auto; }
  .tarjeta.chica .qr svg { width: 58mm; height: 58mm; margin: 3mm auto; }
  .alumno { font-weight: bold; }
  .tarjeta.grande .alumno { font-size: 22pt; }
  .tarjeta.chica .alumno { font-size: 12pt; }
  .tp { margin-top: 2mm; }
  .tarjeta.grande .tp { font-size: 16pt; }
  .tarjeta.chica .tp { font-size: 10pt; }
  .datos { color: #334155; margin-top: 1mm; }
  .tarjeta.grande .datos { font-size: 13pt; }
  .tarjeta.chica .datos { font-size: 9pt; }
  .ayuda { color: #64748B; margin-top: 3mm; }
  .tarjeta.grande .ayuda { font-size: 10pt; }
  .tarjeta.chica .ayuda { font-size: 7pt; }
</style>
</head>
<body>
${paginas.join('\n')}
</body>
</html>`;
}
