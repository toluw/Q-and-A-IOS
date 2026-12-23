//
//  UpdateForumPostBody.swift
//  Q and A
//
//  Created by GIGL-PC on 23/12/2026.
//

import Foundation

struct UpdateForumPostBody: Codable, Equatable {
    let post_id: String
    let content: String
    let image: String?
    let title: String
    let expiry: String?
    let link: String

    init(
        post_id: String,
        content: String,
        image: String?,
        title: String,
        expiry: String? = nil,
        link: String = ""
    ) {
        self.post_id = post_id
        self.content = content
        self.image = image
        self.title = title
        self.expiry = expiry
        self.link = link
    }
}
