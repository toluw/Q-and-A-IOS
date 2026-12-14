//
//  ForumCategoryList.swift
//  Q and A
//
//  Created by GIGL-PC on 14/12/2026.
//

import SwiftUI

struct ForumCategoryList: View {
    
    
    let data: [ForumCategory]
    let onItemClicked: (ForumCategory) -> Void
    
    
    
    var body: some View {
        ScrollView(){
            
    
            LazyVStack(spacing: 0){
                
                ForEach(data){item in
                    ItemView(item: item.content, onItemClicked: {
                        onItemClicked(item)
                    })
                 }.padding(.top, 20)
                    
                    
                }
                
           
            }
    }
}

#Preview {
    ForumCategoryList(data: (1...7).map { index in
        ForumCategory(
            id: "\(index)",
            content: ForumParent.preview.content,
            colour: ForumParent.preview.colour,
            parentId: "1"
        )
    }, onItemClicked: {dt in
        
    })
}
