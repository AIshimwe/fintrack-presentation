"""create_fintrack_speaker_notes_pdf.py
Generates a clean, printable speaker-notes PDF for the FinTrack presentation.

Usage:
  python -m pip install reportlab
  python scripts/create_fintrack_speaker_notes_pdf.py

This will write: FinTrack_SpeakerNotes.pdf in the repo root.
"""
from reportlab.lib.pagesizes import letter
from reportlab.pdfgen import canvas
from reportlab.lib.units import inch
from reportlab.lib import colors
import textwrap

OUTPUT = "FinTrack_SpeakerNotes.pdf"
PAGE_WIDTH, PAGE_HEIGHT = letter
# More compact margins and spacing to fit content vertically
MARGIN = 0.45 * inch
LINE_HEIGHT = 13
TITLE_SIZE = 18
HEADING_SIZE = 12
BODY_SIZE = 10
ACCENT = colors.HexColor("#2563EB")
LEFT_COL_WIDTH = 2.5 * inch
GAP = 0.3 * inch
RIGHT_COL_X = MARGIN + LEFT_COL_WIDTH + GAP
RIGHT_COL_WIDTH = PAGE_WIDTH - RIGHT_COL_X - MARGIN

# Structured slides with short bullets and full speaker notes
slides = [
    {
        "title": "FinTrack — Architecture & Design Overview",
        "bullets": ["Modular SwiftUI app", "Clear separation: Views, ViewModels, Services, Models, Theme"],
        "notes": "Good [morning/afternoon]. I’m [Your Name]. Today I’ll walk you through FinTrack — a modular SwiftUI personal finance app that demonstrates clear separation of concerns, an adaptive UI, and production-ready integrations. I’ll cover the app structure, key files, runtime flow, UX decisions, and next steps. I’ll also demo the main flows. If you prefer, we can stop for questions after the demo."
    },
    {
        "title": "Architecture at a Glance",
        "bullets": ["Views compose UI", "ViewModels expose reactive state", "Services encapsulate external systems"],
        "notes": "High level: FinTrack is organized into Views, ViewModels, Services, Models, and a Theme layer. Views compose the UI, ViewModels expose reactive state, Services encapsulate external systems, Models define data, and Theme ensures consistent visual identity. This layout makes features easy to add, test, and maintain."
    },
    {
        "title": "App Entry & Platform Bridge",
        "bullets": ["FinTrackApp configures Firebase and global state", "AppDelegate handles APNs and notification forwarding"],
        "notes": "At startup FinTrackApp configures platform dependencies like Firebase, instantiates the app’s shared state using @StateObject, and decides whether to show onboarding or the main content. The small AppDelegate bridges OS-level events — for example, registering for APNs and handing tokens to authentication or notification services — which keeps platform concerns out of UI code."
    },
    {
        "title": "Authentication Gate",
        "bullets": ["ContentView chooses auth or main root", "MFA flows presented as sheets"],
        "notes": "The ContentView acts as the simple gate: if AuthViewModel reports the user is logged in, it shows the main app; otherwise it presents AuthPage for sign-in / sign-up. MFA flows are presented as sheets here, which keeps the main navigation clean and the auth flow isolated."
    },
    {
        "title": "Root Navigation & Adaptive Layout",
        "bullets": ["AdaptiveRootView: sidebar on large screens, tabs on compact", "Consistent UX across devices"],
        "notes": "AdaptiveRootView chooses the overall layout depending on device size: a NavigationSplitView (sidebar + detail) for large screens and MainTabView for compact devices. This deliberate separation gives us a native-feeling experience on iPad / macCatalyst while keeping mobile navigation efficient."
    },
    {
        "title": "MainTabView and Navigation Polishing",
        "bullets": ["Mobile tab bar with custom appearance", "Ensures brand-consistent icons and typography"],
        "notes": "MainTabView provides the mobile tab bar and actively configures the UITabBar appearance for consistent branding and typography. This is where we set icon colors, text styles, and ensure the tab bar matches the theme."
    },
    {
        "title": "Authentication Screens & UX",
        "bullets": ["AuthPage toggles Login/Signup", "Reusable animated form components"],
        "notes": "AuthPage switches between LoginView and SignUpView with animated tabs. SignUpView contains the animated form fields and legal links. Important presentation points: these are componentized — AnimatedFormField and AnimatedButton are reusable, producing a consistent, polished sign-up experience that’s accessible and friendly."
    },
    {
        "title": "Theme & Design System",
        "bullets": ["AppTheme and AppStyle centralize tokens", "View modifiers and button styles for consistency"],
        "notes": "The design system is implemented in AppTheme and AppStyle. AppTheme centralizes color tokens, semantic colors (success/error), and typography. AppStyle injects the theme via the environment and provides view modifiers like cardContainer() and button styles — so visuals are changed in one place and propagate everywhere."
    },
    {
        "title": "Localization & Copy Management",
        "bullets": ["LanguageManager centralizes strings", "Single source of truth for copy changes"],
        "notes": "All user-facing strings are centralized in LanguageManager using keys like dont_have_account and sign_up. This is a single source of truth for copy and languages so product can update labels without hunting through individual views — a huge win for localization and UX testing."
    },
    {
        "title": "ViewModels: State & Reactivity",
        "bullets": ["AuthViewModel holds session and preferences", "Domain ViewModels expose @Published state"],
        "notes": "ViewModels are ObservableObjects used across the app. AuthViewModel manages session state, MFA flags, and preferences such as prefersDarkMode. TransactionViewModel and NotificationCenterViewModel expose published properties used directly by Views. The pattern: Views react to @Published fields; ViewModels handle orchestration and call Services for side effects."
    },
    {
        "title": "Services & Integrations",
        "bullets": ["NotificationService, Firebase managers, EmailService", "Services act as facades for external systems"],
        "notes": "Services are the app’s plumbing layer: NotificationService handles scheduling, recording and sending notifications; FirebaseAuthManager and FirestoreService encapsulate backend interactions; KeychainService handles secure storage. The important talking point: Services are facades, keeping business code decoupled from third-party SDKs so the app is easier to test and replace."
    },
    {
        "title": "Models & Data Flow",
        "bullets": ["AppUser, Transaction, AppNotification define data", "Services and ViewModels use these contracts"],
        "notes": "Models like AppUser, Transaction, and AppNotification define the app’s data contracts. ViewModels and Services exchange these types; the app stores some settings locally (UserDefaults) and persists domain data in Firestore, which is isolated behind the service layer."
    },
    {
        "title": "Notifications & Email Workflows",
        "bullets": ["NotificationService drives triggers and emails", "Records notifications and sends alerts"],
        "notes": "Notification logic is driven by NotificationService. It reads user settings, decides triggers (large transaction, low balance, weekly summary), records the notification in Firestore, and can send email alerts using EmailService. This separation lets the UI remain focused on presentation while the service handles policy and side effects."
    },
    {
        "title": "Runtime Flow (one-liner)",
        "bullets": ["App launch → FinTrackApp → ContentView → AdaptiveRootView → ViewModels → Services"],
        "notes": "Runtime flow summary: app launch → FinTrackApp wires global state → ContentView chooses auth or root → AdaptiveRootView presents navigation → Views bind to ViewModels → ViewModels call Services. Use this when explaining overall interactions in one sentence."
    },
    {
        "title": "Demo Script (live) — Steps to show",
        "bullets": ["Sign up flow", "Add a transaction", "Open Stats and Notification Center"],
        "notes": "Demo steps: 1) Open the app and show animated auth header; 2) Tap Sign Up and fill animated fields; 3) Complete sign-up and land on HomePage; 4) Add a transaction and show TransactionViewModel update; 5) Show Stats and the weekly summary; 6) Open Notification Center overlay. Narrate the corresponding file names as you click."
    },
    {
        "title": "Design & UX Decisions",
        "bullets": ["Animations for onboarding", "Adaptive navigation and readable cards"],
        "notes": "Key UX decisions: animations for friendly onboarding; clear spacing and card UI for transaction readability; adaptive navigation for platform parity; and accessible button and feedback patterns (haptics in FilledAccentButtonStyle). These are implemented as reusable components for consistency."
    },
    {
        "title": "Where to Change Copy, Theme, or Add Features",
        "bullets": ["Change strings in LanguageManager", "Update colors in AppTheme"],
        "notes": "Practical pointers: Change any label centrally via LanguageManager.swift. Update colors or fonts in AppTheme.swift and propagate via AppStyle.swift. Add or adjust notification logic in NotificationService.swift. Add a new feature page by creating a View and exposing state through a ViewModel and Service. These places let you iterate quickly without breaking the rest of the app."
    },
    {
        "title": "Tests, Maintainability & Risks",
        "bullets": ["ViewModels and Services are testable", "External dependencies (Firebase) should be mocked"],
        "notes": "The project is arranged for testability: ViewModels and Services are separable, so unit tests can cover state and side-effect orchestration. Risks to call out: Firebase APIs are external dependencies — mock or stub them for reliable testing. Also, ensure localized strings in LanguageManager match UI to avoid overflow in some languages."
    },
    {
        "title": "Deployment & Ops",
        "bullets": ["Firebase for auth and sync", "APNs entitlements via AppDelegate"],
        "notes": "The app is set up for production: Firebase handles auth and sync, email alerts are produced by EmailService, and push requires proper APNs configuration handled by AppDelegate. For store release, ensure entitlements and API keys are configured in Xcode and CI signs builds securely."
    },
    {
        "title": "Roadmap & Next Steps",
        "bullets": ["Add e2e tests", "Multi-currency and improved budgeting rules"],
        "notes": "Suggested roadmap: 1) Add e2e tests for sign-up and transaction flows, 2) Add multi-currency and improved budgeting rules, 3) Add user preferences for notification cadence, 4) Integrate analytics to track key user journeys. Each item fits cleanly into the current architecture."
    },
    {
        "title": "Q&A and Closing",
        "bullets": ["Invite questions", "Offer follow-ups and appendix"],
        "notes": "That covers the structure and design. I’m happy to answer questions now: code-level, product, or architecture decisions — whatever you’d like to dive into. Thank you. If you want, I can add speaker notes to the slides or generate a deeper technical appendix."
    }
]


def _draw_header(c, title, slide_index, total, continued=False):
    # Header bar with title and slide index
    c.setFillColor(ACCENT)
    c.rect(0, PAGE_HEIGHT - 0.95 * inch, PAGE_WIDTH, 0.95 * inch, stroke=0, fill=1)
    c.setFillColor(colors.white)
    c.setFont("Helvetica-Bold", TITLE_SIZE)
    title_text = title + (" (continued)" if continued else "")
    c.drawString(MARGIN, PAGE_HEIGHT - 0.55 * inch, title_text)
    c.setFont("Helvetica", 9)
    c.drawRightString(PAGE_WIDTH - MARGIN, PAGE_HEIGHT - 0.55 * inch, f"Slide {slide_index}")


def draw_page(c, slide, slide_index, total):
    # First page for this slide with two-column layout
    _draw_header(c, slide["title"], slide_index, total, continued=False)

    # Left column: bullets (compact)
    c.setFillColor(colors.black)
    c.setFont("Helvetica-Bold", HEADING_SIZE)
    c.drawString(MARGIN, PAGE_HEIGHT - 1.05 * inch, "Slide summary:")
    c.setFont("Helvetica", BODY_SIZE)
    y_left = PAGE_HEIGHT - 1.3 * inch
    for b in slide["bullets"]:
        wrapped = textwrap.wrap(b, width=40)
        c.drawString(MARGIN + 6, y_left, u"• " + wrapped[0])
        y_left -= LINE_HEIGHT
        for line in wrapped[1:]:
            c.drawString(MARGIN + 18, y_left, line)
            y_left -= LINE_HEIGHT
        y_left -= LINE_HEIGHT * 0.1

    # Right column: speaker notes using wider area
    c.setFont("Helvetica-Bold", HEADING_SIZE)
    c.drawString(RIGHT_COL_X, PAGE_HEIGHT - 1.05 * inch, "Speaker notes:")
    c.setFont("Helvetica", BODY_SIZE)
    y_right = PAGE_HEIGHT - 1.3 * inch

    # Wrap notes to fit the right column width
    approx_chars = int(RIGHT_COL_WIDTH / (BODY_SIZE * 0.55))
    wrapped_notes = textwrap.wrap(slide["notes"], width=max(40, approx_chars))
    line_index = 0
    total_lines = len(wrapped_notes)
    page_count = 0

    while line_index < total_lines:
        # draw lines in right column until bottom
        while line_index < total_lines and y_right > MARGIN + 0.4 * inch:
            c.drawString(RIGHT_COL_X, y_right, wrapped_notes[line_index])
            y_right -= LINE_HEIGHT
            line_index += 1

        page_count += 1
        if line_index < total_lines:
            # continuation page: header and then notes full-width
            c.showPage()
            _draw_header(c, slide["title"], slide_index, total, continued=True)
            c.setFont("Helvetica", BODY_SIZE)
            # start notes area closer to header
            y_right = PAGE_HEIGHT - 1.3 * inch
            # on continuation pages, use full width for readability
            approx_chars_cont = int((PAGE_WIDTH - 2 * MARGIN) / (BODY_SIZE * 0.55))
            cont_wrapped = textwrap.wrap(" ".join(wrapped_notes[line_index:]), width=max(60, approx_chars_cont))
            # replace wrapped_notes with continuation chunk to draw sequentially
            wrapped_notes = cont_wrapped
            total_lines = len(wrapped_notes)
            line_index = 0

    return page_count


def main():
    c = canvas.Canvas(OUTPUT, pagesize=letter)
    total = len(slides)
    overall_page = 0
    for idx, s in enumerate(slides, start=1):
        pages_used = draw_page(c, s, idx, total)
        # After draw_page returns, we are on the last page for that slide
        # Add footer(s) for each page used
        for p in range(pages_used):
            overall_page += 1
            footer = f"FinTrack — Speaker Notes    Slide {idx}    Page {overall_page}"
            c.setFont("Helvetica", 9)
            c.setFillColor(colors.grey)
            c.drawRightString(PAGE_WIDTH - MARGIN, MARGIN - 0.1 * inch, footer)
            c.showPage()
    c.save()
    print(f"Speaker notes PDF written to: {OUTPUT}")

if __name__ == '__main__':
    main()
