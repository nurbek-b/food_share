# Firestore schema

Source of truth: the `*Model.fromJson`/`toJson` pairs under
`lib/features/*/data/models/`. This doc is a human-readable index into
those — if they disagree, the code wins.

## `users/{uid}`

| Field | Type | Notes |
|---|---|---|
| `name` | string? | |
| `email` | string? | |
| `phoneNumber` | string? | |
| `photoUrl` | string? | |
| `isSellerMode` | bool | toggled from the Profile tab |
| `buildingId` | string? | optional locality grouping |
| `address` | string? | free-text, shown on public seller profile |
| `latitude`, `longitude` | number? | last known location |
| `bio` | string? | shown on public seller profile |
| `kitchenPhotoUrls` | string[] | Storage URLs, `kitchen_photos/{uid}/...` |
| `geohash` | string? | base32 geohash of last known location |
| `fcmTokens` | string[] | one per signed-in device |
| `createdAt` | timestamp | |

Written by: `AuthRemoteDataSourceImpl` (client, owner-only) and
`MessagingService` (client, owner-only, `fcmTokens` array-union).

## `batches/{batchId}`

| Field | Type | Notes |
|---|---|---|
| `sellerId` | string | immutable after create |
| `sellerName`, `sellerPhotoUrl` | string, string? | denormalized at create time |
| `title`, `description` | string | |
| `imageUrls` | string[] | `batch_images/{sellerId}/...` |
| `videoUrls` | string[] | optional, `batch_videos/{sellerId}/...` |
| `price` | number | per unit |
| `totalQuantity` | int | set once at create |
| `remainingQuantity` | int | **Cloud-Function-only** after create |
| `reservedQuantity` | int | **Cloud-Function-only** |
| `soldQuantity` | int | **Cloud-Function-only** |
| `status` | `planned` \| `cooking` \| `available` \| `soldOut` | client-settable (seller only) |
| `category` | one of `AppConstants.batchCategories` | |
| `cookedAt` | timestamp | stamped when status -> `available` |
| `availabilityTime` | timestamp | seller's planned ready time |
| `pickupStart`, `pickupEnd` | timestamp | pickup window (end defaults to start + 2 h) |
| `deliveryAvailable` | bool | seller offers delivery (default `false` = pickup only) |
| `deliveryRadiusKm` | number? | delivery radius in km (0.1–30); `null` when no delivery |
| `deliveryFee` | int | delivery price in сом (0 = free) |
| `ingredients` | string | composition (3–300 chars) |
| `portionGrams` | int | portion weight, g |
| `caloriesPer100g` | int? | kcal per 100 g |
| `dietaryTags` | string[] | halal, vegetarian, vegan, glutenFree, lactoseFree, sugarFree |
| `allergens` | string[] | gluten, milk, eggs, nuts, peanuts, fish, shellfish, soy, sesame |
| `addons` | {name, price}[] | optional extras (max 5) |
| `latitude`, `longitude`, `geohash` | number, number, string | seller's location at publish time |
| `geoPrefixes` | string[] | geohash prefixes of length 3..6 (`GeohashService.feedPrefixes`); the paged feed queries it with `array-contains-any`. Batches without it do not appear in the feed — run `scripts/backfill_geo_prefixes.js` for old data |
| `buildingId` | string? | |
| `likesCount`, `commentsCount` | int | maintained via client transactions alongside the `likes`/`comments` subcollection writes |
| `createdAt` | timestamp | server-stamped |

Stock fields (`remainingQuantity`/`reservedQuantity`/`soldQuantity`) are
mutated exclusively by `functions/src/index.ts` (`createOrder`,
`respondToOrder`, `cancelOrder`, `processOrderTimers`, ...) inside Firestore
transactions — `firestore.rules` blocks the client from writing them
directly. This is the single most important invariant in the data model:
it's what makes overselling impossible even with many buyers racing for the
last unit.

### `batches/{batchId}/comments/{commentId}`

| Field | Type |
|---|---|
| `authorId`, `authorName` | string |
| `authorPhotoUrl` | string? |
| `text` | string |
| `createdAt` | timestamp |

### `batches/{batchId}/likes/{userId}`

Doc ID is the liking user's uid (existence = liked). Fields: `userId`,
`batchId`, `createdAt`.

### `batches/{batchId}/private/pickup`

`{ place: string }` — exact pickup place. Readable/writable by the seller
only. `respondToOrder`/`markOnTheWay` copy it onto the order after the buyer
presses "Иду"; nobody else can read it before that.

## `orders/{orderId}`

| Field | Type | Notes |
|---|---|---|
| `batchId`, `batchTitle`, `batchImageUrl` | string | |
| `buyerId`, `buyerName`, `sellerId`, `sellerName` | string | |
| `quantity`, `unitPrice`, `totalPrice` | number | prices in сом |
| `status` | `pending` \| `accepted` \| `onTheWay` \| `completed` \| `declined` \| `expired` \| `noShow` \| `cancelled` | see ORDER_LIFECYCLE.md |
| `sellerResponseDeadline` | timestamp | 10 min, one 10 min extension |
| `responseExtended` | bool | |
| `goDeadline` | timestamp? | 15 min after acceptance |
| `pickupStart`, `pickupEnd`, `autoCompleteAt` | timestamp | auto-complete = pickupEnd + 2 h |
| `pickupPlace` | string? | `null` until "Иду" |
| `fulfillment` | `pickup`\|`delivery` | how the buyer receives the order |
| `deliveryAddress`, `deliveryLat`, `deliveryLng`, `deliveryDistanceKm` | string?/number? | buyer address for delivery (checked server-side against the batch radius) |
| `addons` | {name, price, count}[] | selected extras, priced from the batch |
| `addonsTotal` | number | sum of addons; `totalPrice = unitPrice*quantity + addonsTotal` |
| `deliveryFee` | int | delivery price charged (copied from the batch); included in `totalPrice` |
| `paymentMethod` | `cash_on_pickup` | |
| `declineReason`, `endReason` | string? | |
| `createdAt`, `updatedAt`, `completedAt` | timestamp | |

Written exclusively by Cloud Functions. Readable by buyer and seller.

## `users/{uid}/blocks/{blockedId}`

`{ name, createdAt }`. Private to the blocking user. The client hides the
blocked seller's dishes in feed and map; `createOrder` rejects a buyer the
seller has blocked.

## `follows/{followerId}_{sellerId}`

`{ followerId, sellerId, sellerName, createdAt }`. Anyone can follow anyone
except themselves (rules check `sellerId != auth.uid` and the doc id). Followers
are counted with an aggregate query on `sellerId`; "my follows" is a query on
`followerId`. Replaces the old `users/{uid}/favorites` hearts (see
`scripts/migrate_favorites_to_follows.js`).

## `reports/{reportId}`

`{ reporterId, targetType: user|batch, targetId, reason, comment, createdAt }`.
Create-only for clients; read by moderators in the console.

### `orders/{orderId}/messages/{messageId}`

`{ senderId, text (1-500), createdAt }`. Readable/creatable only by the order's
buyer and seller, while the order is pending/accepted/onTheWay/completed.
`onChatMessage` updates `lastMessageText/At` on the order and notifies the
other party (`chat_message` notification + push).

## `reviews/{orderId}`

One review per completed order, written by `submitReview`:
`{ orderId, sellerId, buyerId, buyerName, batchTitle, rating 1-5, comment, createdAt }`.
The function also increments `ratingSum` / `ratingCount` on the seller's user doc.
Index: `sellerId ASC, createdAt DESC`.

## `notifications/{notificationId}`

In-app notifications written by Cloud Functions on every order transition.
Readable by `userId == request.auth.uid`; the client may only flip `read`.

## Indexes

See `firestore.indexes.json`:
- `batches`: `sellerId ASC, createdAt DESC` — powers `GetBatchesBySeller` /
  "My batches" and the public seller profile page.
- `orders`: `buyerId ASC, createdAt DESC` — powers order history.
- `orders`: `sellerId ASC, createdAt DESC` — seller's Sales tab.
- `orders`: `status ASC, sellerResponseDeadline/goDeadline/autoCompleteAt` — `processOrderTimers`.

- `batches`: `geoPrefixes CONTAINS, createdAt DESC` — the endless feed
  (`FeedRemoteDataSourceImpl.fetchNearbyBatchesPage`).
- `batches`: `category ASC, geoPrefixes CONTAINS, createdAt DESC` — the same
  query with a category filter.

**Endless feed.** `GetNearbyBatchesPage` loads 12 dishes per request, newest
first, with a `(createdAt, id)` cursor. The query is
`geoPrefixes array-contains-any [up to 9 cells around the user]` ordered by
`createdAt DESC, __name__ DESC`; the repository then trims the results to the
exact radius. The map still uses the live per-cell `geohash` range queries
(`watchNearbyBatches`), which need no composite index.
