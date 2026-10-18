# Order lifecycle

Payment is always cash on pickup. All transitions run in Cloud Functions
(`functions/src/index.ts`); the client only calls them.

```
pending ──accept──▶ accepted ──"Иду"──▶ onTheWay ──"Я получил"──▶ completed
   │                   │                    │  └─ 2 h after pickup window ─▶ completed
   │                   │                    └─ seller: no-show ─▶ noShow
   ├─ decline ─▶ declined            buyer cancel (any active) ─▶ cancelled
   └─ 10(+10) min silence ─▶ expired   15 min without "Иду" ─▶ expired
```

| Callable | Who | Effect |
|---|---|---|
| `createOrder` | buyer | holds stock (`remaining → reserved`), status `pending`, 10 min to answer |
| `extendOrderResponse` | seller | one +10 min extension |
| `respondToOrder` | seller | accept (15 min for "Иду") or decline (reason optional); decline returns stock |
| `markOnTheWay` | buyer | reveals `pickupPlace` on the order |
| `confirmReceived` | buyer | `completed`, `reserved → sold` |
| `cancelOrder` | buyer | returns stock; after cooking the UI shows only a warning |
| `reportNoShow` | seller | `noShow`, returns stock |
| `processOrderTimers` | scheduler, every minute | expiries and auto-completion |

Rules: exact place hidden until "Иду"; no pickup code; no price/portion limits.

## Testing
`node scripts/clear_data.js [--real --auth]` wipes data, `node scripts/seed_data.js [--real]` loads
Bishkek sample sellers, buyers and dishes (phones `+99670000000x`; add them as test numbers in
Firebase Auth with code `123456`).
