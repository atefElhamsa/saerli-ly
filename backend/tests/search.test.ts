import { describe, expect, it } from 'vitest';
import {
  EvaluableProductRecord,
  evaluateSearchRecords,
} from '../src/services/search.service';
import { haversineDistanceKm } from '../src/utils/geo';

describe('Geo Haversine & Product Search / Sort / Distance Logic', () => {
  const now = new Date('2026-06-01T12:00:00Z');
  const futureDate = new Date('2026-12-01T00:00:00Z');
  const pastDate = new Date('2026-05-01T00:00:00Z');

  // Tripoli center reference coordinates
  const userLat = 32.8872;
  const userLng = 13.1913;

  const sampleProducts: EvaluableProductRecord[] = [
    {
      id: 1,
      name: 'زيت ذرة عافية',
      price: 12.5,
      categoryId: 2,
      expiryDate: futureDate,
      merchantIsActive: true,
      merchantSubscriptionEnd: futureDate,
      merchantLat: 32.8872, // 0 km
      merchantLng: 13.1913,
    },
    {
      id: 2,
      name: 'زيت ذرة عافية',
      price: 11.5, // Cheaper, ~4 km away
      categoryId: 2,
      expiryDate: futureDate,
      merchantIsActive: true,
      merchantSubscriptionEnd: futureDate,
      merchantLat: 32.8752,
      merchantLng: 13.1492,
    },
    {
      id: 3,
      name: 'زيت ذرة عافية',
      price: 9.0, // Cheapest, but in Benghazi (~670 km away)
      categoryId: 2,
      expiryDate: futureDate,
      merchantIsActive: true,
      merchantSubscriptionEnd: futureDate,
      merchantLat: 32.0948,
      merchantLng: 20.0872,
    },
    {
      id: 4,
      name: 'زيت ذرة عافية',
      price: 8.0, // Inactive merchant - must be excluded
      categoryId: 2,
      expiryDate: futureDate,
      merchantIsActive: false,
      merchantSubscriptionEnd: futureDate,
      merchantLat: 32.8872,
      merchantLng: 13.1913,
    },
    {
      id: 5,
      name: 'زيت ذرة عافية',
      price: 7.5, // Expired subscription - must be excluded
      categoryId: 2,
      expiryDate: futureDate,
      merchantIsActive: true,
      merchantSubscriptionEnd: pastDate,
      merchantLat: 32.8872,
      merchantLng: 13.1913,
    },
    {
      id: 6,
      name: 'زيت ذرة عافية',
      price: 6.5, // Expired product - must be excluded
      categoryId: 2,
      expiryDate: pastDate,
      merchantIsActive: true,
      merchantSubscriptionEnd: futureDate,
      merchantLat: 32.8872,
      merchantLng: 13.1913,
    },
    {
      id: 7,
      name: 'أرز بسمتي',
      price: 8.5,
      categoryId: 1,
      expiryDate: futureDate,
      merchantIsActive: true,
      merchantSubscriptionEnd: futureDate,
      merchantLat: 32.8872,
      merchantLng: 13.1913,
    },
  ];

  it('computes accurate Haversine distance in km', () => {
    expect(haversineDistanceKm(userLat, userLng, userLat, userLng)).toBe(0);
    const tripoliToBenghazi = haversineDistanceKm(32.8872, 13.1913, 32.0948, 20.0872);
    expect(tripoliToBenghazi).toBeGreaterThan(640);
    expect(tripoliToBenghazi).toBeLessThan(670);
  });

  it('excludes inactive merchants, expired subscriptions, and expired products', () => {
    const results = evaluateSearchRecords(sampleProducts, {
      q: 'زيت',
      now,
    });
    expect(results.map((r) => r.id)).toEqual([3, 2, 1]);
  });

  it('sorts by lowest price first by default (price_asc)', () => {
    const results = evaluateSearchRecords(sampleProducts, {
      q: 'زيت',
      lat: userLat,
      lng: userLng,
      sort: 'price_asc',
      now,
    });
    expect(results.map((r) => r.price)).toEqual([9.0, 11.5, 12.5]);
  });

  it('filters by maxDistance when coordinates are provided', () => {
    const results = evaluateSearchRecords(sampleProducts, {
      q: 'زيت',
      lat: userLat,
      lng: userLng,
      maxDistance: 10,
      now,
    });
    expect(results.map((r) => r.id)).toEqual([2, 1]);
    expect(results.every((r) => (r.distanceKm ?? 0) <= 10)).toBe(true);
  });

  it('filters by category and supports distance_asc sort', () => {
    const results = evaluateSearchRecords(sampleProducts, {
      category: 2,
      lat: userLat,
      lng: userLng,
      sort: 'distance_asc',
      now,
    });
    expect(results.map((r) => r.id)).toEqual([1, 2, 3]);
    expect(results[0].distanceKm).toBe(0);
  });

  it('works without coordinates (distanceKm is null)', () => {
    const results = evaluateSearchRecords(sampleProducts, {
      q: 'أرز',
      now,
    });
    expect(results).toHaveLength(1);
    expect(results[0].id).toBe(7);
    expect(results[0].distanceKm).toBeNull();
  });
});
