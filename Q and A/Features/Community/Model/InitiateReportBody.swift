//
//  InitiateReportBody.swift
//  Q and A
//
//  Created by GIGL-PC on 20/12/2026.
//

import Foundation

struct InitiateReportBody: Encodable, Equatable {
    let email: String
    let post_id: String?
    let comment_id: String?
    let reply_id: String?

    init(email: String, reportType: ReportType) {
        self.email = email
        self.post_id = reportType.postId
        self.comment_id = reportType.commentId
        self.reply_id = reportType.replyId
    }

    init(
        email: String,
        postId: String? = nil,
        commentId: String? = nil,
        replyId: String? = nil
    ) {
        self.email = email
        self.post_id = postId
        self.comment_id = commentId
        self.reply_id = replyId
    }

    enum CodingKeys: String, CodingKey {
        case email
        case post_id
        case comment_id
        case reply_id
    }

    // Explicitly encode optional IDs so nil values are serialized as JSON `null`
    // rather than omitted from the request payload.
    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(email, forKey: .email)
        try container.encode(post_id, forKey: .post_id)
        try container.encode(comment_id, forKey: .comment_id)
        try container.encode(reply_id, forKey: .reply_id)
    }
}
