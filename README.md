# AFLAH — Pure, Traceable, Everyday Pantry

The AFLAH online grocery store, built with Flutter Web on Firebase. Customers and business accounts browse the catalog, order, and follow their orders, credit and invoices. The [admin panel](https://github.com/udaytejach/aflah-admin) manages the same Firebase project (`aflahecom`).

**Live:** https://aflah.net (www.aflah.net redirects there)

## Run and deploy

```bash
flutter pub get
flutter run -d chrome --web-port 8080   # development (port 8080 is allowed by the API key)
flutter test                            # end-to-end flows at mobile / tablet / desktop sizes
./deploy_firebase.sh                    # build and publish to Firebase Hosting
```

`deploy_firebase.sh` publishes to the Firebase Hosting site `aflahecom`, which serves https://aflah.net and the test address https://aflahecom.web.app. The DNS for aflah.net is managed at Bluehost; email stays on Bluehost.

The Firestore and Storage security rules live in the admin panel repo and are deployed from there.

## What's inside

| Route | Screen |
|---|---|
| `/` | Home page: promotions slider, rotating product showcase, peace of mind, Start With Three, categories |
| `/shop`, `/shop/:category`, `/shop?q=` | Catalog with category pills, filters (price, stock, dietary) and sorting |
| `/product/:id` | Gallery, variant pills, add to cart / buy now / notify me, accordions, reviews |
| `/checkout` | Qatar address (building, street, zone), delivery, payment (card or cash on delivery, or credit until a chosen date), confirmation |
| `/my-orders` | Orders, discounts, returns, credit balance and invoice PDFs |
| `/track-order?id=` | Order tracker |
| `/account?tab=` | Sign in or register; profile, addresses, orders, wallet (credit), wishlist |
| `/privacy`, `/terms` | Legal pages |

Unknown URLs show a "Page not found" screen.

These work on every page: the rotating announcement bar, the header (mega menu on desktop, drawer on mobile and tablet), the Contact Us dialog, live search and the slide-over cart.

The handover guide for the client, covering the store and the admin panel, is [docs/AFLAH_Handover_Guide.md](docs/AFLAH_Handover_Guide.md).

Contact: Aflah Tech Trading and Contracting and Services · info@aflah.qa · Tel (974) 4447 8864 · Mobile (974) 5586 0572

## Structure

```
lib/
  main.dart            app, providers, go_router
  theme/               colors (maroon), typography, breakpoints, QAR formatting
  models/              product, category, cart item, order
  data/                built-in content (images, contact details), legal text
  services/            Firebase: accounts, catalog, orders, addresses, reviews, promotions, invoices
  providers/           cart (totals, shipping), shop (filters, wishlist, reviews), user (auth, orders)
  widgets/             shell, navbar, cart drawer, product card, footer, dialogs, wallet
  screens/             one file per page
```

Breakpoints: mobile under 600px, tablet 600–1024px, desktop over 1024px.

Notes:
- Fonts are loaded at runtime by `google_fonts`.
- Icons come from `lucide_icons_flutter`. `phosphor_flutter` doesn't compile on Flutter 3.47+ because `IconData` is now final.
- `test/fonts/` holds the real font files so layout tests measure text accurately.
