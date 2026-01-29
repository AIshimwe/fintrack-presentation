//
//  AdaptivePageContainer.swift
//  FinTrack
//
//  Keeps content centered with a max width on large screens.
//

import SwiftUI

struct AdaptivePageContainer<Content: View>: View {
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    let maxWidth: CGFloat
    let content: Content

    init(maxWidth: CGFloat = 900, @ViewBuilder content: () -> Content) {
        self.maxWidth = maxWidth
        self.content = content()
    }

    var body: some View {
        if shouldConstrain {
            HStack {
                Spacer(minLength: 0)
                VStack(alignment: .leading, spacing: 0) {
                    content
                }
                .frame(maxWidth: maxWidth, alignment: .top)
                Spacer(minLength: 0)
            }
            .padding(.horizontal, 24)
        } else {
            content
        }
    }

    private var shouldConstrain: Bool {
        #if targetEnvironment(macCatalyst)
        return true
        #else
        return horizontalSizeClass == .regular
        #endif
    }
}
