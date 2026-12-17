# Spent-
Minimalist iOS app to quickly log and track personal expenses, built with SwiftUI and SwiftData.
# Spent 

A minimalist iOS app for quickly logging and tracking personal expenses. Built with SwiftUI and SwiftData, it stores everything locally on the device, with no servers or accounts.

## Features

- **Quick entry:** floating "+" button, decimal keypad focused automatically, short description, category chips and a compact date picker.
- **Expense list:** switch between a chronological view and a view grouped by category, with collapsible sections and a subtotal per category.
- **Swipe actions:** edit or delete any expense with a swipe.
- **Summary tab:** total spent for the current month or all time, a donut chart (Swift Charts) and a breakdown by category with percentages and progress bars.
- **Native design:** follows Apple's Human Interface Guidelines, supports light and dark mode, uses monospaced digits for aligned amounts and gives haptic feedback when saving or deleting.

## Categories

Food, Transport, Housing/Utilities, Leisure, Health, Education and Other.

## Tech stack

- Swift 5+
- SwiftUI
- SwiftData (local persistence)
- Swift Charts
- Requires iOS 17.0 or later

## Project structure

```
Gastos/
├── GastosApp.swift          # App entry point and SwiftData container
├── Models/
│   ├── Gasto.swift          # Expense model
│   └── Categoria.swift      # Categories with icons and colors
├── Views/
│   ├── ContentView.swift    # Tab bar (Expenses / Summary)
│   ├── ListaGastosView.swift
│   ├── GastoFormView.swift
│   └── ResumenView.swift
└── Utilities/
    └── Tema.swift           # Accent color, currency formatting, card style
```

## Getting started

1. Clone the repository.
2. Open `Gastos.xcodeproj` in Xcode.
3. Select an iPhone simulator or your own device.
4. Press **⌘R** to build and run.

To run on a real iPhone, choose your Apple ID under **Signing & Capabilities → Team**.

## Ideas for the future

- Monthly budgets per category
- CSV export
- Search and date-range filters
- Home screen widget
