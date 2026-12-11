//
//  SafetyRelatedAcknowledge.swift
//  SwiftAIS-Decoder
//
//  Created by Connor Gibbons on 8/18/26.
//
//  Type 13: Safety Related Acknowledgement. Sent as a response to type 12. Same format as type 7 (BinaryAcknowledge).
//  Payload character: =

import SignalTools

public struct SafetyRelatedAcknowledge: AISMessage {
    public let messageType: AISMessageType
    public let repeatIndicator: UInt8
    public let mmsiNumber: MMSI
    
    public let mmsis: [MMSI]
    
    
    public init(bits: BitBuffer) throws(AISDecodingError) {
        let messageType: AISMessageType = try bits.read(0...5, "messageType")
        guard messageType.rawValue == 13 else { throw .unexpectedMessageType(messageType.rawValue, expected: [13]) }
        self.messageType = messageType
        self.repeatIndicator = try bits.read(6...7, "repeatIndicator")

        let mmsiBits: UInt32 = try bits.read(8...37, "mmsiNumber")
        self.mmsiNumber = MMSI(value: mmsiBits)
        
        var mmsis: [MMSI] = []
        var bitIndex: Int = 40
        while(bitIndex + 29 < bits.count) {
            if let mmsi: UInt32 = bits[bitIndex...bitIndex + 29] {
                mmsis.append(MMSI(value: mmsi))
            }
            bitIndex += 32
        }
        self.mmsis = mmsis
    }
    
    
    
    public func description() -> String {
        let acknowledged: String
        if mmsis.isEmpty {
            acknowledged = "None"
        } else {
            acknowledged = mmsis.map { $0.description }.joined(separator: "\n" + row("", ""))
        }
        return ([
            "*** \(messageType.description) (Type \(messageType.rawValue)) ***",
            row("Repeat Indicator:", "\(repeatIndicator)"),
            row("MMSI:", mmsiNumber.description),
            row("Acknowledged MMSIs:", acknowledged)
        ] as [String]).joined(separator: "\n")
    }
    
    
}
