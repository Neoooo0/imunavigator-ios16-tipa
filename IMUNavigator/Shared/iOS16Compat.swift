import SwiftUI
import Combine
import CoreLocation

// MARK: - ContentUnavailableView backport (iOS 17 -> iOS 16.1)

/// Local definition shadows SwiftUI's iOS 17+ type so every existing call site
/// compiles against the iOS 16.1 deployment target without @availability guards.
struct ContentUnavailableView<Actions: View>: View {
    private let label: AnyView
    private let description: Text?
    private let actions: Actions

    init(_ titleKey: LocalizedStringKey, systemImage: String, description: Text? = nil) where Actions == EmptyView {
        self.label = AnyView(
            VStack(spacing: 10) {
                Image(systemName: systemImage).font(.system(size: 38)).foregroundStyle(Color.rayMuted)
                Text(titleKey).font(.headline)
            }
        )
        self.description = description
        self.actions = EmptyView()
    }

    init(@ViewBuilder label: () -> some View,
         @ViewBuilder actions: () -> Actions) {
        self.label = AnyView(label())
        self.description = nil
        self.actions = actions()
    }

    static func search(text: String) -> ContentUnavailableView<EmptyView> {
        ContentUnavailableView<EmptyView>("没有结果", systemImage: "magnifyingglass", description: Text(text))
    }

    var body: some View {
        VStack(spacing: 10) {
            label
            if let description {
                description.font(.subheadline).foregroundStyle(Color.rayMuted)
            }
            actions
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .multilineTextAlignment(.center)
    }
}

// MARK: - onChange(of:initial:) backport (iOS 17 -> iOS 16.1)

extension View {
    /// iOS 16 compatible replacement for `.onChange(of:initial:perform:)`.
    func onChange16<V: Equatable>(of value: V, initial: Bool = false, perform: @escaping (V) -> Void) -> some View {
        self.onChange(of: value, perform: perform)
            .onAppear { if initial { perform(value) } }
    }
}

// MARK: - CLBackgroundActivitySession backport (iOS 17 -> iOS 16.1)

protocol CompatBackgroundActivitySession {
    func invalidate()
}

@available(iOS 17.0, *)
extension CLBackgroundActivitySession: CompatBackgroundActivitySession {}

@available(iOS 17.0, *)
func makeBackgroundActivitySession() -> CompatBackgroundActivitySession {
    CLBackgroundActivitySession()
}
