# Amansi Vendor Dashboard

> **Status note (2026-10-25).** There is no Kafka in the system. Wherever this document says "Kafka", read "the backend domain event bus" (Spring Modulith, in-process, persisted in `event_publication`; see `docs/ARCHITECTURE.md`). The rule that the browser never connects to the event layer directly still holds. The panel is deployed on Railway (`docs/DEPLOYMENT.md`).

## 1. Purpose

The Amansi Vendor Dashboard is the web platform used by restaurants/businesses operating on Amansi.

A vendor cannot access the dashboard until their business application has been submitted and approved by the Amansi Platform Admin.

The lifecycle is:

```text
New Vendor
    ↓
Registration
    ↓
Business Information
    ↓
Location Information
    ↓
Documents
    ↓
Account Created
    ↓
Application Submitted
    ↓
Waiting for Review
    ↓
Platform Admin Review
    ↓
 ┌───────────────┐
 │               │
Approved       Rejected
 │               │
 ↓               ↓
Dashboard      Re-application / correction
```

The Vendor Dashboard must be designed as a long-term enterprise application capable of supporting:

* Multiple countries
* Multiple cities
* Multiple restaurant locations
* Multiple staff members
* Large menus
* High order volume
* Multiple currencies
* Multiple languages
* High concurrent traffic
* Large datasets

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

Use the versions already established in the Amansi repository.

Do not introduce another UI framework.

The Vendor Dashboard must use one consistent design system.

---

# 3. Vendor Account Lifecycle

A vendor account has a controlled lifecycle.

Recommended states:

```text
DRAFT
SUBMITTED
UNDER_REVIEW
APPROVED
REJECTED
SUSPENDED
DEACTIVATED
```

The exact states must follow the backend Vendor Management domain.

The frontend must never invent its own vendor lifecycle state machine.

---

# 4. Registration

If a vendor does not have an account, they can select:

```text
Create Vendor Account
```

Registration must be a structured multi-step process.

Do not create one enormous registration form.

Recommended steps:

```text
1. Account
2. Business
3. Location
4. Legal Information
5. Documents
6. Review
7. Submit
```

---

# 5. Account Registration

Collect the minimum information required to create the vendor account.

Possible fields:

* Owner/contact name
* Email
* Phone number
* Password
* Confirm password
* Country
* Preferred language

Use:

* React Hook Form
* Zod
* Server-side validation

Never rely only on frontend validation.

---

# 6. Business Information

Collect:

* Business name
* Business type
* Description
* Cuisine/category selection
* Contact information
* Business registration information where applicable
* Tax/legal information where applicable

Global categories and taxonomy must come from the Platform Admin-managed taxonomy.

The vendor must NOT create global categories.

Example:

```text
Cuisine:
[ African ▼ ]

Categories:
[ Chicken ]
[ Rice ]
[ Fast Food ]
```

These values reference platform-managed taxonomy.

---

# 7. Location

Vendor location information may include:

* Country
* City
* Address
* Latitude
* Longitude
* Business location
* Delivery/service area where applicable

Use the existing Amansi maps/geolocation architecture.

Do not make the vendor manually enter coordinates where the map/location system can determine them safely.

---

# 8. Documents

Vendor registration must support document submission.

Examples may include:

* Business registration document
* Owner identification
* Tax document
* Restaurant/business license
* Other country-specific documents

The exact document requirements must be configurable according to country and business type.

The frontend must support:

* Upload
* Preview
* Replace
* Remove before submission
* Upload progress
* Validation
* File size validation
* File type validation
* Upload failure recovery

Never expose private document URLs unnecessarily.

---

# 9. Application Review

Before submission show a complete review page:

```text
Account
✓

Business
✓

Location
✓

Documents
✓
```

The vendor must explicitly confirm that the submitted information is accurate.

After submission:

```text
Application Submitted
        ↓
Waiting for Platform Admin Review
```

The vendor must not be able to modify restricted application information while it is under review unless the backend explicitly allows editing.

---

# 10. Waiting Page

After successful submission, redirect the vendor to:

```text
/vendor/waiting
```

The waiting page must clearly communicate:

```text
Your application is under review.

Our team will review your business information
and documents. You will be notified when a decision
has been made.
```

Display:

* Application status
* Submission date
* Current review status
* Support/contact option
* Logout button

### Logout

The waiting page MUST have a visible:

```text
Logout
```

button.

Logout must use the shared confirmation dialog:

```text
Are you sure you want to log out?

Cancel
Logout
```

After logout, redirect to the vendor login page.

---

# 11. Application Status

The waiting experience must react to backend status.

Possible states:

```text
SUBMITTED
UNDER_REVIEW
APPROVED
REJECTED
```

When the application becomes approved:

```text
Application Approved
       ↓
Refresh / real-time event
       ↓
Redirect to Dashboard
```

Do not require the vendor to repeatedly manually refresh the page if the backend supports real-time status updates.

Use WebSocket/STOMP where appropriate.

---

# 12. Rejected Application

If the Platform Admin rejects the application, clearly display:

* Rejection status
* Rejection reason
* Required corrections
* Documents/information requiring correction

Example:

```text
Application requires changes

Reason:
Business registration document is incomplete.

[Review Application]
[Update Documents]
```

Do not expose internal administrative information.

The vendor should only receive the safe rejection reason intended for them.

---

# 13. Approved Vendor

Only an approved vendor can access the main dashboard.

Backend authorization remains the ultimate security boundary.

Frontend route protection must also prevent unauthorized navigation.

Example:

```text
Not authenticated
        ↓
Login

Authenticated but application pending
        ↓
Waiting page

Authenticated + rejected
        ↓
Correction flow

Authenticated + approved
        ↓
Vendor Dashboard

Suspended
        ↓
Suspended Account page
```

Never rely only on frontend route guards.

---

# 14. Vendor Dashboard Layout

Main layout:

```text
┌──────────────────────────────────────────────────────────────┐
│ Header                                                       │
├────────────────┬─────────────────────────────────────────────┤
│ Sidebar        │ Main Content                                │
│                │                                             │
│ Navigation     │ Page                                        │
│                │                                             │
└────────────────┴─────────────────────────────────────────────┘
```

Desktop is the primary environment.

Support responsive layouts for smaller screens.

---

# 15. Vendor Sidebar

Recommended navigation:

```text
Dashboard

Orders
  All Orders
  Active Orders
  Order History

Restaurant
  Business Profile
  Locations
  Opening Hours
  Staff

Menu
  Menu Groups
  Products
  Categories
  Options / Add-ons

Delivery
  Delivery Settings
  Delivery History

Promotions
  Promotions
  Coupons

Finance
  Transactions
  Earnings
  Payouts

Reviews
  Customer Reviews

Analytics
  Sales
  Orders
  Products
  Customers

Notifications

Support

Settings
```

Only show functionality that belongs to the vendor.

Platform-wide administration remains in Platform Admin.

---

# 16. Header

The header should contain:

### Left

* Sidebar toggle
* Breadcrumb
* Current page

### Center

Global vendor search where useful.

### Right

* Notifications
* Support
* Language selector
* Vendor profile
* Logout

If the vendor has multiple locations, provide a clear:

```text
Current Location
[ Bamako - Location 1 ▼ ]
```

selection.

Location context must be obvious throughout the application.

---

# 17. Multi-Location Vendors

Amansi supports businesses with multiple locations.

The architecture must distinguish:

```text
Vendor / Business
        │
        ├── Location A
        ├── Location B
        └── Location C
```

Vendor-level information should not accidentally be treated as location-level information.

For example:

### Vendor-level

* Business identity
* Legal information
* Owner
* Staff/business administration

### Location-level

* Address
* Opening hours
* Menu availability
* Orders
* Delivery configuration
* Operational status

The UI must always make the current location context clear.

---

# 18. Dashboard Home

Display useful operational information.

### Live rider map

Each active order that has a rider assigned opens a live map: the restaurant pin, the rider moving in real
time, the rider's first name and the delivery step. The map closes by itself when the delivery ends. The
vendor never sees the customer's pin, the route or the arrival time (`LIVE_TRACKING.md`).

### KPI cards

* Today's Orders
* Today's Revenue
* Active Orders
* Completed Orders
* Cancelled Orders

### Operational widgets

* New orders
* Orders preparing
* Orders ready
* Orders awaiting action

### Analytics

* Sales trend
* Order trend
* Popular products
* Customer activity

Use real backend data.

Never use fake statistics in production.

---

# 19. Orders

The first Orders slice is implemented as described in
`docs/superpowers/specs/2026-09-26-vendor-order-handling-design.md`: lists (New, Preparing, Ready,
History, All), order detail, accept, reject, prepare, ready and cancel with required reasons, and
20-second polling. Not built yet: search, delivery status, timeline, a completed archive view and
real-time updates. The vendor sees no customer information (privacy rule), so "Customer
information allowed by policy" below is empty for now.

Vendor order management is one of the most important areas.

Support:

* New orders
* Accept order
* Reject order
* Preparing
* Ready
* Completed
* Cancelled

The exact state machine must come from the backend Ordering domain.

Provide:

* Order list
* Filters
* Search
* Order details
* Customer information allowed by policy
* Items
* Pricing
* Payment status
* Delivery status
* Timeline

Use real-time updates where supported.

---

# 20. Menu Management

Vendor menu management includes:

* Menu groups
* Products
* Product descriptions
* Prices
* Images
* Availability
* Options
* Add-ons
* Product status

The vendor can manage their products.

However:

**Global taxonomy remains Platform Admin controlled.**

Example:

```text
Platform Category
        ↓
Pizza

Vendor Product
        ↓
Chicken Pizza
```

The vendor does not create another global `Pizza` category.

---

# 21. Menu Groups

Menu groups are vendor-owned.

Examples:

```text
Breakfast
Lunch
Dinner
Popular
Drinks
Desserts
```

Menu groups may be assigned to products.

This is different from global platform taxonomy.

---

# 22. Restaurant Profile

Vendor can manage:

* Business profile
* Logo
* Cover image
* Description
* Contact information
* Opening hours
* Location information where permitted
* Restaurant status

Changes to sensitive legal information may require Platform Admin review.

---

# 23. Staff

Support vendor staff management where authorized.

Possible roles:

```text
OWNER
MANAGER
STAFF
```

Permissions should be granular.

Examples:

```text
ORDER_READ
ORDER_UPDATE
MENU_READ
MENU_UPDATE
STAFF_READ
STAFF_MANAGE
FINANCE_READ
ANALYTICS_READ
```

Do not use a simplistic:

```text
isOwner = true
```

authorization system.

Backend authorization remains the security boundary.

---

# 24. Promotions

Vendor-specific:

* Discounts
* Coupons
* Product promotions
* Campaign participation

Platform-level promotions remain controlled by Platform Admin.

Clearly distinguish:

```text
Platform Promotion
        vs
Vendor Promotion
```

---

# 25. Finance

Vendor can view:

* Transactions
* Earnings
* Commissions
* Refunds
* Payouts
* Settlement history

Financial information must come from backend APIs.

Do not calculate authoritative financial totals only in the frontend.

---

# 26. Reviews

Vendor can view:

* Customer reviews
* Ratings
* Review details
* Review trends

Where permitted, vendors may respond to reviews.

Moderation remains controlled by the platform.

---

# 27. Analytics

Vendor analytics:

* Revenue
* Orders
* Average order value
* Popular products
* Order completion
* Cancellation rate
* Customer trends

Use Recharts for visualizations.

Charts must use real API data.

---

# 28. Notifications

Vendor notification center should support events such as:

```text
APPLICATION_APPROVED
APPLICATION_REJECTED
APPLICATION_REVIEW_REQUIRED

NEW_ORDER
ORDER_ACCEPTED
ORDER_CANCELLED
ORDER_READY

PAYMENT_RECEIVED
PAYOUT_COMPLETED
PAYOUT_FAILED

NEW_REVIEW
PROMOTION_STARTED
PROMOTION_ENDED

SYSTEM_ANNOUNCEMENT
SECURITY_ALERT
```

The final notification taxonomy must follow the backend Notification module.

Notifications can be delivered through:

* In-app
* WebSocket
* Push where supported
* Email
* SMS

Kafka remains the backend event backbone and must not be treated as the frontend notification transport.

---

# 29. Loading & Shimmer

Every asynchronous page must have a proper skeleton.

Examples:

```text
Dashboard
→ KPI skeletons
→ Chart skeletons
→ Order skeletons

Orders
→ Filter skeleton
→ Table skeleton

Menu
→ Category skeleton
→ Product skeleton

Profile
→ Header skeleton
→ Form skeleton

Analytics
→ Chart skeletons
```

Skeleton dimensions should closely match the final UI.

Do not show blank white screens.

Avoid using a full-screen spinner for normal API loading.

---

# 30. Empty States

Every collection needs a proper empty state.

Examples:

```text
No orders yet

Your new orders will appear here.
```

```text
No products

Create your first menu product.
```

```text
No reviews yet

Customer reviews will appear here.
```

Distinguish:

* Empty
* Search returned nothing
* Loading
* Error
* Unauthorized

---

# 31. Forms

Use:

* React Hook Form
* Zod

Forms must support:

* Field validation
* Server validation
* Submission state
* Error state
* Success state
* Unsaved-change handling where appropriate

Never duplicate complex business validation only in the frontend.

---

# 32. Confirmation Dialogs

Use shared confirmation dialogs for destructive operations.

Examples:

* Delete product
* Remove staff
* Disable product
* Reject order
* Cancel order
* Logout
* Remove image

Example:

```text
Disable this product?

Customers will no longer be able to order it.

Cancel
Disable
```

---

# 33. Authentication & Security

The vendor dashboard must enforce:

* Secure authentication
* Session management
* Logout
* Token/session expiration
* Unauthorized handling
* Forbidden handling
* Password management
* Account security
* MFA readiness

Never store secrets in frontend source code.

Never expose backend credentials.

Never trust frontend authorization.

The backend is always the security boundary.

---

# 34. Vendor Authorization

Vendor users must only access resources belonging to their authorized business/location scope.

Example:

```text
Vendor A
   ↓
Business A
   ├── Location 1
   └── Location 2

Vendor B
   ↓
Business B
```

Vendor A must never be able to access Vendor B resources by manipulating:

* URL parameters
* IDs
* Query parameters
* Request payloads

The backend must enforce tenant and location authorization.

---

# 35. API Architecture

Use a centralized API layer.

Do not scatter:

```text
fetch(...)
axios(...)
```

through UI components.

Use feature-specific API/query modules.

Example:

```text
features/orders/api/
features/menu/api/
features/profile/api/
features/finance/api/
```

TanStack Query manages server state.

---

# 36. Tables

Use TanStack Table.

Tables should support:

* Server pagination
* Search
* Filtering
* Sorting
* Column visibility
* Loading state
* Empty state
* Error state
* URL-persisted filters where useful

Do not load massive datasets into the browser.

---

# 37. Performance

Design for high traffic and large vendors.

Use:

* Server-side pagination
* Server-side filtering
* Query caching
* Request deduplication
* Lazy loading
* Code splitting
* Image optimization
* Debounced search
* Efficient WebSocket subscriptions
* Proper cache invalidation

Avoid unnecessary API requests.

---

# 38. Internationalization

Amansi targets Africa.

The Vendor Dashboard must be localization-ready.

At minimum:

* French
* English

Do not hard-code user-facing strings inside components.

Dates, currencies, numbers and time zones must be configurable.

Do not assume Mali forever.

---

# 39. Accessibility

Support:

* Keyboard navigation
* Screen readers
* Accessible forms
* Accessible dialogs
* Accessible tables
* Proper focus management
* Sufficient contrast
* Non-color-only status indicators

---

# 40. Error Handling

Use the backend's standardized API error structure.

Expected:

```text
timestamp
status
code
message
path
traceId
```

Never expose:

* Stack traces
* SQL errors
* Internal backend details
* Infrastructure information

For unexpected errors:

```text
Something went wrong.
Please try again.

Reference: TRACE_ID
```

---

# 41. Real-Time Operations

Vendor dashboard should support real-time updates where required.

Examples:

```text
New Order
    ↓
WebSocket/STOMP
    ↓
Vendor Dashboard
    ↓
Notification + UI update
```

Use WebSocket for real-time delivery.

Use TanStack Query for server state and synchronization.

Kafka remains an internal backend event backbone.

Do not connect the browser directly to Kafka.

---

# 42. Support

Provide a vendor support area for:

* Support requests
* Conversations
* Platform announcements
* Help resources

Real-time support chat may use:

```text
WebSocket/STOMP
```

Chat must remain separate from notifications.

---

# 43. Code Quality

Strictly enforce:

* TypeScript strict mode
* No unnecessary `any`
* No duplicated business logic
* No giant components
* No giant files
* No magic strings
* No magic numbers
* No fake production data
* No API calls directly scattered across components
* No business logic in presentational components
* No unnecessary abstractions

Prefer small, cohesive, testable modules.

---

# 44. Backend Boundary

The frontend must respect the Amansi backend bounded contexts.

Vendor Dashboard consumes the Vendor Management domain rather than recreating it.

Example:

```text
Vendor Dashboard
       │
       ▼
Vendor Management APIs
       │
       ├── Business
       ├── Locations
       ├── Staff
       └── Vendor lifecycle
```

Likewise:

```text
Orders → Ordering domain
Payments → Payments domain
Delivery → Delivery domain
Notifications → Notification domain
Chat → Chat domain
```

Do not duplicate backend business rules in the frontend.

---

# 45. Definition of Done

A feature is complete only when it has:

* Correct UI
* Correct API integration
* Permission handling
* Loading/shimmer state
* Empty state
* Error state
* Validation
* Responsive behavior
* Accessibility
* Security consideration
* Proper cache handling
* Real-time handling where required
* Tests where appropriate

---

# 46. Non-Negotiable Vendor Lifecycle

The following lifecycle must always be respected:

```text
No Account
    ↓
Register
    ↓
Submit Business Information
    ↓
Submit Documents
    ↓
Review Submission
    ↓
Submit Application
    ↓
Waiting Page
    │
    ├── Logout
    │
    ├── Rejected
    │      ↓
    │   Correction
    │      ↓
    │   Resubmit
    │
    └── Approved
           ↓
       Vendor Dashboard
```

A vendor must NEVER gain access to the operational dashboard before backend approval.

Frontend route protection improves UX, but backend authorization is the final security boundary.

---

# 47. Long-Term Architecture

The Vendor Dashboard must remain maintainable as Amansi grows.

Do not build it as a simple CRUD admin template.

The architecture must support:

* Multi-country
* Multi-currency
* Multi-location vendors
* Vendor staff
* Large menus
* High order volume
* Platform promotions
* Multiple payment providers
* Multiple delivery models
* Localization
* Future Amansi marketplace services

Build for years of evolution, not only the first release.