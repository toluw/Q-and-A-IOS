//
//  ForumView.swift
//  Q and A
//
//  Created by GIGL-PC on 07/12/2026.
//

import SwiftUI

struct ForumView: View {
    
    @StateObject private var viewModel = ForumPostViewModel()
    let forumArg: ForumArg
    let onPostClicked: (ForumPost) -> Void
    let onCommentClicked: (ForumPost) -> Void
    let onForumParentClicked: (ForumParent) -> Void
    let onForumCategoryClicked: (ForumCategory) -> Void
    let onCreatePost: () -> Void
    let onReportPost: (ForumPost) -> Void
    let onEditPost: (ForumPost) -> Void
    let onMoveToYoutube: (YoutubePost) -> Void
    var onPostsLoaded: (() -> Void)? = nil
    
    
    
    
    var body: some View {
        ZStack{
            
            ScrollView {
                LazyVStack(spacing: 15) {
                    
                    if(!viewModel.state.forumParentList.isEmpty){
                        
                        ForumParentView(data: viewModel.state.forumParentList, onItemClicked: onForumParentClicked)
                        
                    }else if(!viewModel.state.forumCategoryList.isEmpty){
                        ForumCategoryView(data: viewModel.state.forumCategoryList, onItemClicked: onForumCategoryClicked)
                    }
                    
                    Rectangle()
                        .fill(Color(hex: "#C4C4C4"))
                        .frame(maxWidth: .infinity)
                        .frame(height: 1)
                        .padding(.top, 6)
                    
                    PrimaryButton(buttonText: "Create Post", action: onCreatePost)
                        .padding(.top, 29)
                        .padding(.horizontal, 16)

                    content
                }
                .padding(.top, 18)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .refreshable {
                await Task {
                    viewModel.getCategories(forumArg: forumArg)
                    await viewModel.refresh(forumArg: forumArg, buyerEmail: UserSettings.email ?? "")
                }.value
            }
            
            if(viewModel.state.showBlockedLoader){
                Color.black.opacity(0.4)
                    .ignoresSafeArea()
                
                ProgressView()
                    .padding()
                    .background(Color.white)
                    .cornerRadius(10)
            }
            
            if(viewModel.state.showOptionSheet){
                Color.black.opacity(0.4)
                    .ignoresSafeArea()
                    .onTapGesture {
                        viewModel.state.showOptionSheet = false
                    }
                
                VStack{
                    
                   Spacer()
                    
                    if let forumPost = viewModel.forumPost{
                        
                        let items: [String] = if((UserSettings.email ?? "") == forumPost.post.user.email){
                            [EDIT,DELETE]
                        }  else{
                            [REPORT]
                        }
                        
                        OptionBottomSheet(items: items, onItemClicked: {option in
                            viewModel.state.showOptionSheet = false
                            if(option == EDIT){
                                onEditPost(forumPost)
                            }else if(option == DELETE){
                                
                                deletePost()
                            }else if(option == REPORT){
                                onReportPost(forumPost)
                            }
                        
                            
                            
                        })
                        .transition(.scale)
                        
                    }
                    
                    
                    
                    
                    
                }

                
            }
            
        }.frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color("post_bg"))
            .task {
                await viewModel.loadInitial(forumArg: forumArg, buyerEmail: UserSettings.email ?? "")
            }
            .onAppear{
                viewModel.getCategories(forumArg: forumArg)
            }
            .onCompatibleChange(of: viewModel.state.hasLoadedPosts) { _, hasLoaded in
                if hasLoaded {
                    onPostsLoaded?()
                }
            }
            .toastBanner(toast: $viewModel.state.responseMessage)
            
    }
    
    
    @ViewBuilder
    private var content: some View {
        if viewModel.state.isLoading && viewModel.state.items.isEmpty {
            initialLoadingView

        } else if let error = viewModel.state.errorMessage, viewModel.state.items.isEmpty {
            
            
            ErrorView(message: error, onRetry: {
                Task { await viewModel.refresh(forumArg: forumArg, buyerEmail: UserSettings.email ?? "")
                    
                }
            })
            
        

        } else if viewModel.state.isEmpty {
            
            Text("The explanation has not yet been discussed. Please take the lead. Start the discussion")
                .frame(maxWidth: .infinity)
                .multilineTextAlignment(.center)
                .font(AppFont.regular(14))
                .foregroundColor(Color("empty"))
                .padding(.top,40)
            

        } else {
            postItems
        }
    }
    
    
    
    @ViewBuilder
    private var postItems: some View {
        ForEach($viewModel.state.items) { $forumPost in
            ForumPostView(forumPost: $forumPost, onClick: {
                onPostClicked(forumPost)
            }, onOptionClicked: {
                viewModel.forumPost = forumPost
                viewModel.state.showOptionSheet = true
            }, onCommentClicked: {
                onCommentClicked(forumPost)
            }, onLikeClicked:{
                let postBody = PostBody(post_id: forumPost.post.id, email: UserSettings.email ?? "")
                
                viewModel.likePost(postBody: postBody)
            }, onMoveToYoutube: onMoveToYoutube
            )
            .padding(.horizontal,16)
                .task {
                    await viewModel.loadMoreIfNeeded(forumArg: forumArg, buyerEmail: UserSettings.email ?? "", currentItem: forumPost)
                }
        }

        paginationFooter
    }
    
    
    private var initialLoadingView: some View {
        ProgressView()
            .padding(.top, 24)
            .frame(maxWidth: .infinity)
    }
    
    private func deletePost(){
        showErrorMessage(message: "Are you sure you want to delete this post" , actionTitle: "Delete", showCancel: true, action: {
            
            if let post = viewModel.forumPost?.post{
                
                let deletePostBody = DeletePostBody(post_id: post.id)
                viewModel.deletePost(deletePostBody: deletePostBody, forumArg: forumArg, buyerEmail: UserSettings.email ?? "")
                
            }
            
        })
    }
    
    @ViewBuilder
    private var paginationFooter: some View {
        if viewModel.state.isLoadingMore {
            ProgressView()
                .padding()
                .frame(maxWidth: .infinity)

        } else if let error = viewModel.state.loadMoreErrorMessage {
            VStack(spacing: 8) {
                Text(error)
                    .font(.footnote)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)

                Button {
                    Task { await viewModel.loadMore(forumArg: forumArg, buyerEmail: UserSettings.email ?? "") }
                } label: {
                    Text("Retry")
                        .font(.subheadline.bold())
                }
                .buttonStyle(.bordered)
            }
            .padding()
            .frame(maxWidth: .infinity)
        }
    }
}



#Preview {
    ForumView(forumArg: .mainForum, onPostClicked: {dt in}, onCommentClicked: {dt in}, onForumParentClicked: {dt in}, onForumCategoryClicked: {dt in}, onCreatePost: {}, onReportPost: {dt in}, onEditPost: {dt in}, onMoveToYoutube: { _ in })
}
