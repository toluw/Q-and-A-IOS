//
//  MainCommunityScreen.swift
//  Q and A
//
//  Created by GIGL-PC on 05/04/2026.
//

import SwiftUI

struct MainCommunityScreen: View {
    
    
    var body: some View {
        
        ZStack{
            ForumView(forumArg: .mainForum,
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
                    Text("Community").font(AppFont.regular(18))
                }
                
                
            }
        
       
    }
}

#Preview {
    MainCommunityScreen()
}
