import Foundation

protocol StorageServiceProtocol {
    func uploadFormVideo(userId: String, videoData: Data) async throws -> String
    func getVideoURL(path: String) async throws -> URL
}

final class StorageService: StorageServiceProtocol {
    static let shared = StorageService()

    private init() {}

    func uploadFormVideo(userId: String, videoData: Data) async throws -> String {
        // TODO: Implement video upload to Supabase Storage
        // The path format should be: {userId}/{timestamp}.mp4
        let timestamp = Int(Date().timeIntervalSince1970)
        let path = "\(userId)/\(timestamp).mp4"

        // In production, use Supabase Storage SDK:
        // await supabase.storage.from("form-videos").upload(path, videoData)

        // For now, return mock path
        return path
    }

    func getVideoURL(path: String) async throws -> URL {
        // TODO: Get signed URL from Supabase Storage
        // In production:
        // let signedURL = await supabase.storage.from("form-videos").createSignedUrl(path, expiresIn: 3600)

        // For now, return mock URL
        guard let url = URL(string: "https://example.com/\(path)") else {
            throw StorageError.invalidPath
        }
        return url
    }
}

enum StorageError: LocalizedError {
    case invalidPath
    case uploadFailed

    var errorDescription: String? {
        switch self {
        case .invalidPath:
            return "Invalid storage path"
        case .uploadFailed:
            return "Failed to upload file"
        }
    }
}
