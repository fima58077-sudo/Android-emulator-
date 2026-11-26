import Foundation

/// Integration point for a real iOS-compatible emulator engine.
/// Deliberately not implemented in this starter project.
protocol EmulatorEngine {
    func start(isoURL: URL, useJIT: Bool) async throws
}

enum EmulatorEngineError: LocalizedError {
    case notIntegrated
    var errorDescription: String? { "Эмуляторное ядро ещё не интегрировано." }
}

struct PlaceholderEmulatorEngine: EmulatorEngine {
    func start(isoURL: URL, useJIT: Bool) async throws {
        throw EmulatorEngineError.notIntegrated
    }
}
