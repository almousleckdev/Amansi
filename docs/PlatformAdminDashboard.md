# Amansi Platform Admin Dashboard

## 1. Purpose

The Amansi Platform Admin Dashboard is the internal enterprise control center for the entire Amansi marketplace.

Amansi consists of:

* Platform Admin
* Vendor/Restaurant Panel
* Customer Mobile App
* Driver Mobile App

The Platform Admin is responsible for **platform-wide administration, governance, security, monitoring, configuration, operations, finance, taxonomy, and support**.

This is NOT a restaurant/vendor dashboard.

The dashboard must be designed as a long-term enterprise system capable of supporting:

* Multiple countries
* Multiple cities
* Large numbers of vendors
* Large numbers of customers
* Large numbers of drivers
* High order volume
* High concurrent traffic
* Large datasets
* Multiple administrators
* Strict security requirements
* Future Amansi products and services

The architecture must prioritize maintainability, security, scalability, observability, and clear domain boundaries.

---

# 2. Technology Stack

Use:

* Next.js
* TypeScript
* React
* Tailwind CSS
* shadcn/ui
* Radix UI
* Lucide React
* TanStack Query
* TanStack Table
* React Hook Form
* Zod
* Recharts
* Sonner
* date-fns

Use the project's existing versions and configuration where already established.

Do NOT introduce another UI framework such as:

* Material UI
* Ant Design
* Chakra UI
* Bootstrap

The dashboard must have **one coherent design system**.

---

# 3. Frontend Architecture

Use a scalable feature-oriented architecture.

Example:

```text
web/admin/
├── app/
│   ├── (auth)/
│   └── (dashboard)/
│
├── components/
│   ├── ui/
│   ├── layout/
│   ├── navigation/
│   ├── tables/
│   ├── forms/
│   ├── feedback/
│   └── charts/
│
├── features/
│   ├── dashboard/
│   ├── vendors/
│   ├── customers/
│   ├── drivers/
│   ├── orders/
│   ├── delivery/
│   ├── payments/
│   ├── categories/
│   ├── promotions/
│   ├── reviews/
│   ├── notifications/
│   ├── support/
│   ├── analytics/
│   ├── administration/
│   └── settings/
│
├── lib/
│   ├── api/
│   ├── auth/
│   ├── permissions/
│   ├── query/
│   ├── validation/
│   └── utils/
│
├── hooks/
├── types/
└── config/
```

Do not create one giant `components` folder containing the entire application.

Features should own their:

* API/query definitions
* Types
* Validation
* Table configuration
* Forms
* UI components
* Loading states
* Permission requirements

Shared components belong in shared locations only when they are genuinely reusable.

---

# 4. Design System

The dashboard must look like an enterprise operations platform.

Design principles:

* Clean
* Dense but readable
* Professional
* Consistent
* Accessible
* Responsive
* Fast
* Information-oriented
* Minimal unnecessary decoration

Avoid:

* Excessive gradients
* Huge cards
* Oversized buttons
* Excessive rounded containers
* Random colors
* Random shadows
* Decorative UI without purpose
* Excessive animations

Use consistent:

* Typography
* Spacing
* Border radius
* Elevation
* Colors
* Form controls
* Tables
* Status badges
* Dialogs
* Empty states
* Error states
* Loading states

The dashboard should feel like a serious enterprise operations product.

---

# 5. Application Layout

Desktop is the primary environment.

Structure:

```text
┌──────────────────────────────────────────────────────────────┐
│ Header                                                       │
├───────────────┬──────────────────────────────────────────────┤
│               │                                              │
│ Sidebar       │ Main Content                                 │
│               │                                              │
│ Navigation    │ Page                                         │
│               │                                              │
│               │                                              │
└───────────────┴──────────────────────────────────────────────┘
```

The layout must support:

* Collapsible sidebar
* Persistent navigation state
* Responsive behavior
* Keyboard navigation
* Breadcrumbs
* Page titles
* Page actions
* Global search
* Notifications
* Admin profile
* Theme support if already required by the project

---

# 6. Sidebar

The sidebar represents the platform's operational domains.

```text
Dashboard

Marketplace
  Vendors
  Customers
  Drivers
  Orders

Operations
  Live Deliveries
  Delivery Tasks
  Service Areas

Finance
  Transactions
  Commissions
  Refunds
  Payouts

Catalog
  Categories
  Cuisine Types
  Dietary Tags

Growth
  Promotions
  Campaigns

Moderation
  Reviews
  Reports

Communication
  Notifications
  Support
  Chat

Analytics
  Overview
  Sales
  Orders
  Customers
  Vendors
  Drivers
  Deliveries

Administration
  Admin Users
  Roles & Permissions
  Audit Logs

Settings
  Platform
  Localization
  Payment Configuration
  Notification Configuration
```

The exact menu can evolve according to backend bounded contexts.

Do not expose navigation items for which the authenticated administrator has no permission.

---

# 7. Header

The global header should contain:

### Left

* Sidebar toggle
* Breadcrumbs
* Current page context

### Center / available space

* Global search

Search must eventually support platform-wide resources such as:

* Vendors
* Customers
* Drivers
* Orders
* Transactions
* Admin users

### Right

* Notifications
* Real-time operational alerts
* Help/support
* Admin profile
* Logout

The header must never display sensitive information unnecessarily.

---

# 8. Dashboard Home

The main dashboard is a platform-wide operational overview.

Display:

### KPI cards

* Total Orders
* GMV
* Platform Revenue
* Active Vendors
* Active Drivers
* Registered Customers
* Active Deliveries
* Pending Approvals

### Analytics

* Orders over time
* Revenue over time
* Delivery performance
* Vendor activity
* Customer growth
* Driver activity

### Operational widgets

* Active deliveries
* Pending vendor approvals
* Pending driver verification
* Failed deliveries
* Failed payments
* Recent administrative events

The dashboard must use real backend data.

Never use:

* Random numbers
* Hardcoded statistics
* Fake charts
* Static mock data in production components

---

# 9. Vendors

Platform Admin can oversee vendors but does NOT duplicate Vendor Management business logic.

Features:

* Vendor list
* Search
* Filters
* Status
* Verification state
* Locations
* Performance
* Approval workflow
* Suspension
* Vendor details

Vendor-specific business logic remains inside Vendor Management.

The frontend must consume the appropriate Vendor Management APIs/contracts.

---

# 10. Customers

Features:

* Customer list
* Search
* Filtering
* Account status
* Registration information
* Order history
* Account activity
* Addresses where authorized
* Account restrictions

Never expose sensitive customer information unnecessarily.

---

# 11. Drivers

Features:

* Driver list
* Verification status
* Availability
* Current status
* Vehicle
* Documents
* Performance
* Delivery history
* Suspension/restriction

Sensitive documents must be protected and only accessible to administrators with the correct permission.

---

# 12. Orders

Features:

* All orders
* Search
* Filters
* Status
* Vendor
* Customer
* Driver
* Payment status
* Delivery status
* Order details
* Timeline
* Cancellation
* Refund where authorized

Use server-side pagination and filtering.

Never load thousands of orders into the browser unnecessarily.

---

# 13. Delivery Operations

Provide operational visibility into:

* Active deliveries
* Drivers
* Delivery tasks
* Assignment status
* Pickup status
* Drop-off status
* Failed deliveries
* Delayed deliveries

Provide a real-time operational view where backend infrastructure supports it.

Real-time updates should use WebSocket/STOMP rather than polling everything continuously.

---

# 14. Finance

Features:

* Transactions
* Payment status
* Commissions
* Refunds
* Payouts
* Vendor settlements
* Driver earnings
* Financial reports

Financial operations must require explicit permissions.

Destructive or financially sensitive operations require confirmation.

Example:

```text
Refund Order
      ↓
Confirmation Dialog
      ↓
Reason
      ↓
Permission validation
      ↓
API
      ↓
Result
      ↓
Audit Event
```

---

# 15. Categories & Global Taxonomy

This is a PLATFORM-OWNED capability.

Restaurants must not independently create duplicate global categories.

Platform Admin manages:

* Food categories
* Cuisine types
* Dietary classifications
* Global tags
* Category hierarchy
* Localization
* Ordering
* Activation
* Deprecation

Example:

```text
Cuisine
 ├── African
 ├── Asian
 ├── European
 └── American

Food
 ├── Pizza
 ├── Burger
 ├── Chicken
 ├── Rice
 └── Desserts
```

Restaurants reference platform-defined taxonomy.

Do not duplicate taxonomy logic inside Vendor Management.

---

# 16. Promotions

Platform-level:

* Coupons
* Campaigns
* Platform promotions
* Eligibility rules
* Usage limits
* Start/end dates
* Reporting

Vendor-specific promotions remain under Vendor Management where appropriate.

Clearly distinguish platform promotions from vendor promotions.

---

# 17. Reviews & Moderation

Features:

* Reviews
* Ratings
* Reports
* Moderation
* Abuse reports
* Disputes

Moderation actions must be permission-controlled and auditable.

---

# 18. Notifications

The dashboard must have a centralized notification center.

Notification categories include:

### Security

```text
ADMIN_LOGIN_SUCCESS
ADMIN_LOGIN_FAILED
ADMIN_ACCOUNT_LOCKED
ADMIN_PASSWORD_CHANGED
ADMIN_ROLE_CHANGED
ADMIN_PERMISSION_CHANGED
SECURITY_ALERT
```

### Vendor

```text
VENDOR_APPLICATION_SUBMITTED
VENDOR_APPROVED
VENDOR_REJECTED
VENDOR_SUSPENDED
```

### Driver

```text
DRIVER_APPLICATION_SUBMITTED
DRIVER_APPROVED
DRIVER_REJECTED
DRIVER_SUSPENDED
DRIVER_DOCUMENT_SUBMITTED
DRIVER_DOCUMENT_APPROVED
DRIVER_DOCUMENT_REJECTED
```

### Order / Delivery

```text
ORDER_PLACED
ORDER_ACCEPTED
ORDER_REJECTED
ORDER_CANCELLED
DRIVER_ASSIGNED
DELIVERY_STARTED
DELIVERY_COMPLETED
DELIVERY_FAILED
```

### Payment

```text
PAYMENT_SUCCESSFUL
PAYMENT_FAILED
REFUND_CREATED
PAYOUT_COMPLETED
```

### Platform

```text
PLATFORM_ANNOUNCEMENT
SYSTEM_MAINTENANCE
SYSTEM_ALERT
```

The final enum list must follow the backend notification/domain model.

---

# 19. Notification Delivery Architecture

> **Status note (2026-10-25).** There is no Kafka in the system. Domain events travel through Spring Modulith's in-process event bus, persisted in the `event_publication` table (`docs/ARCHITECTURE.md`). Read "Kafka" below as "the domain event bus". Introducing a broker needs evidence and the Project Owner's approval (`CLAUDE.md`, "Scalability and Performance").

Kafka is the event backbone.

It is NOT the notification UI and NOT the WebSocket transport.

Expected architecture:

```text
Domain Event
     ↓
Application Event Publisher
     ↓
Kafka
     ↓
Notification Processing
     ├── In-App
     ├── Push
     ├── SMS
     ├── Email
     └── WhatsApp
```

The frontend consumes notification APIs and real-time events.

Use WebSocket/STOMP for real-time updates where required.

---

# 20. Real-Time Chat

Chat is a separate capability.

The dashboard may provide:

* Customer support conversations
* Vendor support
* Driver support
* Conversation history
* Agent assignment
* Message status
* Online/presence state

Do not implement chat as part of the notification system.

Chat should have its own domain/API boundaries.

---

# 21. Loading & Shimmer System

Every asynchronous page must have a proper loading state.

Use skeleton/shimmer loading instead of blank screens.

Examples:

```text
Dashboard
→ KPI skeletons
→ Chart skeletons
→ Table skeletons

Vendor list
→ Filter skeleton
→ Table skeleton

Vendor details
→ Header skeleton
→ Information skeleton
→ Tabs skeleton

Orders
→ Table skeleton

Analytics
→ Chart skeletons
```

The skeleton must match the final component dimensions.

Never:

```text
Loading...
```

as the only loading experience for major screens.

Avoid full-page spinners unless the entire application is genuinely blocked.

---

# 22. Empty States

Every collection must have a meaningful empty state.

Example:

```text
No vendors found

Try changing your filters or search criteria.
```

Differentiate:

* No data
* No search results
* No permission
* Failed request

Do not use the same message for all four.

---

# 23. Error Handling

The frontend must consume the backend's standardized error response.

Expected structure:

```text
timestamp
status
code
message
path
traceId
```

Display safe human-readable messages.

Never expose:

* Stack traces
* SQL errors
* Internal class names
* Database information
* Infrastructure details

For unexpected errors:

```text
Something went wrong.
Please try again.

Reference: TRACE_ID
```

---

# 24. Authentication

Authentication must be handled centrally.

Requirements:

* Secure login
* Secure token handling
* Session expiration handling
* Refresh-token handling according to backend design
* Logout
* Unauthorized handling
* Forbidden handling
* Account lock handling
* Password change
* MFA-ready architecture

Do not store sensitive authentication material in unsafe browser storage.

Follow the backend authentication contract.

---

# 25. Authorization

Frontend authorization is for UX.

It is NOT the security boundary.

Example:

```text
User has permission
        ↓
Show button/page

User lacks permission
        ↓
Hide or disable UI
```

But every sensitive operation must still be authorized by the backend.

Permission definitions should be centralized:

```text
lib/permissions/
```

Do not scatter strings such as:

```text
if (user.permission === "ADMIN_XYZ")
```

throughout the application.

---

# 26. Tables

Enterprise tables must support:

* Server-side pagination
* Sorting
* Filtering
* Search
* Column visibility
* Row selection where appropriate
* Bulk actions where appropriate
* URL-persisted filters where useful
* Loading states
* Empty states
* Error states

Use TanStack Table.

Never render huge datasets entirely on the client.

---

# 27. Forms

Use:

* React Hook Form
* Zod
* Shared validation schemas where appropriate

Forms must provide:

* Clear validation
* Field-level errors
* Submission state
* Disabled submission during request
* Server validation errors
* Success feedback
* Failure feedback

Do not duplicate validation logic unnecessarily.

---

# 28. Confirmation Dialogs

All destructive/sensitive operations require a confirmation dialog.

Examples:

* Suspend vendor
* Suspend driver
* Suspend customer
* Delete/deprecate category
* Cancel order
* Refund
* Change admin role
* Remove permission

Never execute dangerous operations directly from a button click without confirmation.

---

# 29. Auditability

Administrative actions must be visible through Audit Logs.

Display:

* Administrator
* Action
* Resource
* Result
* Timestamp
* IP where authorized
* Trace ID
* Metadata

Audit logs should be searchable and filterable.

Audit logs are read-only from the dashboard.

---

# 30. Performance

The dashboard must be designed for long-term scale.

Use:

* Server-side pagination
* Server-side filtering
* Query caching
* Request deduplication
* Lazy loading
* Code splitting
* Virtualization for genuinely large lists
* Image optimization
* Debounced search
* Efficient WebSocket subscriptions
* Proper cache invalidation

Do not fetch unnecessary data.

Do not make multiple redundant API calls for the same resource.

---

# 31. TanStack Query

Use TanStack Query for server state.

Separate:

```text
Server State
    ↓
TanStack Query

Local UI State
    ↓
React state / Zustand when genuinely necessary
```

Do not put API/server state into Zustand unnecessarily.

Define consistent query keys.

Handle:

* Loading
* Success
* Error
* Retry
* Cache invalidation
* Optimistic updates only when safe

---

# 32. Security Requirements

Never trust frontend authorization.

Never expose secrets.

Never place:

* API secrets
* Database credentials
* Private keys
* Service credentials

in frontend code.

Only public environment variables may be exposed to the browser.

Protect against:

* XSS
* CSRF where applicable
* Token leakage
* Open redirects
* Unsafe URL handling
* Sensitive data exposure
* Broken access-control UX

Follow backend security controls as the ultimate authority.

---

# 33. Observability

The application should be designed for production observability.

Where infrastructure supports it, integrate:

* Structured frontend errors
* Trace IDs
* Correlation IDs
* Performance monitoring
* API latency monitoring
* WebSocket connection monitoring

When an API returns a trace ID, preserve it in error reporting and user-facing support references where appropriate.

---

# 34. Internationalization

Amansi targets Africa and must be designed for multiple countries.

The dashboard must be localization-ready.

At minimum design for:

* English
* French

Do not hard-code user-facing strings throughout components.

Use centralized translation resources.

Design for future:

* Arabic
* Other African languages
* Additional regional languages

Dates, numbers, currencies, and time zones must not assume one country.

---

# 35. Accessibility

Follow modern accessibility standards.

Requirements:

* Keyboard navigation
* Focus management
* Proper labels
* Accessible dialogs
* Accessible tables
* Accessible form errors
* Sufficient contrast
* Screen-reader support
* No color-only status indication

---

# 36. Code Quality Rules

Strictly enforce:

* TypeScript strict mode
* No `any` unless explicitly justified
* No duplicated business logic
* No giant components
* No giant files
* No unnecessary abstractions
* No magic strings
* No magic numbers
* No random mock data
* No hardcoded production data
* No business logic inside presentational components
* No API calls directly scattered through UI components

Prefer small, cohesive modules.

---

# 37. Backend Boundary

The frontend must respect backend bounded contexts.

Do not create frontend assumptions that violate backend ownership.

For example:

```text
Vendor Management
    owns vendor domain behavior

Platform Admin
    administers/oversees vendors
```

Platform Admin must not create its own duplicate Vendor aggregate.

The same principle applies to:

* Customer
* Driver
* Orders
* Delivery
* Payments
* Promotions
* Reviews
* Notifications
* Chat

---

# 38. Enterprise Scalability Principle

Design the dashboard for years, not for the first release.

Avoid premature micro-frontends or unnecessary distributed frontend architecture.

Use a well-structured Next.js application with clear feature boundaries.

The system must allow additional domains to be added without restructuring the entire application.

Future capabilities may include:

* Multiple countries
* Multiple currencies
* Multiple payment providers
* Multiple delivery models
* Hotels
* Marketplace
* Logistics
* Additional Amansi services

The architecture must not make these future additions unnecessarily difficult.

---

# 39. Definition of Done

A feature is not complete simply because the page renders.

Every feature must have:

* Correct architecture
* Permission checks
* API integration
* Loading state
* Shimmer/skeleton
* Empty state
* Error state
* Validation
* Responsive behavior
* Accessibility
* Auditability where required
* Proper cache handling
* Security review
* Tests where appropriate

The final implementation must feel like an **enterprise operations platform**, not an admin template or prototype.

---

# 40. Non-Negotiable Principles

1. Backend authorization is the security boundary.
2. Platform Admin does not duplicate Vendor Management domain logic.
3. Global taxonomy is platform-owned.
4. Kafka is an event backbone, not a notification UI or WebSocket replacement.
5. WebSocket/STOMP handles real-time communication where required.
6. TanStack Query handles server state.
7. shadcn/ui + Tailwind is the primary UI system.
8. Every async screen has a proper skeleton/shimmer.
9. Every destructive operation requires confirmation.
10. Every sensitive administrative operation must be auditable.
11. Never expose secrets in the frontend.
12. Never use fake production data.
13. Never sacrifice architecture for speed of implementation.
14. Prefer simple, explicit, maintainable code over unnecessary abstraction.
15. Design every module for long-term growth and high traffic.
