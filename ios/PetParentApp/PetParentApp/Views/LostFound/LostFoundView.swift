import SwiftUI
import MapKit

struct LostFoundView: View {
    @State private var selectedView: ViewType = .list
    @State private var showingCreatePost = false
    @State private var postType: PostType = .lost
    @State private var selectedFilter: FilterType = .all

    enum ViewType {
        case list
        case map
    }

    enum PostType {
        case lost
        case found
    }

    enum FilterType: String, CaseIterable {
        case all = "All"
        case lost = "Lost"
        case found = "Found"
        case dogs = "Dogs"
        case cats = "Cats"
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // View Toggle
                Picker("View", selection: $selectedView) {
                    Label("List", systemImage: "list.bullet").tag(ViewType.list)
                    Label("Map", systemImage: "map").tag(ViewType.map)
                }
                .pickerStyle(.segmented)
                .padding()

                // Filter
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: Theme.Spacing.sm) {
                        ForEach(FilterType.allCases, id: \.self) { filter in
                            FilterChip(
                                title: filter.rawValue,
                                isSelected: selectedFilter == filter
                            ) {
                                selectedFilter = filter
                            }
                        }
                    }
                    .padding(.horizontal)
                }

                // Content
                if selectedView == .list {
                    postsListView
                } else {
                    postsMapView
                }
            }
            .navigationTitle("Lost & Found")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Menu {
                        Button {
                            postType = .lost
                            showingCreatePost = true
                        } label: {
                            Label("Report Lost Pet", systemImage: "exclamationmark.triangle")
                        }

                        Button {
                            postType = .found
                            showingCreatePost = true
                        } label: {
                            Label("Report Found Pet", systemImage: "checkmark.circle")
                        }
                    } label: {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $showingCreatePost) {
                if postType == .lost {
                    CreateLostPostView()
                } else {
                    CreateFoundPostView()
                }
            }
        }
    }

    private var postsListView: some View {
        ScrollView {
            VStack(spacing: Theme.Spacing.md) {
                // Empty state
                if true { // Replace with actual data check
                    VStack(spacing: Theme.Spacing.lg) {
                        Spacer()

                        Image(systemName: "magnifyingglass")
                            .font(.system(size: 64))
                            .foregroundColor(.secondary)

                        Text("No posts nearby")
                            .font(Theme.Typography.title2)
                            .fontWeight(.semibold)

                        Text("We'll notify you when a lost or found pet is reported in your area")
                            .font(Theme.Typography.body)
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, Theme.Spacing.xl)

                        Spacer()
                    }
                    .frame(maxWidth: .infinity)
                    .frame(height: 400)
                }
            }
            .padding()
        }
    }

    private var postsMapView: some View {
        Map {
            // Map annotations would go here
        }
        .overlay(alignment: .bottom) {
            // Map legend
            HStack {
                Label("Lost", systemImage: "exclamationmark.triangle.fill")
                    .foregroundColor(.red)
                Spacer()
                Label("Found", systemImage: "checkmark.circle.fill")
                    .foregroundColor(.green)
            }
            .font(Theme.Typography.caption)
            .padding()
            .background(.ultraThinMaterial)
            .cornerRadius(Theme.CornerRadius.medium)
            .padding()
        }
    }
}

struct FilterChip: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(Theme.Typography.callout)
                .padding(.horizontal, Theme.Spacing.md)
                .padding(.vertical, Theme.Spacing.xs)
                .background(isSelected ? Theme.Colors.primary : Color(UIColor.secondarySystemBackground))
                .foregroundColor(isSelected ? .white : .primary)
                .cornerRadius(Theme.CornerRadius.medium)
        }
    }
}

#Preview {
    LostFoundView()
}
