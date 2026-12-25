//
//  UpdateImageResponse.swift
//  Q and A
//
//  Created by GIGL-PC on 25/12/2026.
//

import Foundation

struct UpdateImageResponse: Codable, Equatable {
    let status: Bool
    let message: String
    let data: UpdateImageData?

    struct UpdateImageData: Codable, Equatable {
        let image: String
    }

    private enum CodingKeys: String, CodingKey {
        case status
        case message
        case data
        case image
    }

    init(status: Bool = true, message: String = "", data: UpdateImageData?) {
        self.status = status
        self.message = message
        self.data = data
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.status = try container.decodeIfPresent(Bool.self, forKey: .status) ?? true
        self.message = try container.decodeIfPresent(String.self, forKey: .message) ?? ""

        if let nestedData = try container.decodeIfPresent(UpdateImageData.self, forKey: .data) {
            self.data = nestedData
        } else if let directImage = try container.decodeIfPresent(String.self, forKey: .image) {
            self.data = UpdateImageData(image: directImage)
        } else {
            self.data = nil
        }
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(status, forKey: .status)
        try container.encode(message, forKey: .message)
        try container.encodeIfPresent(data, forKey: .data)
    }
}
