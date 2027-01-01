const TABLE_CODE = /^[A-Za-z0-9]{1,64}$/;

export function isTableCode(value: string): boolean {
  return TABLE_CODE.test(value);
}
