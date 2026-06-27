import Foundation

@MainActor
final class SaveService {
    private let fileName = "pulse_match_profile.json"
    private let queue = DispatchQueue(label: "pulse.save", qos: .utility)

    private var fileURL: URL {
        let directory = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first
            ?? FileManager.default.temporaryDirectory
        if !FileManager.default.fileExists(atPath: directory.path) {
            try? FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        }
        return directory.appendingPathComponent(fileName)
    }

    func load() -> PlayerProfile {
        guard let data = try? Data(contentsOf: fileURL) else {
            return PlayerProfile()
        }
        let decoder = JSONDecoder()
        guard let profile = try? decoder.decode(PlayerProfile.self, from: data) else {
            return PlayerProfile()
        }
        return profile
    }

    func save(_ profile: PlayerProfile) {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.withoutEscapingSlashes]
        guard let data = try? encoder.encode(profile) else { return }
        let url = fileURL
        queue.async {
            let temp = url.appendingPathExtension("tmp")
            do {
                try data.write(to: temp, options: .atomic)
                if FileManager.default.fileExists(atPath: url.path) {
                    _ = try? FileManager.default.replaceItemAt(url, withItemAt: temp)
                } else {
                    try FileManager.default.moveItem(at: temp, to: url)
                }
            } catch {
                try? data.write(to: url, options: .atomic)
            }
        }
    }
}
