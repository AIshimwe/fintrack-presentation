"""create_fintrack_presentation.py
Generates a concise PowerPoint summary for the FinTrack app.

Usage:
  python -m pip install python-pptx
  python scripts/create_fintrack_presentation.py

This will write: FinTrack_Presentation.pptx in the repo root.
"""
from pptx import Presentation
from pptx.util import Inches, Pt

prs = Presentation()

# Helper to add title + bullet slide
def add_bullet_slide(title, bullets):
    slide_layout = prs.slide_layouts[1]  # Title and Content
    slide = prs.slides.add_slide(slide_layout)
    slide.shapes.title.text = title
    body = slide.shapes.placeholders[1].text_frame
    body.clear()
    body.word_wrap = True
    for i, b in enumerate(bullets):
        if i == 0:
            p = body.paragraphs[0]
            p.text = b
        else:
            p = body.add_paragraph()
            p.text = b
        p.font.size = Pt(18)
    return slide

# Title slide
slide_layout = prs.slide_layouts[0]
slide = prs.slides.add_slide(slide_layout)
slide.shapes.title.text = "FinTrack — Architecture & Design Overview"
slide.placeholders[1].text = "A concise presentation describing structure, components, and runtime flow."

# Slide 1: Architecture at a Glance
add_bullet_slide(
    "Architecture at a Glance",
    [
        "Modular SwiftUI app with clear separation: Views, ViewModels, Services, Models, Theme.",
        "Global state created at app entry and injected via environmentObjects for clarity."
    ]
)

# Slide 2: App Entry & Platform Bridge
add_bullet_slide(
    "App Entry & Platform Bridge",
    [
        "FinTrackApp: configures Firebase, creates shared @StateObject instances, and selects initial view.",
        "AppDelegate: handles APNs and forwards tokens/notifications to services (platform integration)."
    ]
)

# Slide 3: App Gate & Root UI
add_bullet_slide(
    "App Gate & Root UI",
    [
        "ContentView: shows auth flow or root UI depending on login state; hosts MFA sheets.",
        "AdaptiveRootView: chooses sidebar (large screens) or tabs (compact) for adaptive UX."
    ]
)

# Slide 4: Navigation UI
add_bullet_slide(
    "Navigation UI",
    [
        "MainTabView: primary mobile navigation with polished tab-bar appearance.",
        "NavigationSplitView used for desktop/pad for a two-column experience.",
    ]
)

# Slide 5: Authentication Screens
add_bullet_slide(
    "Authentication Screens",
    [
        "AuthPage: tabbed switcher for Sign In / Sign Up with animated transitions.",
        "SignUpView: animated form fields and legal links; reuses component primitives."
    ]
)

# Slide 6: Theme & Design System
add_bullet_slide(
    "Theme & Design System",
    [
        "AppTheme + AppStyle: centralize colors, semantic tokens, and view modifiers.",
        "Reusable components (AnimatedButton, AnimatedFormField) deliver consistent UI." 
    ]
)

# Slide 7: ViewModels (State Layer)
add_bullet_slide(
    "ViewModels (State Layer)",
    [
        "AuthViewModel, TransactionViewModel, NotificationCenterViewModel manage reactive state.",
        "Views subscribe to @Published properties; logic stays separate from UI code."
    ]
)

# Slide 8: Services & Integrations
add_bullet_slide(
    "Services & Integrations",
    [
        "NotificationService, FirebaseAuthManager, FirestoreService, EmailService: encapsulate external APIs.",
        "Services keep side-effects out of ViewModels and Views for better testability."
    ]
)

# Slide 9: Localization & Models
add_bullet_slide(
    "Localization & Models",
    [
        "LanguageManager: single source of truth for user-facing strings and localization.",
        "Models (AppUser, Transaction, AppNotification) are lightweight data contracts used by ViewModels."
    ]
)

# Slide 10: Runtime Flow (one-liner)
add_bullet_slide(
    "Runtime Flow",
    [
        "App launches -> FinTrackApp wires global state -> ContentView shows auth or root -> views bind to ViewModels -> ViewModels call Services -> Services persist/call backends.",
    ]
)

# Slide 11: Key Talking Points
add_bullet_slide(
    "Key Talking Points",
    [
        "Single source of truth: global @StateObject creation in app entry.",
        "Separation of concerns: Views, ViewModels, Services, Theme.",
        "Adaptive UX: clean split between sidebar and tabs for different devices.",
        "Localization & theming make UI and copy iteratable without code changes."
    ]
)

# Slide 12: Closing / Next Steps
add_bullet_slide(
    "Closing / Next Steps",
    [
        "The structure supports incremental changes: swap services, adjust theme, or extend ViewModels.",
        "I can produce a Version 2 deck with mockups and deep-dive slides on any area you choose."
    ]
)

# Save
output_path = "FinTrack_Presentation.pptx"
prs.save(output_path)
print(f"Presentation written to: {output_path}")
