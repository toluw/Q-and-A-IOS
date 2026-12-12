//
//  CreatePostViewModel.swift
//  Q and A
//
//  Created by GIGL-PC on 12/12/2026.
//

import Foundation


@MainActor
class CreatePostViewModel: ObservableObject {
    
    @Published var state = CreatePostState() {
        didSet {
            updateCanCreatePost()
        }
    }
    
    @Published private(set) var canCreatePost: Bool = false
    
    init(state: CreatePostState = CreatePostState()) {
        self.state = state
        updateCanCreatePost()
    }
    
    private func updateCanCreatePost() {
        let isValid = state.forumParent != nil
            && state.forumCategory != nil
            && !state.content.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        if canCreatePost != isValid {
            canCreatePost = isValid
        }
    }
}
