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
                
            }, onCommentClicked: {forumPost in
                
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
}

#Preview {
    CategoryForumScreen(forumParent: ForumParent.preview, forumCategory: ForumCategory.preview, navVm: MainNavViewModel())
}
