//
//  CreateReportBody.swift
//  Q and A
//
//  Created by GIGL-PC on 21/12/2026.
//

import Foundation

struct CreateReportBody: Encodable, Equatable {
    let email: String
    let report_content: String
    let post_id: String?
    let comment_id: String?
    let reply_id: String?

    init(email: String, reportContent: String, reportType: ReportType) {
        self.email = email
        self.report_content = reportContent
        self.post_id = reportType.postId
        self.comment_id = reportType.commentId
        self.reply_id = reportType.replyId
    }

    init(
        email: String,
        reportContent: String,
        postId: String? = nil,
        commentId: String? = nil,
        replyId: String? = nil
    ) {
        self.email = email
        self.report_content = reportContent
        self.post_id = postId
        self.comment_id = commentId
        self.reply_id = replyId
    }
}
