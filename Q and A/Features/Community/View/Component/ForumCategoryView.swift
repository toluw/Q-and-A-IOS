//
//  ForumCategoryView.swift
//  Q and A
//
//  Created by GIGL-PC on 07/12/2026.
//

import SwiftUI

struct ForumCategoryView: View {
    
    let data: [ForumParent]
    let onItemClicked: (ForumParent) -> Void
    let columns = [
            GridItem(.flexible(), spacing: 8),
            GridItem(.flexible(), spacing: 8),
            GridItem(.flexible(), spacing: 8),
            GridItem(.flexible(), spacing: 8),
        ]
    
    var body: some View {
        ZStack{
            LazyVGrid(columns: columns, spacing: 8){
                ForEach(data){item in
                    ForumCategoryItemView(content: item.content, colour: item.colour, onItemSelected: {
                        onItemClicked(item)
                    })
                }
            }.padding(.leading, 12)
             .padding(.trailing, 12)
        }.frame(maxWidth: .infinity)
    }
}

#Preview {
    ForumCategoryView(
        data: (1...7).map { index in
            ForumParent(
                id: "\(index)",
                content: ForumParent.preview.content,
                colour: ForumParent.preview.colour,
                isActive: true
            )
        },
        onItemClicked: { _ in }
    )
}
