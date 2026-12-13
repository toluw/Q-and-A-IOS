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
    @State private var showExpiryDatePicker = false
    @State private var selectedExpiryDate = Date()

    private static let expiryDateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.timeZone = .current
        return formatter
    }()
    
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
                        //If its a Job post enter expiry and link
                        VStack{
                           
                            TextInputField(title: "Application Link (Optional)", text: $viewModel.state.link, placeholder: "Enter URL", isRequired: false, isMultiline: false, minHeight: nil, showsClearButton: false) .padding(.top, 30)
                            
                            
                            SelectionInputField(title: "Expiry Date(Optional)", value: viewModel.state.expiry, placeholder: "Select", isRequired: false, action: {
                                selectExpiryDate()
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
        .sheet(isPresented: $showExpiryDatePicker) {
            expiryDatePickerSheet
        }
    }
    
    private func selectExpiryDate() {
        focusedField = nil
        if let existingExpiry = viewModel.state.expiry,
           let parsedDate = Self.expiryDateFormatter.date(from: existingExpiry) {
            selectedExpiryDate = parsedDate
        } else {
            selectedExpiryDate = Date()
        }
        showExpiryDatePicker = true
    }

    private var expiryDatePickerSheet: some View {
        VStack(spacing: 12) {
            ZStack {
                Text("Select Expiry Date")
                    .font(AppFont.medium(16))
                    .foregroundStyle(Color.black)

                HStack {
                    Button("Cancel") {
                        showExpiryDatePicker = false
                    }
                    .font(AppFont.regular(15))
                    .foregroundStyle(Color.gray)

                    Spacer()

                    Button("Done") {
                        viewModel.state.expiry = Self.expiryDateFormatter.string(from: selectedExpiryDate)
                        showExpiryDatePicker = false
                    }
                    .font(AppFont.medium(15))
                    .foregroundStyle(Color.black)
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 20)

            ScrollView {
                DatePicker(
                    "Expiry Date",
                    selection: $selectedExpiryDate,
                    displayedComponents: [.date]
                )
                .datePickerStyle(.graphical)
                .labelsHidden()
                .padding(.horizontal, 12)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .background(Color.white.ignoresSafeArea())
        .environment(\.colorScheme, .light)
        .compatiblePresentationDetents([.height(450), .large])
        .compatiblePresentationDragIndicator(.visible)
        .compatiblePresentationCornerRadius(24)
    }
}

#Preview {
    CreatePostScreen(forumParent: nil, forumCategory: nil)
}
