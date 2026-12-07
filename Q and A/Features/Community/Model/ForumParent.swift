//
//  ForumParent.swift
//  Q and A
//
//  Created by GIGL-PC on 03/12/2026.
//

import Foundation


struct ForumParent: Codable, Equatable, Identifiable, Hashable {
    let id: String
    let content: String
    let colour: String
    let isActive: Bool

    enum CodingKeys: String, CodingKey {
        case id
        case content
        case colour
        case isActive = "is_active"
    }
    
    static let preview = ForumParent(id: "3", content: "Integration", colour: "345A6E", isActive: true)
}
