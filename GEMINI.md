# Shop POS

Inventory, billing and sales for small shops. Course project (community/societal).

## Stack (decided, don't change without asking)
- Backend: ASP.NET Core Web API (C#), EF Core, SQLite. JWT auth with role claims.
- Frontend: one Flutter codebase in /app for Windows kiosk, Linux kiosk, web portal, and Android/iOS.
  Platform-specific behavior is switched at runtime.
- No React, Expo, or Avalonia.

## Design source
Figma file: https://www.figma.com/design/7H2gBSJUgVAFnEADUc1AtU/CommunityProj
- "Design System" page: Material 3 color tokens (Light and Dark), type, buttons, inputs, chips, cards
- "Web Portal", "Kiosk", "Login", "Mobile", "Icons", and the "Flow · ..." pages
- Match colors and spacing to the design system. Use Material 3 widgets only, with outline icons.

## Roles
- Admin: everything.
- Cashier: sell, scan, take payment, view own bills, read-only products.
- Stock keeper: inventory, reorder, categories, stock reports. No prices or users.

## Rules
- Money is stored as integer paise (or decimal), never double.
- Every stock change goes through the API and writes an audit record.
- PINs and passwords are hashed, never stored plain.
- Build one phase at a time. Run tests before moving on.