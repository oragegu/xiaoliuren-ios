import Foundation

enum ReadingMode: String, CaseIterable, Identifiable, Codable {
    case date = "时辰"
    case random = "灵数"

    var id: String { rawValue }
}

enum ReadingFocus: String, CaseIterable, Identifiable, Codable {
    case overview = "总览"
    case love = "感情"
    case career = "事业"
    case study = "学业"
    case health = "身心"

    var id: String { rawValue }
}

enum Palace: Int, CaseIterable, Identifiable, Codable {
    case daAn
    case liuLian
    case suXi
    case chiKou
    case xiaoJi
    case kongWang

    var id: Int { rawValue }

    var name: String {
        switch self {
        case .daAn: "大安"
        case .liuLian: "留连"
        case .suXi: "速喜"
        case .chiKou: "赤口"
        case .xiaoJi: "小吉"
        case .kongWang: "空亡"
        }
    }

    var tone: String {
        switch self {
        case .daAn: "稳"
        case .liuLian: "缓"
        case .suXi: "快"
        case .chiKou: "冲"
        case .xiaoJi: "顺"
        case .kongWang: "虚"
        }
    }

    var poem: String {
        switch self {
        case .daAn: "身不动时，五行属木。青龙临位，凡事平安。"
        case .liuLian: "人未归时，五行属水。玄武临位，凡事迟缓。"
        case .suXi: "人便至时，五行属火。朱雀临位，喜事将近。"
        case .chiKou: "官事凶时，五行属金。白虎临位，口舌宜防。"
        case .xiaoJi: "人来喜时，五行属水。六合临位，小事可成。"
        case .kongWang: "音信稀时，五行属土。勾陈临位，事多落空。"
        }
    }

    var summary: String {
        switch self {
        case .daAn: "局面稳定，不必急着推动。先把边界和节奏定住，事情会更容易落地。"
        case .liuLian: "事情还在缠绕期，信息慢、反馈慢。适合复盘和等待，不适合硬冲。"
        case .suXi: "有快速回音或转机，适合主动发起、确认消息，也适合把心意说清楚。"
        case .chiKou: "容易有误会、争执或判断偏激。少说重话，先核实，再行动。"
        case .xiaoJi: "小范围顺利，有人帮忙，适合做轻量推进，别一口气押太大。"
        case .kongWang: "这件事目前像雾里看花，承诺和期待都要打折。先收信息，别急着下注。"
        }
    }

    func advice(for focus: ReadingFocus) -> String {
        switch (self, focus) {
        case (.daAn, .love): "关系里先求安心，不必用试探换确定感。"
        case (.daAn, .career): "维持现有节奏，把流程、合同、排期确认清楚。"
        case (.daAn, .study): "适合稳扎稳打，今天的重点是复习和补漏。"
        case (.daAn, .health): "作息和饮食会比猛然改变更有用。"
        case (.liuLian, .love): "对方或你都还没想清楚，给一点空间，别逼问答案。"
        case (.liuLian, .career): "项目卡在沟通或审批，催之前先补齐材料。"
        case (.liuLian, .study): "理解慢一点不是坏事，换一种材料再读。"
        case (.liuLian, .health): "留意拖延的小毛病，别把不舒服一直往后放。"
        case (.suXi, .love): "适合约见、表态、破冰，回应会比预期来得快。"
        case (.suXi, .career): "抓住窗口期，今天适合发消息、投递、争取机会。"
        case (.suXi, .study): "灵感和效率都在，先攻最想逃避的那一块。"
        case (.suXi, .health): "适合开始轻运动，但别因为兴奋过量。"
        case (.chiKou, .love): "别在情绪最高点做结论，尤其别翻旧账。"
        case (.chiKou, .career): "会议、协作和谈判要留痕，措辞越清楚越好。"
        case (.chiKou, .study): "容易烦躁分心，先做短题和可验证的任务。"
        case (.chiKou, .health): "注意上火、磕碰和压力型不适。"
        case (.xiaoJi, .love): "小小的善意会有回声，适合温柔推进。"
        case (.xiaoJi, .career): "有人愿意帮你，但目标要具体，别让对方猜。"
        case (.xiaoJi, .study): "适合请教、组队、做阶段性总结。"
        case (.xiaoJi, .health): "状态会慢慢回升，做一点能坚持的小调整。"
        case (.kongWang, .love): "先别把沉默解读成答案，事实还不够。"
        case (.kongWang, .career): "谨慎对待口头承诺，重要事项等落到文字。"
        case (.kongWang, .study): "方向感暂时弱，先整理资料和问题清单。"
        case (.kongWang, .health): "不确定的症状别靠猜，必要时找专业意见。"
        default:
            summary
        }
    }
}

struct DivinationReading: Identifiable, Codable, Equatable {
    var id = UUID()
    var question: String
    var mode: ReadingMode
    var focus: ReadingFocus
    var palace: Palace
    var createdAt: Date
    var inputs: [Int]

    var inputLabel: String {
        inputs.map(String.init).joined(separator: " · ")
    }
}

struct ReadingEngine {
    private let calendar = Calendar(identifier: .chinese)

    func dateReading(question: String, focus: ReadingFocus, date: Date) -> DivinationReading {
        let components = calendar.dateComponents([.month, .day, .hour], from: date)
        let month = components.month ?? 1
        let day = components.day ?? 1
        let hour = earthlyHourIndex(for: date)
        return makeReading(question: question, mode: .date, focus: focus, inputs: [month, day, hour])
    }

    func randomReading(question: String, focus: ReadingFocus, numbers: [Int]) -> DivinationReading {
        makeReading(question: question, mode: .random, focus: focus, inputs: numbers.map { max(1, $0) })
    }

    private func makeReading(question: String, mode: ReadingMode, focus: ReadingFocus, inputs: [Int]) -> DivinationReading {
        let index = inputs.reduce(0) { partial, next in
            partial + max(1, next) - 1
        } % Palace.allCases.count

        return DivinationReading(
            question: question.trimmingCharacters(in: .whitespacesAndNewlines),
            mode: mode,
            focus: focus,
            palace: Palace(rawValue: index) ?? .daAn,
            createdAt: Date(),
            inputs: inputs
        )
    }

    private func earthlyHourIndex(for date: Date) -> Int {
        let hour = Calendar.current.component(.hour, from: date)
        if hour == 23 { return 1 }
        return (hour + 1) / 2 + 1
    }
}
