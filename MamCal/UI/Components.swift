import SwiftUI

enum Theme {
    static let green = Color(red: 0.12, green: 0.65, blue: 0.40)
    static let mint = Color(red: 0.69, green: 0.95, blue: 0.76)
    static let background = Color(UIColor.systemGroupedBackground)
    static let card = Color(UIColor.secondarySystemGroupedBackground)
    static let amber = Color(red: 0.87, green: 0.57, blue: 0.16)
}

struct Card<Content: View>: View {
    let content: Content
    init(@ViewBuilder content: () -> Content) { self.content = content() }
    var body: some View {
        content.padding(20).frame(maxWidth: .infinity, alignment: .leading)
            .background(Theme.card).clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
    }
}

struct SectionTitle: View {
    let title: String
    var subtitle: String? = nil
    var body: some View {
        VStack(alignment: .leading, spacing: 5) {
            Text(title).font(.system(.title2, design: .rounded).bold())
            if let subtitle = subtitle { Text(subtitle).font(.subheadline).foregroundColor(.secondary) }
        }.frame(maxWidth: .infinity, alignment: .leading)
    }
}

struct PrimaryButton: View {
    let title: String
    var symbol: String = "plus"
    let action: () -> Void
    var body: some View {
        Button(action: action) {
            Label(title, systemImage: symbol).font(.headline)
                .frame(maxWidth: .infinity).padding(.vertical, 16)
                .background(Theme.green).foregroundColor(.white)
                .clipShape(RoundedRectangle(cornerRadius: 18))
        }.buttonStyle(.plain)
    }
}

struct EnergyCard: View {
    let total: Nutrients
    let goal: MonthGoal
    var body: some View {
        HStack(spacing: 18) {
            ZStack {
                Circle().stroke(Color.white.opacity(0.2), lineWidth: 9)
                Circle().trim(from: 0, to: min(total.calories / max(goal.daily.calories, 1), 1))
                    .stroke(Theme.mint, style: StrokeStyle(lineWidth: 9, lineCap: .round))
                    .rotationEffect(.degrees(-90))
                Image(systemName: "leaf.fill").font(.system(size: 30)).foregroundColor(Theme.mint)
            }.frame(width: 86, height: 86).accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 5) {
                Text("NĂNG LƯỢNG ĐÃ NẠP").font(.caption.weight(.semibold)).foregroundColor(.white.opacity(0.7))
                HStack(alignment: .firstTextBaseline, spacing: 5) {
                    Text(total.calories.whole).font(.system(size: 34, weight: .bold, design: .rounded)).minimumScaleFactor(0.6)
                    Text("kcal").font(.subheadline).foregroundColor(Theme.mint)
                }
                Text("Mục tiêu \(goal.daily.calories.whole) kcal")
                    .font(.caption).foregroundColor(.white.opacity(0.8))
                Text(goal.reached(total.calories) ? "✓ Đã đạt mục tiêu" : "Còn \(max(goal.daily.calories - total.calories, 0).whole) kcal")
                    .font(.caption.weight(.medium)).foregroundColor(Theme.mint)
            }
            Spacer(minLength: 0)
        }.padding(22).frame(maxWidth: .infinity, alignment: .leading)
            .background(LinearGradient(colors: [Color(red: 0.07, green: 0.32, blue: 0.24), Color(red: 0.10, green: 0.43, blue: 0.30)], startPoint: .topLeading, endPoint: .bottomTrailing))
            .foregroundColor(.white).clipShape(RoundedRectangle(cornerRadius: 26))
    }
}

struct MacroGrid: View {
    let total: Nutrients
    let goal: Nutrients
    var body: some View {
        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
            macro("Tinh bột", total.carbs, goal.carbs, "g", .orange)
            macro("Đạm · Protein", total.protein, goal.protein, "g", Theme.green)
            macro("Chất béo", total.fat, goal.fat, "g", .purple)
            macro("Chất xơ", total.fiber, goal.fiber, "g", .teal)
        }
    }
    private func macro(_ name: String, _ value: Double, _ target: Double, _ unit: String, _ color: Color) -> some View {
        VStack(alignment: .leading, spacing: 9) {
            HStack { Circle().fill(color).frame(width: 7, height: 7); Text(name).font(.caption).foregroundColor(.secondary) }
            Text("\(value.whole)").font(.system(.title2, design: .rounded).bold()) + Text(" / \(target.whole) \(unit)").font(.caption).foregroundColor(.secondary)
            ProgressView(value: min(value / max(target, 1), 1)).tint(color)
        }.padding(15).frame(maxWidth: .infinity, alignment: .leading)
            .background(Theme.card).clipShape(RoundedRectangle(cornerRadius: 19))
    }
}

struct EmptyMessage: View {
    let symbol: String
    let title: String
    let detail: String
    var body: some View {
        VStack(spacing: 10) {
            Image(systemName: symbol).font(.system(size: 30)).foregroundColor(Theme.green).padding(8)
            Text(title).font(.headline)
            Text(detail).font(.subheadline).foregroundColor(.secondary).multilineTextAlignment(.center)
        }.frame(maxWidth: .infinity).padding(.vertical, 20)
    }
}

struct DecimalRow: View {
    let title: String
    @Binding var text: String
    var unit = "g"
    var body: some View {
        HStack {
            Text(title)
            Spacer()
            TextField("0", text: $text).keyboardType(.decimalPad).multilineTextAlignment(.trailing).frame(maxWidth: 110)
                .accessibilityLabel(title)
            Text(unit).foregroundColor(.secondary).frame(minWidth: 28, alignment: .trailing)
        }
    }
}

extension View {
    func keyboardDoneButton() -> some View {
        toolbar {
            ToolbarItemGroup(placement: .keyboard) {
                Spacer()
                Button("Xong") {
                    UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
                }
            }
        }
    }
}
