//
//  ForumParentSheet.swift
//  Q and A
//
//  Created by GIGL-PC on 14/12/2026.
//

import SwiftUI

struct ForumParentSheet: View {
    
    
    @StateObject private var viewModel = ForumParentSheetViewModel()
    let onItemClicked: (ForumParent) -> Void
    
    var body: some View {
        VStack{
            
            DragIndicator()
            
            Text("Select Category")
                .font(AppFont.regular(16))
                .padding(.top,24)
          
            switch viewModel.state{
            case .empty:
                EmptyView()
            case .loading:
                ProgressView()
                    .padding(.top, 50)
            case .loaded(data: let data):
                ForumParentList(data: data, onItemClicked: {forumParent in
                    onItemClicked(forumParent)
                })
            case .error(errorMessage: let errorMessage):
                ErrorView(message:errorMessage, onRetry: viewModel.getForumParent)
            }
            
            
            Spacer()
            
        }.onAppear{
            viewModel.getForumParent()
        }
    }
}

#Preview {
    ForumParentSheet(onItemClicked: {dt in
        
    })
}
