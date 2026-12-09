//
//  ParentForumScreen.swift
//  Q and A
//
//  Created by GIGL-PC on 09/12/2026.
//

import SwiftUI

struct ParentForumScreen: View {
    
    let forumParent: ForumParent
    @ObservedObject var navVm: MainNavViewModel
    
    
    
    var body: some View {
        
        ZStack{
            ForumView(forumArg: .parentForum(forumParent),
            onPostClicked: {forumPost in
                
            }, onCommentClicked: {forumPost in
                
            }, onForumParentClicked:{forumPost in
                
            }, onForumCategoryClicked: {forumCategory in
                navVm.navigate(route: .forumCategoryScreen(forumParent: forumParent, forumCategory: forumCategory))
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
                    Text(forumParent.content).font(AppFont.regular(18))
                }
                
                
            }
        
    }
}

#Preview {
    ParentForumScreen(forumParent: ForumParent.preview, navVm: MainNavViewModel())
}
