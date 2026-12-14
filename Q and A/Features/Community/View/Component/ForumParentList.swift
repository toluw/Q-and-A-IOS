//
//  ForumParentList.swift
//  Q and A
//
//  Created by GIGL-PC on 14/12/2026.
//

import SwiftUI

struct ForumParentList: View {
    
    let data: [ForumParent]
    let onItemClicked: (ForumParent) -> Void
    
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
    ForumParentList(data: (1...7).map { index in
        ForumParent(
            id: "\(index)",
            content: ForumParent.preview.content,
            colour: ForumParent.preview.colour
        )
    }, onItemClicked: {data in
        
    })
}
