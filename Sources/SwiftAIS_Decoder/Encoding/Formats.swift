//
//  Formats.swift
//  SwiftAIS-Decoder
//
//  Created by Connor Gibbons on 12/8/26.
//
//  Definitions for formats AISMessages can be encoded to.
//
//  Each format should have a protocol the AISMessage will conform to
//  This protocol should define a function that encodes the message with an Encoder
//
//  Then, a struct conforming to Encodable that will be used to encode messages to the type.
//  To use it, initialize an instance of this struct from an AISMessage and call .encode
//  Ex. JSONEncoder().encode(GPSDJSON(message: x, source: "x", receivedAt: Date.now(), scaled: true))

import Foundation

protocol GPSDEncodable {
    func encodeGPSD(to encoder: Encoder) throws
}

struct GPSDJSON: Encodable {
    let message: any AISMessage & GPSDEncodable
    let source: String
    let receivedAt: Date
    let scaled: Bool
    
    private enum EnvelopeKeys: String, CodingKey {
        case aisClass = "class"
        case source = "device"
        case receivedAt = "rxTime"
        case messageType = "type"
        case repeatIndicator = "repeat"
        case mmsiNumber = "mmsi"
        case scaled = "scaled"
    }
    
    func encode(to encoder: any Encoder) throws {
        var container = encoder.container(keyedBy: EnvelopeKeys.self)
        try container.encode("AIS", forKey: .aisClass)
        try container.encode(source, forKey: .source)
        try container.encode(receivedAt, forKey: .receivedAt)
        try container.encode(message.messageType.rawValue, forKey: .messageType)
        try container.encode(message.repeatIndicator, forKey: .repeatIndicator)
        try container.encode(message.mmsiNumber.value, forKey: .mmsiNumber)
        try container.encode(scaled, forKey: .scaled)
        try message.encodeGPSD(to: encoder)
    }
    
}


