import { describe, expect, it } from "vitest";
import {
  centsFrom,
  datePart,
  membershipBadge,
  paymentMethodFromSql,
  sessionRange,
  weekdayName,
} from "./member-portal-model";

describe("member portal model", () => {
  it("maps SQL membership states to dashboard badges", () => {
    expect(membershipBadge("Activa")).toEqual({ status: "active", label: "Activa" });
    expect(membershipBadge("Vencida").status).toBe("expired");
    expect(membershipBadge("Programada").status).toBe("pending");
    expect(membershipBadge(undefined).label).toBe("Sin membresía");
  });

  it("converts payment methods, dates and amounts from the API", () => {
    expect(paymentMethodFromSql("Yape")).toBe("yape");
    expect(paymentMethodFromSql("Tarjeta")).toBe("card");
    expect(datePart("2026-09-27T10:30:00")).toBe("2026-09-27");
    expect(datePart(null)).toBe("—");
    expect(centsFrom(39.99)).toBe(3999);
  });

  it("formats reserved schedules from the API", () => {
    expect(weekdayName(1)).toBe("Lunes");
    expect(weekdayName(6)).toBe("Sábado");
    expect(sessionRange("19:00:00")).toBe("19:00 – 20:00");
    expect(sessionRange("07:00")).toBe("07:00 – 08:00");
  });
});
