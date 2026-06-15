# Food Mart Issue Breakdown

This document organizes the take-home requirements into small vertical slices. Each slice leaves the
app runnable and adds a complete piece of user-visible behaviour across data, state, UI, and focused
tests.

## Delivery Approach

- Implement issues in the order listed below.
- Use a simple SwiftUI app structure with an observable app model, a small API client boundary, and
  injected dependencies where they make behaviour practical to test.
- For each issue, first add the listed behavioural tests and pause to verify that they fail for the
  expected reason. Then implement the smallest complete slice that makes them pass.
- Prefer tests of user-facing state and decisions, such as sorting, filtering, cart quantities, and
  purchase outcomes. Do not add tests that only prove `Codable`, SwiftUI, or other SDK behaviour.
- Keep scope appropriate for the approximately two-hour exercise. Future refinements are captured
  separately instead of being partially implemented.

## Issue Index

| Order | Issue | Vertical Slice | Status |
|---|---|---|---|
| 1 | [Browse the food catalog](#1-browse-the-food-catalog) | API to catalog UI | Done |
| 2 | [Sort and filter the catalog](#2-sort-and-filter-the-catalog) | User controls to visible results | Done |
| 3 | [Add items and view the cart](#3-add-items-and-view-the-cart) | Catalog action to cart UI | Done |
| 4 | [Remove and purchase cart items](#4-remove-and-purchase-cart-items) | Cart action to completed purchase | Done |
| 5 | [Harden and document the first release](#5-harden-and-document-the-first-release) | Critical-flow verification and handoff | Deferred |

## Shared Assumptions

- The app targets phone-sized iOS simulators and uses Swift and SwiftUI.
- All UI copy is English and all prices are displayed in dollars, as permitted by the exercise.
- Food items and categories are read from the two supplied GET endpoints. They are not edited or
  persisted by the app.
- The app attempts to load current catalog data each time it launches. Offline caching and
  persistence across launches are outside this iteration.
- The supplied local JSON files are reference copies of the API responses. They contain 30 items
  across 6 categories, and every item's `category_uuid` resolves to a supplied category.
- Tests use small deterministic fixtures modeled on the supplied JSON rather than depend on the live
  service.
- The unimplemented purchase endpoint is represented by an injected purchase service. The take-home
  app uses a deterministic successful implementation so the complete purchase flow can be
  demonstrated, while the proposed production contract is documented in
  `purchase_api_contract.md`.
- Accessibility labels, Dynamic Type-friendly layouts, loading feedback, empty states, and useful
  error messages are part of a functional implementation. Full localization, tablet-specific
  layouts, authentication, analytics, and production design-system styling are outside scope.

## 1. Browse the Food Catalog

**Status:** Done

**Vertical slice:** API to catalog UI

### Summary

Replace the starter screen with a runnable catalog experience. Load food items and categories,
resolve each item's category, and show the required item details in a practical phone-sized list.
This slice establishes only the minimum reusable data boundary and observable state needed by the
subsequent slices.

### Acceptance Criteria

- [x] Launching the app shows a loading state while food items and categories are requested.
- [x] A successful response shows every food item in a scrollable list.
- [x] Each item row shows the item's name, dollar price, category name, and remotely loaded image.
- [x] Missing or failed images have a non-disruptive placeholder.
- [x] An empty catalog shows a clear empty state.
- [x] A failed catalog request shows a useful error state with a retry action.
- [x] The app runs on an iPhone simulator after the slice is complete.
- [x] Focused tests verify that successful, empty, and failed loads produce the expected catalog
      presentation states.

### Assumptions

- Each food item has a stable `uuid`, `name`, numeric `price`, `category_uuid`, and `image_url`.
- Each category has a stable `uuid` and `name`; items are joined to categories by UUID.
- Both catalog requests are required before category names can be displayed.
- Category resolution failures display a safe fallback category name rather than dropping an item.
- Exact visual styling is intentionally lightweight because no design specification was supplied.

### Verification Checkpoint

Run the focused tests, launch the app, confirm remote images and all required item details appear,
then simulate or inject empty and failed responses to verify the non-success states.

Verified on an iPhone 17 Pro simulator. All 9 focused slice-one tests pass.

## 2. Sort and Filter the Catalog

**Status:** Done

**Vertical slice:** User controls to visible results

### Summary

Add catalog controls that let a user sort by price and select any combination of categories. Apply
both choices together to the already loaded catalog without another network request.

### Acceptance Criteria

- [x] The user can sort visible food items by ascending price.
- [x] The user can sort visible food items by descending price.
- [x] The user can select one or more categories.
- [x] Selecting categories shows items belonging to any selected category.
- [x] Clearing all category selections shows all food items.
- [x] Sorting remains applied when category selections change, and filtering remains applied when
      sort order changes.
- [x] When filters produce no matches, the UI explains that no items match and offers a clear path
      back to all items.
- [x] Focused tests verify ascending order, descending order, multiple-category filtering, clearing
      filters, and combined sorting and filtering.

### Assumptions

- Price is the only supported sort field.
- The initial sort order is ascending price so the initial result is deterministic.
- Category matching uses stable category identifiers rather than display names.
- With multiple categories selected, an item matching any selected category is included.

### Verification Checkpoint

Review the failing sorting and filtering tests before implementation. Once green, exercise each
control in the simulator and confirm the displayed results always match the active controls.

All focused Slice 2 tests pass.

## 3. Add Items and View the Cart

**Status:** Done

**Vertical slice:** Catalog action to cart UI

### Summary

Let a user add any catalog item to shared cart state and inspect the cart on a dedicated page. Make
repeat additions and the total cart item count immediately visible.

### Acceptance Criteria

- [x] Every catalog item has an action that adds one unit to the cart.
- [x] The same catalog item can be added more than once.
- [x] The catalog page shows the total number of units in the cart.
- [x] The user can navigate between the catalog and cart pages without losing cart contents.
- [x] The cart page lists every distinct selected item with its name, unit price, image, and
      quantity.
- [x] The cart page shows an empty state before any items are added.
- [x] Focused tests verify adding one item, adding the same item repeatedly, adding different items,
      and calculating the total unit count.

### Assumptions

- Repeated items are grouped into one cart row with a quantity because this communicates duplicates
  more clearly than repeated identical rows.
- Cart contents live in memory for this iteration and reset when the app process restarts.
- Cart state is shared at the app level so navigation does not create competing sources of truth.

### Verification Checkpoint

Review the failing cart-state tests before implementation. Once green, add repeated and distinct
items in the simulator, verify the count, and navigate back and forth between both pages.

All focused Slice 3 tests pass. Cart behavior and navigation were verified in the simulator.

## 4. Remove and Purchase Cart Items

**Status:** Done

**Vertical slice:** Cart action to completed purchase

### Summary

Complete the core shopping journey. Users can correct cart quantities, purchase all selected items,
and see clear purchase progress and results. Define the missing backend contract alongside the
client-facing behaviour.

### Acceptance Criteria

- [x] The user can remove one unit of an item from the cart.
- [x] Removing the last unit removes that item's row.
- [x] The cart's total item count updates after every removal.
- [x] A purchase action is available when the cart contains items and unavailable when it is empty.
- [x] Starting a purchase shows progress and prevents duplicate purchase submissions.
- [x] A successful purchase empties the cart and gives the user clear confirmation.
- [x] A failed purchase preserves the cart and gives the user a retry path.
- [x] `purchase_api_contract.md` recommends request and response formats that support quantities,
      idempotency, success, and actionable failure responses.
- [x] Focused tests verify decrementing quantities, removing the final unit, successful purchase
      clearing the cart, and failed purchase preserving the cart.

### Assumptions

- "Remove" means decrementing one unit at a time; removing the final unit removes the grouped row.
- The take-home purchase service succeeds locally because the backend endpoint does not yet exist.
- The proposed production purchase request sends item identifiers and quantities, not duplicated
  item records.
- Cart contents are cleared only after confirmed purchase success.

### Verification Checkpoint

Review the failing removal and purchase tests before implementation. Once green, complete the full
catalog-to-purchase flow in the simulator and separately verify the injected failure behaviour.

Implementation is complete. Run the focused cart tests and verify the debug purchase flow in the
simulator. Non-debug builds intentionally return an unavailable purchase failure until the
production endpoint exists.

All focused Slice 4 tests pass.

## 5. Harden and Document the First Release

**Status:** Deferred

**Vertical slice:** Critical-flow verification and handoff

### Summary

Verify the completed user journey, resolve high-impact usability or accessibility issues, and finish
the written feedback required for handoff. This issue intentionally avoids adding new product scope.

### Acceptance Criteria

- [ ] One lightweight UI test covers the critical happy path: browse, add repeated items, view the
      cart, remove an item, and purchase.
- [ ] All focused behavioural tests and the critical UI test pass on an iPhone simulator.
- [ ] The app remains usable with large Dynamic Type and includes meaningful accessibility labels
      for icon-only or ambiguous controls.
- [ ] Loading, empty, error, and purchase-progress states cannot trigger duplicate or invalid
      actions.
- [ ] `platform_feedback.md` identifies concrete components or practices worth standardizing after
      this first iteration and explains their expected delivery benefit.
- [ ] The repository contains no placeholder tests or unused starter UI.

### Assumptions

- One critical-path UI test gives sufficient integration confidence within the exercise timebox;
  detailed behaviour stays covered by faster model tests.
- Platform feedback should be grounded in implementation experience, so it is completed last.
- Polish is limited to issues that affect clarity, accessibility, or completion of required flows.

### Verification Checkpoint

Run the complete test suite on an iPhone simulator, manually walk the critical path once, inspect the
three required Markdown deliverables, and confirm every product requirement maps to a completed
acceptance criterion.

## Deferred Beyond This Iteration

- Persistent or server-backed carts
- Offline catalog caching
- Search, item detail pages, favorites, and additional sort options
- Editing quantities by direct numeric entry
- Taxes, discounts, totals, payment collection, and order history
- Advanced image caching and prefetching
- Full design-system extraction and localization
- Tablet-specific layouts
