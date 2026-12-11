//
//  AISMessage.swift
//  SwiftAIS-Decoder
//
//  Created by Connor Gibbons on 7/14/26.
//

public protocol AISMessage {
    var messageType: AISMessageType { get }
    var repeatIndicator: UInt8 { get }
    var mmsiNumber: MMSI { get }
    
    func description() -> String // Give a human-readable version of the message
}
