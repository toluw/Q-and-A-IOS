//
//  ForumCategorySheet.swift
//  Q and A
//
//  Created by GIGL-PC on 14/12/2026.
//

import SwiftUI

struct ForumCategorySheet: View {
    
    let forumParent: ForumParent
    
    @StateObject private var viewModel = ForumCategorySheetViewModel()
    let onItemClicked: (ForumCategory) -> Void
    
    var body: some View {
        VStack{
            
            DragIndicator()
            
            Text(forumParent.content)
                .font(AppFont.regular(16))
                .padding(.top,24)
          
            switch viewModel.state{
            case .empty:
                EmptyView()
            case .loading:
                ProgressView()
                    .padding(.top, 50)
            case .loaded(data: let data):
               ForumCategoryList(data: data, onItemClicked: onItemClicked)
            case .error(errorMessage: let errorMessage):
                ErrorView(message:errorMessage, onRetry:{
                    viewModel.getForumCategory(parentId: forumParent.id)
                })
            }
            
            
            Spacer()
            
        }.onAppear{
            viewModel.getForumCategory(parentId: forumParent.id)
        }
    }
}

#Preview {
    ForumCategorySheet(forumParent: ForumParent.preview, onItemClicked: {dt in
        
    })
}
