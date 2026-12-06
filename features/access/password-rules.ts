/** Misma regla que el backend: 8 a 72 caracteres, con al menos una letra y un número. */
export function isValidNewPassword(password: string) {
  return /^(?=.*\p{L})(?=.*\d).{8,72}$/u.test(password);
}
