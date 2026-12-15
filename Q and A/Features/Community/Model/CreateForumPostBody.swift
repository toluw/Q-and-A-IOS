//
//  CreateForumPostBody.swift
//  Q and A
//
//  Created by GIGL-PC on 15/12/2026.
//

import Foundation

struct CreateForumPostBody: Codable {
    let category_id: String
    let parent_id: String
    let email: String
    let content: String
    var image: String?
    var title: String
    let expiry: String?
    let link: String
}
