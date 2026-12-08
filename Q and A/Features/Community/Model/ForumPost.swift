//
//  ForumPost.swift
//  Q and A
//
//  Created by GIGL-PC on 04/12/2026.
//

import Foundation

struct ForumPost: Codable, Identifiable {
    
    var id: String { post.id }
    var post: Post
    let parent: ForumParent?
    let category: ForumCategory?
    
    
    static let preview = ForumPost(post: Post.preview, parent: ForumParent(id: "2", content: "Bag", colour: "#3A9503"), category: ForumCategory(id: "2", content: "Bag", colour: "3A9503", parentId: "3"))
    
}
