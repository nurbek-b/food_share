'use strict';

// Port of lib/core/services/geohash_service.dart's `encode` — only what the
// seed script needs (writing a plausible `geohash` field onto seeded
// batches/users so the app's nearby-query logic has real data to match
// against). Keep in sync if the Dart encoder ever changes.

const BASE32 = '0123456789bcdefghjkmnpqrstuvwxyz';

function encodeGeohash(lat, lng, precision = 9) {
  let latMin = -90, latMax = 90;
  let lngMin = -180, lngMax = 180;
  let isEven = true;
  let bit = 0;
  let ch = 0;
  let geohash = '';

  while (geohash.length < precision) {
    if (isEven) {
      const mid = (lngMin + lngMax) / 2;
      if (lng >= mid) {
        ch |= (1 << (4 - bit));
        lngMin = mid;
      } else {
        lngMax = mid;
      }
    } else {
      const mid = (latMin + latMax) / 2;
      if (lat >= mid) {
        ch |= (1 << (4 - bit));
        latMin = mid;
      } else {
        latMax = mid;
      }
    }
    isEven = !isEven;
    if (bit < 4) {
      bit++;
    } else {
      geohash += BASE32[ch];
      bit = 0;
      ch = 0;
    }
  }
  return geohash;
}

// Mirror of GeohashService.feedPrefixes: the `geoPrefixes` array the paged
// feed queries with array-contains-any. Keep the lengths in sync with
// GeohashService.feedPrefixLengths.
const FEED_PREFIX_LENGTHS = [3, 4, 5, 6];

function feedPrefixes(geohash) {
  return FEED_PREFIX_LENGTHS.filter((n) => geohash.length >= n).map((n) => geohash.slice(0, n));
}

module.exports = { encodeGeohash, feedPrefixes };
