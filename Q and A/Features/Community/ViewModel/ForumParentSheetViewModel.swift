//
//  ForumParentSheetViewModel.swift
//  Q and A
//
//  Created by GIGL-PC on 14/12/2026.
//

import Foundation

@MainActor
class ForumParentSheetViewModel: ObservableObject {
    
    
    
    @Published var state: ForumParentState = .loading
    
    
    
    private let service: CommunityServiceProtocol
    
    
    
    
    init(service: CommunityServiceProtocol = CommunityService()) {
        self.service = service
    }
    
    
    
    func getForumParent(){
        Task{
            do{
                
                let data = try await service.getForumParent()
                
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
