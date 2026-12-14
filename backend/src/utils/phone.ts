/**
 * Normalizes Libyan phone numbers into the local 09XXXXXXXX format.
 * Accepts: 0912345678, 912345678, +218912345678, 00218912345678
 */
export function normalizeLibyanPhone(raw: string): string {
  const digits = raw.replace(/[\s\-()]/g, '');
  if (digits.startsWith('+218')) {
    const rest = digits.slice(4);
    return rest.startsWith('0') ? rest : `0${rest}`;
  }
  if (digits.startsWith('00218')) {
    const rest = digits.slice(5);
    return rest.startsWith('0') ? rest : `0${rest}`;
  }
  if (digits.startsWith('218') && digits.length >= 12) {
    const rest = digits.slice(3);
    return rest.startsWith('0') ? rest : `0${rest}`;
  }
  if (digits.length === 9 && digits.startsWith('9')) {
    return `0${digits}`;
  }
  return digits;
}

export function isValidLibyanPhone(raw: string): boolean {
  const normalized = normalizeLibyanPhone(raw);
  return /^09[1-6]\d{7}$/.test(normalized);
}
