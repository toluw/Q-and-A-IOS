//
//  ReportType.swift
//  Q and A
//
//  Created by GIGL-PC on 19/12/2026.
//

import Foundation


enum ReportType: Equatable, Hashable {
    case post(String)
    case comment(String)
    case reply(String)

    var postId: String? {
        if case .post(let id) = self { return id }
        return nil
    }

    var commentId: String? {
        if case .comment(let id) = self { return id }
        return nil
    }

    var replyId: String? {
        if case .reply(let id) = self { return id }
        return nil
    }

    var itemName: String {
        switch self {
        case .post: return "Post"
        case .comment: return "Comment"
        case .reply: return "Reply"
        }
    }

    var lowercaseItemName: String {
        itemName.lowercased()
    }

    var navigationTitle: String {
        "Report \(itemName)"
    }
}


