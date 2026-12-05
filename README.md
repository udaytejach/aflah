# AFLAH — Pure, Traceable, Everyday Pantry

A clickable Flutter Web prototype of an organic, farm-to-table grocery store. It needs no backend: all data is dummy data and all state lives in memory.

## Run

```bash
flutter pub get
flutter run -d chrome          # development
flutter build web --release    # production build → build/web
flutter test                   # end-to-end flows at mobile / tablet / desktop sizes
```

## What's inside

| Route | Screen |
|---|---|
| `/` | Home page: hero, trust matrix, Start With Three, categories, bestsellers, testimonials |
| `/shop`, `/shop/:category`, `/shop?q=` | Catalog with category pills, filters (price, stock, dietary) and sorting |
| `/product/:id` | Gallery, variant pills, add to cart / buy now / notify me, accordions, reviews |
| `/track-order?id=` | Order tracker (try `AFLAH-84920`, or a newly placed order) |
| `/checkout` | Qatar address (building, street, zone), delivery, payment, confirmation |
| `/account?tab=` | Demo login; profile, addresses, orders, wishlist |

Unknown URLs show a "Page not found" screen.

These work on every page: the rotating announcement bar, the header (mega menu on desktop, drawer on mobile and tablet), the Contact Us dialog, live search, the slide-over cart and the WhatsApp-style support chat.

Contact: Aflah Tech Trading and Contracting and Services · info@aflah.qa · Tel (974) 4447 8864 · Mobile (974) 5586 0572

## Structure

```
lib/
  main.dart            app, providers, go_router
  theme/               colors (maroon), typography, breakpoints, QAR formatting
  models/              product, category, cart item, order
  data/mock_data.dart  11 categories, 31 products, sample orders, contact details
  providers/           cart (totals, shipping), shop (filters, wishlist, reviews), user (auth, orders)
  widgets/             shell, navbar, cart drawer, product card, footer, dialogs, support chat
  screens/             one file per page
```

Breakpoints: mobile under 600px, tablet 600–1024px, desktop over 1024px.

Notes:
- Fonts are loaded at runtime by `google_fonts`.
- Icons come from `lucide_icons_flutter`. `phosphor_flutter` doesn't compile on Flutter 3.47+ because `IconData` is now final.
- `test/fonts/` holds the real font files so layout tests measure text accurately.

## Live preview

https://udaytejach.github.io/aflah/ — hosted on GitHub Pages from the `gh-pages` branch (built files). The `main` branch holds this source code.
Run `./deploy.sh` to rebuild and republish.
