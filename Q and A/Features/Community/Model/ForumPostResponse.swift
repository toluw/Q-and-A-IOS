//
//  ForumPostResponse.swift
//  Q and A
//
//  Created by GIGL-PC on 04/12/2026.
//

import Foundation

struct ForumPostResponse: Codable{
    
    let status: Bool
    let message: String
    let data: Data

    struct Data: Codable {
        let page: Int
        let totalPages: Int
        let pageSize: Int
        let items: [ForumPost]

        enum CodingKeys: String, CodingKey {
            case page
            case totalPages = "total_pages"
            case pageSize = "page_size"
            case items
        }
    }
    
}
