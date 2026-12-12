//
//  CategoryForumScreen.swift
//  Q and A
//
//  Created by GIGL-PC on 09/12/2026.
//

import SwiftUI

struct CategoryForumScreen: View {
    
    let forumParent: ForumParent
    let forumCategory: ForumCategory
    @ObservedObject var navVm: MainNavViewModel
    
    var body: some View {
        
        ZStack{
            ForumView(forumArg: .categoryForum(CategoryModel(forumParent: forumParent, forumcategory: forumCategory)),
            onPostClicked: {forumPost in
                moveToComments(post: forumPost.post, showKeypad: false)
            }, onCommentClicked: {forumPost in
                moveToComments(post: forumPost.post, showKeypad: true)
            }, onForumParentClicked:{forumPost in
                
            }, onForumCategoryClicked: {forumCategory in
                
            }, onCreatePost: {
                
            }, onReportPost: {forumPost in
                
            }, onEditPost: {forumPost in
                
            }
            )
            
        }.frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color("post_bg"))
        .toolbar {
                
                // Title
                ToolbarItem(placement: .principal) {
                    Text(forumCategory.content).font(AppFont.regular(18))
                }
                
                
            }
    }
    
    private func moveToComments(post: Post, showKeypad: Bool){
        navVm.navigate(route: .commentScreen(post: post, postId: post.id, showKeyPad: showKeypad))
    }
}

#Preview {
    CategoryForumScreen(forumParent: ForumParent.preview, forumCategory: ForumCategory.preview, navVm: MainNavViewModel())
}
