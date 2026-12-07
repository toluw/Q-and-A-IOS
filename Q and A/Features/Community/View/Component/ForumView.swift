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
    
    
    
    
    var body: some View {
        ZStack{
            
            VStack{
                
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
                    .padding(.top, 16)
                }
                
                Spacer()
                
            }.frame(maxWidth: .infinity)
             .background(Color("post_bg"))
             .padding(.top, 2)
            
            if(viewModel.state.showBlockedLoader){
                Color.black.opacity(0.4)
                    .ignoresSafeArea()
                
                ProgressView()
                    .padding()
                    .background(Color.white)
                    .cornerRadius(10)
            }
            
        }.frame(maxWidth: .infinity, maxHeight: .infinity)
            .refreshable {
                await viewModel.refresh(forumArg: forumArg, buyerEmail: UserSettings.email ?? "")
            }
            .task {
                await viewModel.loadInitial(forumArg: forumArg, buyerEmail: UserSettings.email ?? "")
            }
            .onAppear{
                viewModel.getCategories(forumArg: forumArg)
            }
            .toastBanner(toast: $viewModel.state.responseMessage)
            .toolbar {
                
                // Title
                ToolbarItem(placement: .principal) {
                    Text("Discussion").font(AppFont.regular(18))
                }
                
                
            }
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
                
            }, onCommentClicked: {
                onCommentClicked(forumPost)
            }, onLikeClicked:{
                let postBody = PostBody(post_id: forumPost.post.id, email: UserSettings.email ?? "")
                
                viewModel.likePost(postBody: postBody)
            }
            )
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
    ForumView(forumArg: .mainForum, onPostClicked: {dt in}, onCommentClicked: {dt in}, onForumParentClicked: {dt in}, onForumCategoryClicked: {dt in}, onCreatePost: {})
}
