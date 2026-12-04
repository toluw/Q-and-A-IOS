//
//  ForumPost.swift
//  Q and A
//
//  Created by GIGL-PC on 04/12/2026.
//

import Foundation

struct ForumPost: Codable{
    
    let post: Post
    let parent: ForumParent?
    let category: ForumCategory?
    
}
