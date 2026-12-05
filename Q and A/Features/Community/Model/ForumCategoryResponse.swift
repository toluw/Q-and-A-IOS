//
//  ForumCategoryResponse.swift
//  Q and A
//
//  Created by GIGL-PC on 04/12/2026.
//

import Foundation


struct ForumCategoryResponse: Codable{
   
    let status: Bool
    let message: String
    let data: [ForumCategory]
    
}


