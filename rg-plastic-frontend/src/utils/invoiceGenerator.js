// src/utils/invoiceGenerator.js
import jsPDF from 'jspdf';
import 'jspdf-autotable';
import { formatMXN, formatUSD } from '../api/currencyService';

/**
 * Genera una factura en formato PDF con conversión de divisas.
 * @param {object} orderData - Datos del pedido de venta.
 * @param {object} clientData - Datos del cliente.
 * @param {number} exchangeRate - Tipo de cambio USD → MXN.
 */
export const generateInvoice = (orderData, clientData, exchangeRate) => {
  const doc = new jsPDF();
  
  // ===========================
  // CONFIGURACIÓN DE FUENTES
  // ===========================
  const primaryColor = [25, 118, 210]; // Azul MUI
  const textColor = [0, 0, 0];
  
  // ===========================
  // ENCABEZADO
  // ===========================
  doc.setFillColor(...primaryColor);
  doc.rect(0, 0, 210, 35, 'F'); // Rectángulo superior
  
  doc.setFontSize(24);
  doc.setTextColor(255, 255, 255);
  doc.setFont(undefined, 'bold');
  doc.text('FACTURA', 105, 15, { align: 'center' });
  
  doc.setFontSize(10);
  doc.setFont(undefined, 'normal');
  doc.text('RG Plastic S.A. de C.V.', 105, 23, { align: 'center' });
  doc.text('RFC: RGP123456ABC', 105, 28, { align: 'center' });
  
  // ===========================
  // DATOS DE LA FACTURA
  // ===========================
  doc.setTextColor(...textColor);
  doc.setFontSize(10);
  
  // Columna izquierda
  doc.setFont(undefined, 'bold');
  doc.text('Folio:', 15, 45);
  doc.text('Fecha de Emisión:', 15, 51);
  doc.text('Fecha de Vencimiento:', 15, 57);
  doc.text('Tipo de Cambio:', 15, 63);
  
  doc.setFont(undefined, 'normal');
  doc.text(orderData.order_number || 'N/A', 50, 45);
  doc.text(new Date(orderData.order_date).toLocaleDateString('es-MX'), 50, 51);
  
  // Calcular fecha de vencimiento (términos de pago del cliente)
  const dueDate = new Date(orderData.order_date);
  dueDate.setDate(dueDate.getDate() + (clientData.payment_terms || 30));
  doc.text(dueDate.toLocaleDateString('es-MX'), 50, 57);
  
  doc.text(`${formatMXN(1)} = ${formatUSD(1 / exchangeRate)}`, 50, 63);
  
  // Columna derecha
  doc.setFont(undefined, 'bold');
  doc.text('Estado:', 130, 45);
  doc.setFont(undefined, 'normal');
  
  const statusColors = {
    QUOTE: [128, 128, 128],
    CONFIRMED: [33, 150, 243],
    COMPLETED: [76, 175, 80],
    CANCELLED: [244, 67, 54]
  };
  
  const statusColor = statusColors[orderData.status] || [0, 0, 0];
  doc.setTextColor(...statusColor);
  doc.text(orderData.status || 'N/A', 150, 45);
  doc.setTextColor(...textColor);
  
  // ===========================
  // SECCIÓN CLIENTE
  // ===========================
  doc.setFillColor(240, 240, 240);
  doc.rect(15, 70, 180, 30, 'F');
  
  doc.setFontSize(11);
  doc.setFont(undefined, 'bold');
  doc.text('DATOS DEL CLIENTE', 17, 77);
  
  doc.setFontSize(9);
  doc.setFont(undefined, 'normal');
  doc.text(`Nombre: ${clientData.name || 'N/A'}`, 17, 84);
  doc.text(`RFC: ${clientData.tax_id || 'N/A'}`, 17, 90);
  doc.text(`Dirección: ${clientData.address || 'N/A'}`, 17, 96);
  
  // ===========================
  // TABLA DE PRODUCTOS
  // ===========================
  const tableData = orderData.products.map(product => {
    const priceUSD = parseFloat(product.price);
    const priceMXN = priceUSD * exchangeRate;
    const subtotalUSD = priceUSD * product.quantity;
    const subtotalMXN = priceMXN * product.quantity;
    
    return [
      product.sku,
      product.description,
      product.quantity,
      product.unit,
      formatUSD(priceUSD),
      formatMXN(priceMXN),
      formatUSD(subtotalUSD),
      formatMXN(subtotalMXN)
    ];
  });
  
  doc.autoTable({
    startY: 105,
    head: [['SKU', 'Descripción', 'Cant.', 'Unidad', 'P.U. (USD)', 'P.U. (MXN)', 'Subtotal (USD)', 'Subtotal (MXN)']],
    body: tableData,
    theme: 'grid',
    headStyles: { 
      fillColor: primaryColor,
      fontSize: 8,
      fontStyle: 'bold',
      halign: 'center'
    },
    bodyStyles: { 
      fontSize: 8 
    },
    columnStyles: {
      0: { cellWidth: 20, halign: 'center' },
      1: { cellWidth: 45 },
      2: { cellWidth: 15, halign: 'center' },
      3: { cellWidth: 15, halign: 'center' },
      4: { cellWidth: 22, halign: 'right' },
      5: { cellWidth: 22, halign: 'right' },
      6: { cellWidth: 24, halign: 'right' },
      7: { cellWidth: 24, halign: 'right' }
    },
    styles: {
      lineColor: [200, 200, 200],
      lineWidth: 0.1
    }
  });
  
  // ===========================
  // SECCIÓN DE TOTALES
  // ===========================
  const finalY = doc.lastAutoTable.finalY + 10;
  
  const subtotalUSD = parseFloat(orderData.subtotal);
  const taxUSD = parseFloat(orderData.tax_amount);
  const totalUSD = parseFloat(orderData.total);
  
  const subtotalMXN = subtotalUSD * exchangeRate;
  const taxMXN = taxUSD * exchangeRate;
  const totalMXN = totalUSD * exchangeRate;
  
  // Recuadro de totales
  doc.setFillColor(250, 250, 250);
  doc.rect(110, finalY - 5, 85, 45, 'F');
  
  doc.setFontSize(9);
  doc.setFont(undefined, 'normal');
  
  // Columna USD
  doc.text('Subtotal (USD):', 115, finalY);
  doc.text('IVA 16% (USD):', 115, finalY + 6);
  
  doc.setTextColor(...primaryColor);
  doc.setFont(undefined, 'bold');
  doc.setFontSize(11);
  doc.text('TOTAL (USD):', 115, finalY + 15);
  
  // Columna MXN
  doc.setFont(undefined, 'normal');
  doc.setFontSize(9);
  doc.setTextColor(...textColor);
  doc.text('Subtotal (MXN):', 115, finalY + 22);
  doc.text('IVA 16% (MXN):', 115, finalY + 28);
  
  doc.setTextColor(...primaryColor);
  doc.setFont(undefined, 'bold');
  doc.setFontSize(12);
  doc.text('TOTAL (MXN):', 115, finalY + 37);
  
  // Valores alineados a la derecha
  doc.setFont(undefined, 'normal');
  doc.setFontSize(9);
  doc.setTextColor(...textColor);
  doc.text(formatUSD(subtotalUSD), 190, finalY, { align: 'right' });
  doc.text(formatUSD(taxUSD), 190, finalY + 6, { align: 'right' });
  
  doc.setFont(undefined, 'bold');
  doc.setFontSize(11);
  doc.setTextColor(...primaryColor);
  doc.text(formatUSD(totalUSD), 190, finalY + 15, { align: 'right' });
  
  doc.setFont(undefined, 'normal');
  doc.setFontSize(9);
  doc.setTextColor(...textColor);
  doc.text(formatMXN(subtotalMXN), 190, finalY + 22, { align: 'right' });
  doc.text(formatMXN(taxMXN), 190, finalY + 28, { align: 'right' });
  
  doc.setFont(undefined, 'bold');
  doc.setFontSize(12);
  doc.setTextColor(...primaryColor);
  doc.text(formatMXN(totalMXN), 190, finalY + 37, { align: 'right' });
  
  // ===========================
  // NOTAS Y TÉRMINOS
  // ===========================
  if (orderData.notes) {
    doc.setFontSize(9);
    doc.setFont(undefined, 'bold');
    doc.setTextColor(...textColor);
    doc.text('Notas:', 15, finalY + 52);
    
    doc.setFont(undefined, 'normal');
    doc.setFontSize(8);
    const splitNotes = doc.splitTextToSize(orderData.notes, 180);
    doc.text(splitNotes, 15, finalY + 58);
  }
  
  // ===========================
  // PIE DE PÁGINA
  // ===========================
  doc.setFillColor(...primaryColor);
  doc.rect(0, 275, 210, 22, 'F');
  
  doc.setFontSize(8);
  doc.setTextColor(255, 255, 255);
  doc.setFont(undefined, 'normal');
  doc.text('Gracias por su preferencia', 105, 282, { align: 'center' });
  doc.text('Este documento es una representación impresa de un comprobante fiscal digital', 105, 287, { align: 'center' });
  doc.text('RG Plastic S.A. de C.V. | Av. Tecnológico #123, Aguascalientes, AGS | Tel: (449) 123-4567', 105, 292, { align: 'center' });
  
  // ===========================
  // GUARDAR PDF
  // ===========================
  const fileName = `Factura_${orderData.order_number || 'N/A'}_${new Date().toISOString().slice(0, 10)}.pdf`;
  doc.save(fileName);
  
  return fileName;
};