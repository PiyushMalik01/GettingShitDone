# UI Action Plan: Industrial Operations App

This document outlines the UI structure, navigation, and component design for the Android-first business operations app, based on the provided project brief.

## 1. Core Principles & Philosophy

- **Purpose:** A business control panel, not a consumer app.
- **Priority:** Clarity, speed, and reusability are paramount.
- **Style:** Modern, minimalist, clean, and flat design. Avoid all visual noise, animations, and decorative UI.
- **Focus:** The UI must enable users to get situational awareness and perform tasks quickly and efficiently.

## 2. Theme & Styling Guidance

The app will support both a Light and Dark theme.

### Colors

- **Primary:** A neutral blue for interactive elements.
  - Light Theme: `#0066CC`
  - Dark Theme: `#3399FF`
- **Background:**
  - Light Theme: `#F5F5F7` (Slightly off-white)
  - Dark Theme: `#121212` (True black)
- **Surface:** For cards and containers.
  - Light Theme: `#FFFFFF`
  - Dark Theme: `#1E1E1E`
- **Text:**
  - Light Theme: `#1C1C1E` (Primary), `#6E6E73` (Secondary)
  - Dark Theme: `#E5E5E7` (Primary), `#9E9EA3` (Secondary)
- **Status Colors:**
  - **OK/Success:** `#34C759`
  - **Pending/Warning:** `#FF9500`
  - **Delayed/Error:** `#FF3B30`

### Typography

- **Font:** Use a clean, sans-serif font like `Roboto` or `Inter`.
- **Hierarchy:**
  - **Screen Titles:** 24sp, Bold
  - **Card/Section Titles:** 18sp, Medium
  - **Body Text:** 16sp, Regular
  - **Subtitles/Labels:** 14sp, Regular

### Spacing

- Use a consistent spacing unit (e.g., 8dp).
- **Padding:** 16dp for screen padding, 12dp for card padding.
- **Gaps:** 16dp between major elements, 8dp between minor elements.

## 3. Navigation Flow

- **Primary Navigation:** A bottom navigation bar with exactly 4 tabs:
  1.  **Dashboard**
  2.  **Orders**
  3.  **Stock**
  4.  **Reports**
- **Secondary Navigation:** From a list screen (e.g., Orders list), tapping on an item will navigate to a detail screen. The navigation depth should not exceed 2 levels.

## 4. Reusable Component Library

This is a mandatory set of reusable widgets to ensure consistency and development speed.

- **`SummaryCard`**
  - **Purpose:** Display a single, important metric.
  - **Structure:** A card containing a title (e.g., "Orders Pending") and a large, prominent value (e.g., "12").
  - **Usage:** Dashboard screen (top section).

- **`ListRow`**
  - **Purpose:** A versatile row for lists.
  - **Structure:** `[Icon (optional)]`, `[Title]`, `[Subtitle (optional)]`, `[Value/Badge (right-aligned)]`.
  - **Usage:** Orders list, Stock list, Report lists.

- **`StatusBadge`**
  - **Purpose:** Display a status with a specific color.
  - **Structure:** A rounded container with text. The color should map to the status (e.g., "Pending" -> Orange).
  - **Usage:** Orders list, Stock list.

- **`KeyValueRow`**
  - **Purpose:** Display a key-value pair.
  - **Structure:** A row with a label on the left and a value on the right. Must support arbitrary fields.
  - **Usage:** Order Detail screen.

- **`FilterChip`**
  - **Purpose:** A tappable chip for filtering lists.
  - **Structure:** A small, rounded chip with a label. Can be selected or unselected.
  - **Usage:** Orders screen filter bar, Reports screen filters.

- **`PrimaryActionButton`**
  - **Purpose:** A prominent button for primary actions.
  - **Structure:** A floating action button or a full-width button.
  - **Usage:** Dashboard screen quick actions (e.g., "Add Order").

## 5. Screen-by-Screen UI Layout

### Screen 1: Dashboard

- **Purpose:** Quick situational awareness in under 10 seconds.
- **Layout:**
  - `AppBar`: Title "Dashboard".
  - `Column` with 3 sections:
    1.  **Summary:** A `Row` or `GridView` of 4 `SummaryCard` components:
        - Orders Pending
        - Orders Dispatched (Today / Week)
        - Current Stock (units or value)
        - Total Payables (INR)
    2.  **Alerts / Attention:** A `ListView` of `ListRow` components.
        - Examples: "3 orders delayed", "Low stock: Item X".
    3.  **Quick Actions:** A `Row` of `PrimaryActionButton` components at the bottom.
        - Add Order
        - Add Expense
        - Update Stock

### Screen 2: Orders

- **Purpose:** Track order lifecycle.
- **Layout (Main Screen):**
  - `AppBar`: Title "Orders".
  - `Filter Bar` (collapsible): A `Row` of `FilterChip` components for status, party, and date range.
  - `Order List`: A `ListView` of `ListRow` components. Each row shows:
    - Order ID / label
    - Party name
    - `StatusBadge`
    - Key field (quantity / item)
    - Dispatch indicator
- **Layout (Order Detail Screen):**
  - `AppBar`: Title "Order Details".
  - A `ListView` of `KeyValueRow` components to display arbitrary order fields.
  - Sections for Status Timeline, Linked Stock Usage, and Linked Transport Cost.

### Screen 3: Stock

- **Purpose:** Single source of truth for inventory.
- **Layout (Main Screen):**
  - `AppBar`: Title "Stock".
  - `Summary Row`: A `Row` with `SummaryCard`s for "Total Items" and "Low Stock Count".
  - `Stock List`: A `ListView` of `ListRow` components. Each row shows:
    - Item name
    - Quantity & Unit
    - `StatusBadge` (OK / Low)
- **Layout (Stock Detail Screen):**
  - `AppBar`: Title "Stock Details".
  - A `ListView` with sections for Opening Balance, Stock In, Stock Out, Linked Orders, and a prominent Current Balance.

### Screen 4: Reports

- **Purpose:** Answer financial and operational questions.
- **Layout:**
  - `AppBar`: Title "Reports".
  - `Quick Report Buttons`: A `Row` or `Column` of buttons for:
    - Payables by Party
    - Freight / Transportation Report
    - Expenses by Category
    - Orders vs Dispatch
  - `Filters`: `FilterChip`s for Party, Date Range, and Type.
  - `Report Output`: A `ListView` or simple data table of `ListRow` components, with totals at the top.

## 6. Flutter-Friendly Widget Structure

To ensure a clean and scalable codebase, organize the `lib` folder as follows:

```
lib/
├── src/
│   ├── app/                # Main app widget, themes, and root config
│   ├── common/             # Shared widgets and utilities
│   │   ├── components/     # Reusable components (e.g., SummaryCard)
│   │   └── widgets/        # Other shared widgets
│   ├── features/           # Feature-based modules
│   │   ├── dashboard/
│   │   ├── orders/
│   │   ├── stock/
│   │   └── reports/
│   ├── navigation/         # Routing and navigation logic (using go_router)
└── main.dart             # App entry point
```

This structure separates concerns, promotes reusability, and aligns with the feature-based navigation of the app.
