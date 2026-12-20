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
    
    private let service: CommunityServiceProtocol
    
    
      
     
    
    
    
    init(state: CreatePostState = CreatePostState(), service: CommunityServiceProtocol = CommunityService()) {
        self.state = state
        self.service = service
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
    
    func createForumPost(){
        
        let createForumPostBody = CreateForumPostBody(category_id: state.forumCategory?.id ?? "1", parent_id: state.forumParent?.id ?? "", email: UserSettings.email ?? "", content: state.content, image: state.base64Image, title: state.title, expiry: state.expiry, link: state.link)
        
        state.showBlockedLoader = true
        
        Task{
            
            do{
                let response = try await service.createForumPost(createForumPostBody: createForumPostBody)
                state.showBlockedLoader = false
                showSuccessMessage(message: "Your post was successfully submitted", actionTitle: "Continue", showCancel: false, action: {
                    self.state.popBackStack = true
                })
            }catch{
                state.showBlockedLoader = false
                showErrorMessage(message: error.localizedDescription, actionTitle: "Retry", action: {
                    self.createForumPost()
                })
            }
            
        }
        
        
        
    }
    
   
}
