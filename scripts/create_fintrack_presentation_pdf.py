"""create_fintrack_presentation_pdf.py
Generates a concise PDF summary for the FinTrack app.

Usage:
  python -m pip install reportlab
  python scripts/create_fintrack_presentation_pdf.py

This will write: FinTrack_Presentation.pdf in the repo root.
"""
from reportlab.lib.pagesizes import landscape, letter
from reportlab.pdfgen import canvas
from reportlab.lib.units import inch
from reportlab.lib import colors
import textwrap

OUTPUT = "FinTrack_Presentation.pdf"
# Use landscape letter for slide-like aspect ratio
PAGE_WIDTH, PAGE_HEIGHT = landscape(letter)
MARGIN = 0.6 * inch
TITLE_FONT_SIZE = 36
SUBTITLE_FONT_SIZE = 18
BULLET_FONT_SIZE = 20
LINE_HEIGHT = 28
ACCENT_COLOR = colors.HexColor("#2563EB")

slides = [
    ("FinTrack — Architecture & Design Overview", ["A concise presentation describing structure, components, and runtime flow."]),
    ("Architecture at a Glance", [
        "Modular SwiftUI app with clear separation: Views, ViewModels, Services, Models, Theme.",
        "Global state created at app entry and injected via environmentObjects for clarity."]),
    ("App Entry & Platform Bridge", [
        "FinTrackApp: configures Firebase, creates shared @StateObject instances, and selects initial view.",
        "AppDelegate: handles APNs and forwards tokens/notifications to services (platform integration)."]),
    ("App Gate & Root UI", [
        "ContentView: shows auth flow or root UI depending on login state; hosts MFA sheets.",
        "AdaptiveRootView: chooses sidebar (large screens) or tabs (compact) for adaptive UX."]),
    ("Navigation UI", [
        "MainTabView: primary mobile navigation with polished tab-bar appearance.",
        "NavigationSplitView used for desktop/pad for a two-column experience."]),
    ("Authentication Screens", [
        "AuthPage: tabbed switcher for Sign In / Sign Up with animated transitions.",
        "SignUpView: animated form fields and legal links; reuses component primitives."]),
    ("Theme & Design System", [
        "AppTheme + AppStyle: centralize colors, semantic tokens, and view modifiers.",
        "Reusable components (AnimatedButton, AnimatedFormField) deliver consistent UI."]),
    ("ViewModels (State Layer)", [
        "AuthViewModel, TransactionViewModel, NotificationCenterViewModel manage reactive state.",
        "Views subscribe to @Published properties; logic stays separate from UI code."]),
    ("Services & Integrations", [
        "NotificationService, FirebaseAuthManager, FirestoreService, EmailService: encapsulate external APIs.",
        "Services keep side-effects out of ViewModels and Views for better testability."]),
    ("Localization & Models", [
        "LanguageManager: single source of truth for user-facing strings and localization.",
        "Models (AppUser, Transaction, AppNotification) are lightweight data contracts used by ViewModels."]),
    ("Runtime Flow", [
        "App launches -> FinTrackApp wires global state -> ContentView shows auth or root -> views bind to ViewModels -> ViewModels call Services -> Services persist/call backends."]),
    ("Key Talking Points", [
        "Single source of truth: global @StateObject creation in app entry.",
        "Separation of concerns: Views, ViewModels, Services, Theme.",
        "Adaptive UX: clean split between sidebar and tabs for different devices.",
        "Localization & theming make UI and copy iteratable without code changes."]),
    ("Closing / Next Steps", [
        "The structure supports incremental changes: swap services, adjust theme, or extend ViewModels.",
        "I can produce a Version 2 deck with mockups and deep-dive slides on any area you choose."]),
]


def draw_slide(c, title, bullets):
    # Colored header bar
    c.setFillColor(ACCENT_COLOR)
    c.rect(0, PAGE_HEIGHT - 0.9 * inch, PAGE_WIDTH, 0.9 * inch, stroke=0, fill=1)

    # Title
    c.setFillColor(colors.white)
    c.setFont("Helvetica-Bold", TITLE_FONT_SIZE)
    title_x = MARGIN
    title_y = PAGE_HEIGHT - 0.42 * inch
    c.drawString(title_x, title_y, title)

    # Body bullets
    c.setFillColor(colors.black)
    c.setFont("Helvetica", BULLET_FONT_SIZE)
    y = PAGE_HEIGHT - 1.4 * inch

    for b in bullets:
        wrapped = textwrap.wrap(b, width=90)
        # Draw first line with bullet
        if wrapped:
            c.drawString(MARGIN + 12, y, u"• " + wrapped[0])
            y -= LINE_HEIGHT
            for line in wrapped[1:]:
                c.drawString(MARGIN + 36, y, line)
                y -= LINE_HEIGHT
        else:
            c.drawString(MARGIN + 12, y, u"• ")
            y -= LINE_HEIGHT

        # Add spacing between bullets
        y -= LINE_HEIGHT * 0.2
        # If we run out of space, stop adding bullets to keep slide readable
        if y < MARGIN + 1.0 * inch:
            break

    # leave page completion to caller so slide numbers can be added consistently
    return


def main():
    c = canvas.Canvas(OUTPUT, pagesize=landscape(letter))
    total = len(slides)
    for idx, (title, bullets) in enumerate(slides, start=1):
        draw_slide(c, title, bullets)
        # Footer / Slide number
        footer_text = f"FinTrack — Architecture & Design Overview    Slide {idx} of {total}"
        c.setFont("Helvetica", 10)
        c.setFillColor(colors.grey)
        c.drawRightString(PAGE_WIDTH - MARGIN, MARGIN * 0.6, footer_text)
        c.showPage()
    c.save()
    print(f"PDF written to: {OUTPUT}")

if __name__ == "__main__":
    main()
