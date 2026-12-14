import { Prisma } from '@prisma/client';
import { prisma } from '../config/prisma';
import { haversineDistanceKm } from '../utils/geo';

export type SearchSortOption = 'price_asc' | 'price_desc' | 'distance_asc';

export interface SearchProductsParams {
  q?: string;
  category?: number;
  lat?: number;
  lng?: number;
  maxDistance?: number;
  sort?: SearchSortOption;
  page: number;
  limit: number;
}

export interface ProductSearchResultItem {
  id: number;
  name: string;
  price: number;
  unit: string;
  expiryDate: string;
  imageUrl: string | null;
  description: string | null;
  createdAt: string;
  category: {
    id: number;
    name: string;
  };
  merchant: {
    id: number;
    shopName: string;
    city: string;
    address: string;
    lat: number;
    lng: number;
  };
  distanceKm: number | null;
}

interface RawSearchRow {
  id: number;
  name: string;
  price: Prisma.Decimal | number | string;
  unit: string;
  expiry_date: Date;
  image_url: string | null;
  description: string | null;
  created_at: Date;
  category_id: number;
  category_name: string;
  merchant_id: number;
  shop_name: string;
  city: string;
  address: string;
  lat: number;
  lng: number;
  distance_km: number | null;
}

export async function searchPublicProducts(
  params: SearchProductsParams
): Promise<{ items: ProductSearchResultItem[]; total: number }> {
  const { q, category, lat, lng, maxDistance, sort = 'price_asc', page, limit } =
    params;

  const hasCoords =
    typeof lat === 'number' &&
    !Number.isNaN(lat) &&
    typeof lng === 'number' &&
    !Number.isNaN(lng);

  const conditions: Prisma.Sql[] = [
    Prisma.sql`m.is_active = true`,
    Prisma.sql`m.subscription_end IS NOT NULL`,
    Prisma.sql`m.subscription_end >= NOW()`,
    Prisma.sql`p.expiry_date >= CURRENT_DATE`,
  ];

  const trimmedQuery = q?.trim();
  if (trimmedQuery) {
    const pattern = `%${trimmedQuery}%`;
    conditions.push(
      Prisma.sql`(p.name ILIKE ${pattern} OR COALESCE(p.description, '') ILIKE ${pattern})`
    );
  }

  if (typeof category === 'number' && category > 0) {
    conditions.push(Prisma.sql`p.category_id = ${category}`);
  }

  const distanceSql = hasCoords
    ? Prisma.sql`ROUND((6371 * acos(LEAST(1.0, GREATEST(-1.0, cos(radians(${lat})) * cos(radians(m.lat)) * cos(radians(m.lng) - radians(${lng})) + sin(radians(${lat})) * sin(radians(m.lat))))))::numeric, 2)::float8`
    : Prisma.sql`NULL::float8`;

  if (hasCoords && typeof maxDistance === 'number' && maxDistance > 0) {
    conditions.push(
      Prisma.sql`(6371 * acos(LEAST(1.0, GREATEST(-1.0, cos(radians(${lat})) * cos(radians(m.lat)) * cos(radians(m.lng) - radians(${lng})) + sin(radians(${lat})) * sin(radians(m.lat)))))) <= ${maxDistance}`
    );
  }

  const whereSql = Prisma.join(conditions, ' AND ');

  let orderBySql: Prisma.Sql;
  if (sort === 'price_desc') {
    orderBySql = hasCoords
      ? Prisma.sql`p.price DESC, distance_km ASC NULLS LAST`
      : Prisma.sql`p.price DESC, p.created_at DESC`;
  } else if (sort === 'distance_asc' && hasCoords) {
    orderBySql = Prisma.sql`distance_km ASC NULLS LAST, p.price ASC`;
  } else {
    orderBySql = hasCoords
      ? Prisma.sql`p.price ASC, distance_km ASC NULLS LAST`
      : Prisma.sql`p.price ASC, p.created_at DESC`;
  }

  const offset = (page - 1) * limit;

  const [countResult, rows] = await Promise.all([
    prisma.$queryRaw<Array<{ total: bigint }>>(Prisma.sql`
      SELECT COUNT(*)::bigint AS total
      FROM products p
      INNER JOIN merchants m ON m.id = p.merchant_id
      INNER JOIN categories c ON c.id = p.category_id
      WHERE ${whereSql}
    `),
    prisma.$queryRaw<RawSearchRow[]>(Prisma.sql`
      SELECT
        p.id,
        p.name,
        p.price,
        p.unit,
        p.expiry_date,
        p.image_url,
        p.description,
        p.created_at,
        c.id AS category_id,
        c.name AS category_name,
        m.id AS merchant_id,
        m.shop_name,
        m.city,
        m.address,
        m.lat,
        m.lng,
        ${distanceSql} AS distance_km
      FROM products p
      INNER JOIN merchants m ON m.id = p.merchant_id
      INNER JOIN categories c ON c.id = p.category_id
      WHERE ${whereSql}
      ORDER BY ${orderBySql}
      LIMIT ${limit} OFFSET ${offset}
    `),
  ]);

  const total = Number(countResult[0]?.total ?? 0);

  const items: ProductSearchResultItem[] = rows.map((row) => ({
    id: row.id,
    name: row.name,
    price: Number(row.price),
    unit: row.unit,
    expiryDate: row.expiry_date.toISOString().split('T')[0],
    imageUrl: row.image_url,
    description: row.description,
    createdAt: row.created_at.toISOString(),
    category: {
      id: row.category_id,
      name: row.category_name,
    },
    merchant: {
      id: row.merchant_id,
      shopName: row.shop_name,
      city: row.city,
      address: row.address,
      lat: row.lat,
      lng: row.lng,
    },
    distanceKm: row.distance_km !== null ? Number(row.distance_km) : null,
  }));

  return { items, total };
}

export async function getPublicProductById(
  productId: number,
  lat?: number,
  lng?: number
): Promise<ProductSearchResultItem | null> {
  const now = new Date();
  const todayStart = new Date(
    Date.UTC(now.getUTCFullYear(), now.getUTCMonth(), now.getUTCDate())
  );

  const product = await prisma.product.findFirst({
    where: {
      id: productId,
      expiryDate: { gte: todayStart },
      merchant: {
        isActive: true,
        subscriptionEnd: { gte: now },
      },
    },
    include: {
      category: true,
      merchant: true,
    },
  });

  if (!product) {
    return null;
  }

  const hasCoords =
    typeof lat === 'number' &&
    !Number.isNaN(lat) &&
    typeof lng === 'number' &&
    !Number.isNaN(lng);

  const distanceKm = hasCoords
    ? haversineDistanceKm(lat, lng, product.merchant.lat, product.merchant.lng)
    : null;

  return {
    id: product.id,
    name: product.name,
    price: Number(product.price),
    unit: product.unit,
    expiryDate: product.expiryDate.toISOString().split('T')[0],
    imageUrl: product.imageUrl,
    description: product.description,
    createdAt: product.createdAt.toISOString(),
    category: {
      id: product.category.id,
      name: product.category.name,
    },
    merchant: {
      id: product.merchant.id,
      shopName: product.merchant.shopName,
      city: product.merchant.city,
      address: product.merchant.address,
      lat: product.merchant.lat,
      lng: product.merchant.lng,
    },
    distanceKm,
  };
}

export interface EvaluableProductRecord {
  id: number;
  name: string;
  price: number;
  categoryId: number;
  expiryDate: Date;
  merchantIsActive: boolean;
  merchantSubscriptionEnd: Date | null;
  merchantLat: number;
  merchantLng: number;
}

/**
 * Pure reference evaluator for search filtering, distance calculation, and sorting.
 * Mirrors the SQL query rules for deterministic unit testing.
 */
export function evaluateSearchRecords(
  records: EvaluableProductRecord[],
  options: {
    q?: string;
    category?: number;
    lat?: number;
    lng?: number;
    maxDistance?: number;
    sort?: SearchSortOption;
    now?: Date;
  }
): Array<EvaluableProductRecord & { distanceKm: number | null }> {
  const now = options.now ?? new Date();
  const todayUtc = new Date(
    Date.UTC(now.getUTCFullYear(), now.getUTCMonth(), now.getUTCDate())
  );
  const hasCoords =
    typeof options.lat === 'number' && typeof options.lng === 'number';
  const queryLower = options.q?.trim().toLowerCase() ?? '';

  const filtered = records
    .filter((r) => {
      if (!r.merchantIsActive) return false;
      if (
        !r.merchantSubscriptionEnd ||
        r.merchantSubscriptionEnd.getTime() < now.getTime()
      ) {
        return false;
      }
      if (r.expiryDate.getTime() < todayUtc.getTime()) return false;
      if (options.category && r.categoryId !== options.category) return false;
      if (queryLower && !r.name.toLowerCase().includes(queryLower)) {
        return false;
      }
      return true;
    })
    .map((r) => {
      const distanceKm = hasCoords
        ? haversineDistanceKm(
            options.lat!,
            options.lng!,
            r.merchantLat,
            r.merchantLng
          )
        : null;
      return { ...r, distanceKm };
    })
    .filter((r) => {
      if (
        hasCoords &&
        typeof options.maxDistance === 'number' &&
        options.maxDistance > 0 &&
        r.distanceKm !== null
      ) {
        return r.distanceKm <= options.maxDistance;
      }
      return true;
    });

  const sort = options.sort ?? 'price_asc';
  filtered.sort((a, b) => {
    if (sort === 'price_desc') {
      if (b.price !== a.price) return b.price - a.price;
      return (a.distanceKm ?? Infinity) - (b.distanceKm ?? Infinity);
    }
    if (sort === 'distance_asc' && hasCoords) {
      const dDiff = (a.distanceKm ?? Infinity) - (b.distanceKm ?? Infinity);
      if (dDiff !== 0) return dDiff;
      return a.price - b.price;
    }
    if (a.price !== b.price) return a.price - b.price;
    return (a.distanceKm ?? Infinity) - (b.distanceKm ?? Infinity);
  });

  return filtered;
}
