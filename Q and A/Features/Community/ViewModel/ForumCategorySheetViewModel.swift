//
//  ForumCategorySheetViewModel.swift
//  Q and A
//
//  Created by GIGL-PC on 14/12/2026.
//

import Foundation


@MainActor
class ForumCategorySheetViewModel: ObservableObject{
    
    @Published var state: ForumCategoryState = .loading
    
    
    
    private let service: CommunityServiceProtocol
    
    
    
    
    init(service: CommunityServiceProtocol = CommunityService()) {
        self.service = service
    }
    
    
    func getForumCategory(parentId: String){
        Task{
            do{
                
                let data = try await service.getForumCategory(parentId: parentId)
                
                if(data.data.isEmpty){
                    state = .empty
                }else{
                    state = .loaded(data.data)
                }
               
                
            }catch{
                state = .error(error.localizedDescription)
            }
        }
    }
    
    
    
    
    
    
    
    
}
