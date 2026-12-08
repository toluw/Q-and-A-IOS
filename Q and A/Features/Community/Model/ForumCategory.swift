//
//  ForumCategory.swift
//  Q and A
//
//  Created by GIGL-PC on 03/12/2026.
//

import Foundation

struct ForumCategory: Codable, Equatable, Identifiable, Hashable {
    let id: String
    let content: String
    let colour: String
    let parentId: String

    enum CodingKeys: String, CodingKey {
        case id
        case content
        case colour
        case parentId = "parent_id"
    }
}
