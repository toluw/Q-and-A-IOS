//
//  File 2.swift
//  Q and A
//
//  Created by GIGL-PC on 14/12/2026.
//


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
    