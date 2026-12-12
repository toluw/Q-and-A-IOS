//
//  CreatePostScreen.swift
//  Q and A
//
//  Created by GIGL-PC on 12/12/2026.
//

import SwiftUI

struct CreatePostScreen: View {
    
    let forumParent: ForumParent?
    let forumCategory: ForumCategory?
    @StateObject private var viewModel = CreatePostViewModel()
    @FocusState private var focusedField: Field?
    
    private enum Field: Hashable { case name, number }
    
    var body: some View {
        VStack{
            
            ScrollView{
                VStack{
                   
                    SelectionInputField(title: "Category", value: viewModel.state.forumParent?.content, placeholder: "Select",isRequired: true,
                                        action: {
                        
                    }).padding(.top, 20)
                    
                    
                    SelectionInputField(title: "Sub-Category", value: viewModel.state.forumCategory?.content, placeholder: "Select",isRequired: true,
                                        action: {
                        
                    }).padding(.top, 30)
                    
                    
                    TextInputField(title: "Title (Optional)", text: $viewModel.state.title, placeholder: "Enter post title", isRequired: false, isMultiline: false, minHeight: nil, showsClearButton: false).padding(.top, 30)
                    
                    TextInputField(title: "Post", text: $viewModel.state.content, placeholder: "Enter your post", isRequired: true, isMultiline: true, minHeight: 126, showsClearButton: true)
                        .padding(.top, 30)
                    
                    
                    if(viewModel.state.forumParent?.id == "2"){
                        VStack{
                           
                            TextInputField(title: "Application Link (Optional)", text: $viewModel.state.link, placeholder: "Enter URL", isRequired: false, isMultiline: false, minHeight: nil, showsClearButton: false) .padding(.top, 30)
                            
                            
                            SelectionInputField(title: "Expiry Date(Optional)", value: viewModel.state.expiry, placeholder: "Select", isRequired: false, action: {
                                
                            }).padding(.top, 30)
                            
                        }.frame(maxWidth: .infinity)
                            
                    }
                
                    
                }.padding(.horizontal, 16)
            }
            
            Spacer()
            
            
            ZStack{
                
                if(viewModel.canCreatePost){
                    PrimaryButton(buttonText: "Publish", action: {
                        selectExpiryDate()
                    }).frame(maxWidth: .infinity)
                }else{
                    DisabledButton(buttonText: "Publish").frame(maxWidth: .infinity)
                }
                
            }.frame(maxWidth: .infinity)
                .padding(.bottom, 30)
                .padding(.horizontal, 16)
                .padding(.top, 10)

           
            
        }.frame(maxWidth: .infinity, maxHeight: .infinity)
    }
    
    private func selectExpiryDate(){
        
    }
}

#Preview {
    CreatePostScreen(forumParent: nil, forumCategory: nil)
}
