//
//  YoutubePost.swift
//  Q and A
//
//  Created by GIGL-PC on 29/12/2026.
//

import Foundation


struct YoutubePost: Hashable {
    let post: Post
    let youtubeUrl: String

    static let preview = YoutubePost(
        post: Post.preview,
        youtubeUrl: "https://www.youtube.com/watch?v=zjkBMFhNj_g&t=68s"
    )
}
