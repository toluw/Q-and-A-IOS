//
//  InitiateReportResponse.swift
//  Q and A
//
//  Created by GIGL-PC on 20/12/2026.
//

import Foundation

struct InitiateReportResponse: Codable, Equatable {
    let status: Bool
    let message: String
    let data: InitiateReportData?
}

struct InitiateReportData: Codable, Equatable {
    let alreadyReported: Bool
    let report: ReportRecord?
    let reportContent: [ReportOption]

    enum CodingKeys: String, CodingKey {
        case alreadyReported = "already_reported"
        case report
        case reportContent = "report_content"
    }

    init(
        alreadyReported: Bool,
        report: ReportRecord?,
        reportContent: [ReportOption]
    ) {
        self.alreadyReported = alreadyReported
        self.report = report
        self.reportContent = reportContent
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.alreadyReported = try container.decode(Bool.self, forKey: .alreadyReported)
        self.report = try container.decodeIfPresent(ReportRecord.self, forKey: .report)
        self.reportContent = try container.decodeIfPresent([ReportOption].self, forKey: .reportContent) ?? []
    }
}

struct ReportOption: Codable, Equatable, Identifiable, Hashable {
    let id: Int
    let content: String

    enum CodingKeys: String, CodingKey {
        case id
        case content
    }

    init(id: Int, content: String) {
        self.id = id
        self.content = content
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.id = try container.decodeFlexibleInt(forKey: .id)
        self.content = try container.decode(String.self, forKey: .content)
    }

    static let previewList: [ReportOption] = [
        ReportOption(id: 1, content: "Spam"),
        ReportOption(id: 2, content: "Hate, Abuse, or Harassment"),
        ReportOption(id: 3, content: "Child Safety"),
        ReportOption(id: 4, content: "Violent speech"),
        ReportOption(id: 5, content: "Illegal and Regulated Behaviours"),
        ReportOption(id: 6, content: "Impersonation"),
        ReportOption(id: 7, content: "Private or Non-Consensual Content"),
        ReportOption(id: 8, content: "Suicide or Self-Harm"),
        ReportOption(id: 9, content: "Terrorism or Violent Extremism"),
        ReportOption(id: 10, content: "Civic Integrity")
    ]
}

struct ReportRecord: Codable, Equatable, Identifiable {
    let id: Int
    let email: String
    let content: String
    let postId: Int?
    let commentId: Int?
    let replyId: Int?
    let status: String
    let createdAt: String
    let updatedAt: String?

    enum CodingKeys: String, CodingKey {
        case id
        case email
        case content
        case postId = "post_id"
        case commentId = "comment_id"
        case replyId = "reply_id"
        case status
        case createdAt = "created_at"
        case updatedAt = "updated_at"
    }

    init(
        id: Int,
        email: String,
        content: String,
        postId: Int?,
        commentId: Int?,
        replyId: Int?,
        status: String,
        createdAt: String,
        updatedAt: String?
    ) {
        self.id = id
        self.email = email
        self.content = content
        self.postId = postId
        self.commentId = commentId
        self.replyId = replyId
        self.status = status
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.id = try container.decodeFlexibleInt(forKey: .id)
        self.email = try container.decode(String.self, forKey: .email)
        self.content = try container.decode(String.self, forKey: .content)
        self.postId = try container.decodeFlexibleIntIfPresent(forKey: .postId)
        self.commentId = try container.decodeFlexibleIntIfPresent(forKey: .commentId)
        self.replyId = try container.decodeFlexibleIntIfPresent(forKey: .replyId)
        self.status = try container.decode(String.self, forKey: .status)
        self.createdAt = try container.decode(String.self, forKey: .createdAt)
        self.updatedAt = try container.decodeIfPresent(String.self, forKey: .updatedAt)
    }

    static let preview = ReportRecord(
        id: 1,
        email: "oketoluwase@gmail.com",
        content: "Spam",
        postId: 111,
        commentId: nil,
        replyId: nil,
        status: "reviewed",
        createdAt: "2026-12-19 12:12:59",
        updatedAt: "2026-12-19 17:49:40"
    )
}

private extension KeyedDecodingContainer {
    /// Decodes an integer whether the backend sends a JSON number or a numeric string.
    func decodeFlexibleInt(forKey key: Key) throws -> Int {
        if let intValue = try? decode(Int.self, forKey: key) {
            return intValue
        }
        let stringValue = try decode(String.self, forKey: key)
        guard let parsed = Int(stringValue) else {
            throw DecodingError.typeMismatch(
                Int.self,
                DecodingError.Context(
                    codingPath: codingPath + [key],
                    debugDescription: "Expected Int or numeric String for \(key.stringValue)"
                )
            )
        }
        return parsed
    }

    func decodeFlexibleIntIfPresent(forKey key: Key) throws -> Int? {
        guard contains(key) else { return nil }
        if try decodeNil(forKey: key) {
            return nil
        }
        return try decodeFlexibleInt(forKey: key)
    }
}
