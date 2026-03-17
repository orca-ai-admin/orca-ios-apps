// PomodoroSession.swift — PomodoroFlow
import Foundation
import SwiftData

enum SessionType: String, Codable, CaseIterable {
    case work       = "work"
    case shortBreak = "shortBreak"
    case longBreak  = "longBreak"

    var displayName: String {
        switch self {
        case .work:       return "Focus"
        case .shortBreak: return "Short Break"
        case .longBreak:  return "Long Break"
        }
    }

    var emoji: String {
        switch self {
        case .work:       return "🔥"
        case .shortBreak: return "☕️"
        case .longBreak:  return "🌿"
        }
    }
}

@Model
final class PomodoroSession {
    var id: UUID
    /// Optional task/project label
    var taskLabel: String
    var date: Date
    var durationMinutes: Int
    var sessionTypeRaw: String
    var completed: Bool
    /// Was the session interrupted before completion?
    var interrupted: Bool

    var sessionType: SessionType {
        get { SessionType(rawValue: sessionTypeRaw) ?? .work }
        set { sessionTypeRaw = newValue.rawValue }
    }

    init(
        id: UUID = UUID(),
        taskLabel: String = "",
        date: Date = Date(),
        durationMinutes: Int = 25,
        sessionType: SessionType = .work,
        completed: Bool = false,
        interrupted: Bool = false
    ) {
        self.id             = id
        self.taskLabel      = taskLabel
        self.date           = date
        self.durationMinutes = durationMinutes
        self.sessionTypeRaw = sessionType.rawValue
        self.completed      = completed
        self.interrupted    = interrupted
    }
}
