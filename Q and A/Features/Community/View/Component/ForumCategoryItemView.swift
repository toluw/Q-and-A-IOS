//
//  ForumCategoryItemView.swift
//  Q and A
//
//  Created by GIGL-PC on 07/12/2026.
//

import SwiftUI

struct ForumCategoryItemView: View {
    
    let content: String
    let colour: String
    let onItemSelected: () -> Void
    
    var body: some View {
        Button(action: onItemSelected){
           
            HStack{
               Spacer()
                
                Text(content)
                    .font(AppFont.semi_bold(12))
                    .foregroundColor(Color.white)
                    .padding(.horizontal,6)
                
                Spacer()
                
            }.frame(maxWidth: .infinity, minHeight: 50)
                .background(Color(hex: colour))
                .cornerRadius(12)
            
            
        }.buttonStyle(.plain)
    }
}

#Preview {
    ForumCategoryItemView(content: "Education Technology", colour: "305A34", onItemSelected: {
        
    })
}
