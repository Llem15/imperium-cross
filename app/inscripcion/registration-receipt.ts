import { createReceiptPdf, pdfColors } from "@/features/documents/receipt-pdf";
import { money } from "@/mocks/internal-data";
import { formatSession, scheduledSessions } from "./registration-model";
import type { WeeklySchedule } from "./registration-model";

type RegistrationReceipt = {
  approvalCode: string | null;
  status: string;
  name: string;
  plan: string;
  method: string;
  cents: number;
  schedule: WeeklySchedule;
};

export async function downloadRegistrationReceipt(receipt: RegistrationReceipt) {
  const numberLabel = receipt.approvalCode ? "Código de aprobación" : "Estado del pago";
  const identifier = receipt.approvalCode ?? receipt.status;
  const { doc, margin, right, contentWidth, write, splitText, writeTotal, save } =
    await createReceiptPdf({
      id: identifier,
      date: new Date().toISOString().slice(0, 10),
      title: "Constancia de inscripción",
      numberLabel,
      filePrefix: "constancia-inscripcion",
    });

  // Cliente y operación
  write("Cliente", margin, 82, { size: 9, color: pdfColors.muted });
  const nameLines = splitText(receipt.name, contentWidth - 60, 11, "bold");
  write(nameLines, margin, 88, { size: 11, style: "bold" });
  write(numberLabel, right, 82, { size: 9, color: pdfColors.muted, align: "right" });
  write(identifier, right, 88, { size: 11, style: "bold", align: "right" });

  // Detalle
  const columns = { plan: margin + 4, method: margin + 110, amount: right - 4 };
  const tableTop = 88 + nameLines.length * 5 + 8;
  doc.setFillColor(pdfColors.brand).rect(margin, tableTop, contentWidth, 10, "F");
  const header = { size: 9, style: "bold", color: pdfColors.white } as const;
  const headerY = tableTop + 6.5;
  write("Plan", columns.plan, headerY, header);
  write("Método de pago", columns.method, headerY, { ...header, align: "right" });
  write("Importe", columns.amount, headerY, { ...header, align: "right" });

  const rowTop = tableTop + 10;
  const rowHeight = 13;
  const rowY = rowTop + 7.5;
  write(receipt.plan, columns.plan, rowY);
  write(receipt.method, columns.method, rowY, { align: "right" });
  write(money(receipt.cents), columns.amount, rowY, { align: "right" });
  doc
    .setDrawColor(pdfColors.line)
    .setLineWidth(0.3)
    .line(margin, rowTop + rowHeight, right, rowTop + rowHeight);

  // Horarios semanales
  const scheduleTop = rowTop + rowHeight + 10;
  write("Tu semana", margin, scheduleTop, { size: 9, color: pdfColors.muted });
  scheduledSessions(receipt.schedule).forEach(({ day, start }, index) => {
    const y = scheduleTop + 6 + index * 6;
    const dayName = day.name.charAt(0).toUpperCase() + day.name.slice(1);
    write(`${dayName}: ${formatSession(start)}`, margin, y);
  });

  writeTotal(rowTop + rowHeight + 8, receipt.cents);
  save();
}
