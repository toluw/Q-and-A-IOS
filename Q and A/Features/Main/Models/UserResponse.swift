//
//  UserResponse.swift
//  Q and A
//

import Foundation

struct UserResponse: Codable, Equatable {
    let status: Bool
    let message: String
    let data: User?

    private enum CodingKeys: String, CodingKey {
        case status
        case message
        case data
    }

    init(status: Bool = true, message: String = "", data: User?) {
        self.status = status
        self.message = message
        self.data = data
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.status = try container.decodeIfPresent(Bool.self, forKey: .status) ?? true
        self.message = try container.decodeIfPresent(String.self, forKey: .message) ?? ""
        self.data = try container.decodeIfPresent(User.self, forKey: .data)
    }
}
