# Personal house rules

Edit these examples to suit your work. Name the project when a preference applies only there.

## All projects

- When comparing layouts, use the same content in each version.
- If the project has no capitalization convention, use sentence case for button labels.

## Only in the sample-store repository

- Reuse the catalog's existing price component for the cart and checkout.
- When reviewing checkout, test both a long product name and an empty cart.

## Prototypes for sample-store, including standalone projects

- Check the current app and lockfile before scaffolding. This example uses React 18, matching React DOM and types, and Tailwind 3. Match the target when it changes.
- Use the app's component wrappers, tokens and class helper. Style the app with Tailwind utilities. A self-contained SVG illustration may own its internal styles.
- For an unpublished UI library, prepare a pinned local package in an ignored directory. Keep the actual checkout, commands, imports and distribution limits in your private rules.
- Follow the catalog feature's structure. Keep validation in the domain, requests in the feature hooks and simulated responses in the prototype host.
- Read the store's service guide and follow a real checkout request. Reuse the app's test provider for the payment SDK. Use the shared HTTP default for order requests when supported. Keep test accounts, internal destinations and setup details private.
