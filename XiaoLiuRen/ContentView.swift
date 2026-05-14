import SwiftUI

struct RootView: View {
    var body: some View {
        TabView {
            DivinationView()
                .tabItem { Label("测", systemImage: "sparkles") }

            LearnView()
                .tabItem { Label("识", systemImage: "book.pages") }

            JournalView()
                .tabItem { Label("记", systemImage: "clock.arrow.circlepath") }
        }
        .tint(Theme.cinnabar)
    }
}

private struct DivinationView: View {
    @EnvironmentObject private var journal: ReadingJournal

    @State private var question = ""
    @State private var focus: ReadingFocus = .overview
    @State private var mode: ReadingMode = .date
    @State private var selectedDate = Date()
    @State private var numbers = [3, 7, 11]
    @State private var reading: DivinationReading?
    @State private var showAdvanced = false
    @State private var isCasting = false

    private let engine = ReadingEngine()

    var body: some View {
        NavigationStack {
            ZStack {
                Theme.background.ignoresSafeArea()

                ScrollView {
                    VStack(alignment: .leading, spacing: 18) {
                        header
                        questionCard
                        inputCard
                        castButton

                        if let reading {
                            ResultCard(reading: reading, showAdvanced: $showAdvanced) {
                                journal.save(reading)
                            }
                            .transition(.scale(scale: 0.96).combined(with: .opacity))
                        }
                    }
                    .padding(20)
                    .padding(.bottom, 24)
                }
            }
            .navigationTitle("小六壬")
            .toolbarTitleDisplayMode(.inline)
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                VStack(alignment: .leading, spacing: 6) {
                    Text("问一件眼前事")
                        .font(.largeTitle.weight(.semibold))
                    Text("先定问题，再起一课。结果给懂行的人留卦名，也给新手留白话解释。")
                        .font(.callout)
                        .foregroundStyle(.secondary)
                }

                Spacer()

                FingerCastGlyph(isAnimating: isCasting)
                    .frame(width: 76, height: 76)
                    .accessibilityHidden(true)
            }
        }
    }

    private var questionCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("问题")
                .font(.headline)
            TextField("例如：这次面试会顺利吗？", text: $question, axis: .vertical)
                .lineLimit(2...4)
                .textFieldStyle(.plain)
                .padding(14)
                .background(.white.opacity(0.78), in: RoundedRectangle(cornerRadius: 8))

            Picker("关注", selection: $focus) {
                ForEach(ReadingFocus.allCases) { focus in
                    Text(focus.rawValue).tag(focus)
                }
            }
            .pickerStyle(.segmented)
        }
        .panelStyle()
    }

    private var inputCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            Picker("算法", selection: $mode) {
                ForEach(ReadingMode.allCases) { mode in
                    Text(mode.rawValue).tag(mode)
                }
            }
            .pickerStyle(.segmented)

            if mode == .date {
                DatePicker("起课时间", selection: $selectedDate, displayedComponents: [.date, .hourAndMinute])
                    .datePickerStyle(.compact)
            } else {
                VStack(spacing: 10) {
                    ForEach(0..<3, id: \.self) { index in
                        Stepper(value: $numbers[index], in: 1...99) {
                            HStack {
                                Text("灵数 \(index + 1)")
                                Spacer()
                                Text("\(numbers[index])")
                                    .font(.system(.body, design: .rounded).weight(.semibold))
                                    .foregroundStyle(Theme.cinnabar)
                            }
                        }
                    }
                }
            }
        }
        .panelStyle()
        .animation(.snappy, value: mode)
    }

    private var castButton: some View {
        Button {
            cast()
        } label: {
            HStack {
                Image(systemName: "sparkle.magnifyingglass")
                Text("测")
                    .font(.title3.weight(.semibold))
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
        }
        .buttonStyle(.plain)
        .foregroundStyle(.white)
        .background(Theme.cinnabar, in: RoundedRectangle(cornerRadius: 8))
        .shadow(color: Theme.cinnabar.opacity(0.25), radius: 18, y: 10)
    }

    private func cast() {
        isCasting = true

        let next: DivinationReading
        if mode == .date {
            next = engine.dateReading(question: question, focus: focus, date: selectedDate)
        } else {
            next = engine.randomReading(question: question, focus: focus, numbers: numbers)
        }

        withAnimation(.snappy.delay(0.18)) {
            reading = next
            showAdvanced = false
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.7) {
            isCasting = false
        }
    }
}

private struct ResultCard: View {
    let reading: DivinationReading
    @Binding var showAdvanced: Bool
    var onSave: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(alignment: .firstTextBaseline) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(reading.palace.name)
                        .font(.system(size: 42, weight: .semibold, design: .serif))
                    Text("\(reading.palace.tone) · \(reading.focus.rawValue) · \(reading.mode.rawValue)")
                        .font(.subheadline.weight(.medium))
                        .foregroundStyle(Theme.cinnabar)
                }
                Spacer()
                Text(reading.inputLabel)
                    .font(.caption.weight(.medium))
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .background(Theme.gold.opacity(0.18), in: Capsule())
            }

            Text(reading.palace.advice(for: reading.focus))
                .font(.title3.weight(.medium))
                .lineSpacing(4)

            Text(reading.palace.summary)
                .font(.body)
                .foregroundStyle(.secondary)
                .lineSpacing(3)

            Toggle("基础卦文", isOn: $showAdvanced)
                .toggleStyle(.switch)

            if showAdvanced {
                Text(reading.palace.poem)
                    .font(.callout)
                    .foregroundStyle(.secondary)
                    .padding(14)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(.white.opacity(0.62), in: RoundedRectangle(cornerRadius: 8))
            }

            Button(action: onSave) {
                Label("记下这一课", systemImage: "bookmark")
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
            }
            .buttonStyle(.plain)
            .foregroundStyle(Theme.ink)
            .background(Theme.gold.opacity(0.24), in: RoundedRectangle(cornerRadius: 8))
        }
        .panelStyle(accented: true)
    }
}

private struct LearnView: View {
    private let palaces = Palace.allCases

    var body: some View {
        NavigationStack {
            ZStack {
                Theme.background.ignoresSafeArea()
                ScrollView {
                    VStack(alignment: .leading, spacing: 16) {
                        Text("六宫速览")
                            .font(.largeTitle.weight(.semibold))
                        Text("小六壬把眼前事落到六个状态。可以把它当作一套提问工具：先看趋势，再决定下一步怎么做。")
                            .foregroundStyle(.secondary)

                        ForEach(palaces) { palace in
                            VStack(alignment: .leading, spacing: 8) {
                                Text(palace.name)
                                    .font(.title2.weight(.semibold))
                                Text(palace.summary)
                                    .foregroundStyle(.secondary)
                                Text(palace.poem)
                                    .font(.caption)
                                    .foregroundStyle(Theme.cinnabar)
                            }
                            .panelStyle()
                        }
                    }
                    .padding(20)
                }
            }
            .navigationTitle("识")
            .toolbarTitleDisplayMode(.inline)
        }
    }
}

private struct JournalView: View {
    @EnvironmentObject private var journal: ReadingJournal

    var body: some View {
        NavigationStack {
            ZStack {
                Theme.background.ignoresSafeArea()

                if journal.readings.isEmpty {
                    ContentUnavailableView("还没有记录", systemImage: "bookmark", description: Text("测完后点“记下这一课”，这里会保存你的问题和结果。"))
                } else {
                    List {
                        ForEach(journal.readings) { reading in
                            VStack(alignment: .leading, spacing: 8) {
                                HStack {
                                    Text(reading.palace.name)
                                        .font(.title3.weight(.semibold))
                                    Spacer()
                                    Text(reading.createdAt, style: .date)
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }
                                Text(reading.question.isEmpty ? "未写问题" : reading.question)
                                    .foregroundStyle(.primary)
                                Text(reading.palace.advice(for: reading.focus))
                                    .font(.callout)
                                    .foregroundStyle(.secondary)
                            }
                            .padding(.vertical, 6)
                        }
                        .onDelete(perform: journal.delete)
                    }
                    .scrollContentBackground(.hidden)
                }
            }
            .navigationTitle("记")
            .toolbarTitleDisplayMode(.inline)
        }
    }
}

private struct FingerCastGlyph: View {
    let isAnimating: Bool

    var body: some View {
        ZStack {
            Circle()
                .fill(Theme.gold.opacity(0.24))
            Image(systemName: "hand.point.up.left.fill")
                .font(.system(size: 36))
                .foregroundStyle(Theme.cinnabar)
                .rotationEffect(.degrees(isAnimating ? -12 : 8))
                .scaleEffect(isAnimating ? 1.08 : 1)
                .animation(.easeInOut(duration: 0.22).repeatCount(isAnimating ? 5 : 1, autoreverses: true), value: isAnimating)
        }
    }
}

private enum Theme {
    static let background = Color(red: 0.98, green: 0.95, blue: 0.88)
    static let panel = Color(red: 1.0, green: 0.98, blue: 0.91)
    static let ink = Color(red: 0.16, green: 0.11, blue: 0.08)
    static let cinnabar = Color(red: 0.71, green: 0.17, blue: 0.12)
    static let gold = Color(red: 0.86, green: 0.62, blue: 0.24)
}

private extension View {
    func panelStyle(accented: Bool = false) -> some View {
        self
            .padding(16)
            .background(accented ? Theme.panel : .white.opacity(0.7), in: RoundedRectangle(cornerRadius: 8))
            .overlay {
                RoundedRectangle(cornerRadius: 8)
                    .stroke(accented ? Theme.gold.opacity(0.5) : .black.opacity(0.06), lineWidth: 1)
            }
    }
}

struct RootView_Previews: PreviewProvider {
    static var previews: some View {
        RootView()
            .environmentObject(ReadingJournal())
    }
}
