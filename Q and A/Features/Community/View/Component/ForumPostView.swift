//
//  ForumPostView.swift
//  Q and A
//
//  Created by GIGL-PC on 05/12/2026.
//

import SwiftUI

struct ForumPostView: View {
    
    @Binding var post: Post
    
    let onClick: () -> Void
    
    let onOptionClicked: () -> Void
    
    let onCommentClicked: () -> Void
    
    let onLikeClicked: () -> Void
    
    
    var body: some View {
        Button(action: onClick){
            
            VStack(alignment: .leading){
                
                
                
            }.frame(maxWidth: .infinity)
                .background(Color.white)
                .cornerRadius(20)
                .contentShape(Rectangle())
            
        }.buttonStyle(.plain)
    }
}




#Preview {
    ForumPostPreviewWrapper(post: Post.preview)
}

struct ForumPostPreviewWrapper: View{
    
    @State var post: Post
    
    init(post: Post) {
        self.post = post
    }
    
    var body: some View{
        ForumPostView(post: $post, onClick: {}, onOptionClicked: {}, onCommentClicked: {}, onLikeClicked: {})
    }
}
