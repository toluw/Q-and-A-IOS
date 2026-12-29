//
//  User.swift
//  Q and A
//
//  Created by GIGL-PC on 13/07/2026.
//

import Foundation

struct User: Codable, Equatable, Identifiable, Hashable  {
    let created: String
    let deviceId: String
    let email: String
    let id: String
    let name: String
    let phone: String
    let token: String
    let image: String

    enum CodingKeys: String, CodingKey {
        case created
        case deviceId = "device_id"
        case email
        case id
        case name
        case phone
        case token
        case image
    }

    init(
        created: String,
        deviceId: String,
        email: String,
        id: String,
        name: String,
        phone: String,
        token: String,
        image: String
    ) {
        self.created = created
        self.deviceId = deviceId
        self.email = email
        self.id = id
        self.name = name
        self.phone = phone
        self.token = token
        self.image = image
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.created = try container.decodeIfPresent(String.self, forKey: .created) ?? ""
        self.deviceId = try container.decodeIfPresent(String.self, forKey: .deviceId) ?? ""
        self.email = try container.decodeIfPresent(String.self, forKey: .email) ?? ""
        if let stringId = try? container.decodeIfPresent(String.self, forKey: .id) {
            self.id = stringId
        } else if let intId = try? container.decodeIfPresent(Int.self, forKey: .id) {
            self.id = String(intId)
        } else {
            self.id = ""
        }
        self.name = try container.decodeIfPresent(String.self, forKey: .name) ?? ""
        self.phone = try container.decodeIfPresent(String.self, forKey: .phone) ?? ""
        self.token = try container.decodeIfPresent(String.self, forKey: .token) ?? ""
        self.image = try container.decodeIfPresent(String.self, forKey: .image) ?? ""
    }
}
