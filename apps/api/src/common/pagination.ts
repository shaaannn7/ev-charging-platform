export interface PaginationParams {
  page: number;
  limit: number;
  offset: number;
}

export function parsePagination(
  rawPage: unknown,
  rawLimit: unknown,
  defaultLimit = 20,
  maxLimit = 50,
): PaginationParams {
  const pageNum = Number(rawPage ?? 1);
  const limitNum = Number(rawLimit ?? defaultLimit);
  const page = Number.isFinite(pageNum) && pageNum >= 1 ? Math.floor(pageNum) : 1;
  const limit =
    Number.isFinite(limitNum) && limitNum >= 1
      ? Math.min(Math.floor(limitNum), maxLimit)
      : defaultLimit;
  return { page, limit, offset: (page - 1) * limit };
}

export function validateIndiaCoordinates(lat: number, lng: number): { ok: true } | { ok: false; message: string } {
  if (!Number.isFinite(lat) || !Number.isFinite(lng)) {
    return { ok: false, message: 'Latitude and longitude must be finite numbers.' };
  }
  if (lat === 0 && lng === 0) {
    return { ok: false, message: 'Coordinates (0, 0) are invalid.' };
  }
  if (lat < 6.0 || lat > 38.0 || lng < 67.5 || lng > 98.0) {
    return { ok: false, message: 'Coordinates are outside India sanity bounds (lat 6..38, lng 67.5..98).' };
  }
  return { ok: true };
}
