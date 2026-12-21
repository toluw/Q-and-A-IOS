//
//  ForumPostViewModel.swift
//  Q and A
//
//  Created by GIGL-PC on 07/12/2026.
//

import Foundation


@MainActor
class ForumPostViewModel: ObservableObject{
    
    
    @Published var state = ForumPostState()
    @Published var showLogin = false
    
    
    private let service: CommunityServiceProtocol
    
    var forumPost: ForumPost? = nil
    
    
    init(service: CommunityServiceProtocol = CommunityService()) {
        self.service = service
    }
    
    
    
    /// Call once, e.g. from `.task` on first appearance.
    func loadInitial(forumArg: ForumArg, buyerEmail: String) async {
        guard state.items.isEmpty else { return }
        await fetch(forumArg: forumArg, buyerEmail: buyerEmail, page: 1, isRefresh: false)
    }
    
    func likePost(postBody: PostBody){
    
        Task{
            do{
                let response =   try await service.likePost(postBody: postBody)
            } catch {
                
            }
    }
}
    
    
    func deletePost(deletePostBody: DeletePostBody, forumArg: ForumArg, buyerEmail: String){
        
        state.showBlockedLoader = true
        
        Task{
            
            do{
                let response = try await service.deletePost(deletePostBody: deletePostBody)
                state.showBlockedLoader = false
                state.responseMessage = ToastData(message: "Post Deleted Successfully", type: .success)
                await refresh(forumArg: forumArg, buyerEmail: buyerEmail)
                
            } catch{
                state.showBlockedLoader = false
                showErrorMessage(message: error.localizedDescription, actionTitle: "Retry", action: {
                    self.deletePost(deletePostBody: deletePostBody, forumArg: forumArg, buyerEmail: buyerEmail)
                })
                
            }
            
        }
        
    }
    
    
    private func fetch(forumArg: ForumArg, buyerEmail: String, page: Int, isRefresh: Bool) async {
        let isLoadMore = page > 1
        
        if isLoadMore {
            state.isLoadingMore = true
            state.loadMoreErrorMessage = nil
        } else {
            state.isLoading = true
            state.errorMessage = nil
            state.loadMoreErrorMessage = nil
        }
        
        do {
            
            let response =
            
            switch forumArg {
                
            case .mainForum:
                try await service.getDefaultPost(buyerEmail: buyerEmail, page: String(page))
            case .parentForum(forumParent: let forumParent):
                try await service.getParentPost(buyerEmail: buyerEmail, parentId: forumParent.id, page: String(page))
            case .categoryForum(categoryModel: let categoryModel):
                try await service.getCategoryPost(buyerEmail: buyerEmail, categoryId: categoryModel.forumcategory.id, page: String(page))
            }
            
            state.currentPage = response.data.page
            state.totalPages = response.data.totalPages
            
            if isLoadMore {
                state.items.append(contentsOf: response.data.items)
            } else {
                state.items = response.data.items
            }
            
            state.isLoading = false
            state.isLoadingMore = false
            if !isLoadMore {
                state.hasLoadedPosts = true
            }
            
        } catch {
            if isLoadMore {
                state.isLoadingMore = false
                state.loadMoreErrorMessage = error.localizedDescription
            } else {
                state.isLoading = false
                state.errorMessage = error.localizedDescription
            }
        }
    }
    
    
    /// Pull-to-refresh, and also used to retry a failed initial load.
    func refresh(forumArg: ForumArg, buyerEmail: String) async {
        await fetch(forumArg: forumArg, buyerEmail: buyerEmail,page: 1, isRefresh: true)
    }
    
    /// Triggered automatically as the user scrolls near the end of the list.
    func loadMoreIfNeeded(forumArg: ForumArg, buyerEmail: String, currentItem: ForumPost) async {
        guard let last = state.items.last, last.post.id == currentItem.post.id else { return }
        await loadMore(forumArg:forumArg, buyerEmail: buyerEmail)
    }
    
    /// Also callable directly from a "Retry" button in the footer.
    func loadMore(forumArg: ForumArg, buyerEmail: String) async {
        guard !state.isLoading, !state.isLoadingMore else { return }
        guard state.hasMorePages else { return }
        await fetch(forumArg: forumArg, buyerEmail: buyerEmail, page: state.currentPage + 1, isRefresh: false)
    }
    
    
    func getCategories(forumArg: ForumArg){
        
        switch forumArg {
            
            
        case .mainForum:
            getForumParent()
        case .parentForum(forumParent: let forumParent):
            getForumCategory(parentId: forumParent.id)
        case .categoryForum(_):
            
                return
            
        }
        
    }
    
    
    func getForumParent(){
        Task{
            do{
                
                let data = try await service.getForumParent()
                state.forumParentList = data.data
                
            }catch{
                
            }
        }
    }
    
    func getForumCategory(parentId: String){
        Task{
            
            do{
                
                let data = try await service.getForumCategory(parentId: parentId)
                state.forumCategoryList = data.data
                
            }catch{
                
            }
            
        }
    }
    
    
   
    
    
    
    
    
    
    
    
    
    
    
    
}
