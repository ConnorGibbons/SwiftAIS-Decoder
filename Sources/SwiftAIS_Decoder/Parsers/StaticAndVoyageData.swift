//
//  StaticAndVoyageData.swift
//  SwiftAIS-Decoder
//
//  Created by Connor Gibbons on 7/23/26.
//
//  Type 5

import SignalTools

public struct StaticAndVoyageData: AISMessage {
    public let messageType: AISMessageType
    public let repeatIndicator: UInt8
    public let mmsiNumber: MMSI

    public let aisVersion: AISVersion
    public let imoNumber: UInt32
    public let callSign: AISText
    public let vesselName: AISText
    public let shipType: ShipType
    public let dimensionToBow: UInt16
    public let dimensionToStern: UInt16
    public let dimensionToPort: UInt8
    public let dimensionToStarboard: UInt8
    public let fixType: EPFDFixType
    public let month: UTCMonth
    public let day: UTCDay
    public let hour: UTCHour
    public let minute: UTCMinute
    public let draught: Double
    public let destination: AISText
    public let dte: DTE?
    public let spare: Bool? // Just 1 bit
    
    public init(bits: BitBuffer) throws(AISDecodingError) {
        let messageType: AISMessageType = try bits.read(0...5, "messageType")
        guard messageType.rawValue == 5 else { throw .unexpectedMessageType(messageType.rawValue, expected: [5]) }
        self.messageType = messageType
        self.repeatIndicator = try bits.read(6...7, "repeatIndicator")

        let mmsiBits: UInt32 = try bits.read(8...37, "mmsiNumber")
        self.mmsiNumber = MMSI(value: mmsiBits)

        self.aisVersion = try bits.read(38...39, "aisVersion")
        self.imoNumber = try bits.read(40...69, "imoNumber")

        let callSignBits: BitBuffer = try bits.read(70...111, "callSign")
        self.callSign = AISText(raw: callSignBits)

        let vesselNameBits: BitBuffer = try bits.read(112...231, "vesselName")
        self.vesselName = AISText(raw: vesselNameBits)

        self.shipType = try bits.read(232...239, "shipType")
        self.dimensionToBow = try bits.read(240...248, "dimensionToBow")
        self.dimensionToStern = try bits.read(249...257, "dimensionToStern")
        self.dimensionToPort = try bits.read(258...263, "dimensionToPort")
        self.dimensionToStarboard = try bits.read(264...269, "dimensionToStarboard")
        self.fixType = try bits.read(270...273, "fixType")
        self.month = UTCMonth(rawValue: try bits.read(274...277, "month"))
        self.day = UTCDay(rawValue: try bits.read(278...282, "day"))
        self.hour = UTCHour(rawValue: try bits.read(283...287, "hour"))
        self.minute = UTCMinute(rawValue: try bits.read(288...293, "minute"))

        let draughtBits: UInt8 = try bits.read(294...301, "draught")
        self.draught = Double(UInt16(draughtBits)) / 10

        let destinationBits: BitBuffer = try bits.read(302...421, "destination")
        self.destination = AISText(raw: destinationBits)
        
        if(bits.count > 422) {
            let DTEBit = bits[422]
            self.dte = DTE(rawValue: DTEBit == 1)
            if(bits.count > 423) {
                let spareBit = bits[423]
                self.spare = spareBit != 0
            }
            else {
                self.spare = nil
            }
        }
        else {
            self.dte = nil
            self.spare = nil
        }
    }
    
    public func description() -> String {
        return ([
            "*** \(messageType.description) (Type \(messageType.rawValue)) ***",
            row("Repeat Indicator:", "\(repeatIndicator)"),
            row("MMSI:", mmsiNumber.description),
            row("AIS Version:", "\(aisVersion)"),
            row("IMO Number:", "\(imoNumber)"),
            row("Call Sign:", callSign.description),
            row("Vessel Name:", vesselName.description),
            row("Ship Type:", shipType.description),
            row("Dimensions (m):", "Bow \(dimensionToBow), Stern \(dimensionToStern), Port \(dimensionToPort), Starboard \(dimensionToStarboard)"),
            row("EPFD Fix Type:", fixType.description),
            row("ETA (UTC):", "\(month.description)-\(day.description) \(hour.description):\(minute.description)"),
            row("Draught (m):", "\(draught)"),
            row("Destination:", destination.description),
            row("DTE:", dte?.description ?? "Unavailable")
        ] as [String]).joined(separator: "\n")
    }
    
    
}

extension StaticAndVoyageData {
    private enum GPSDCodingKeys: String, CodingKey {
        case imoNumber = "imo"
        case aisVersion = "ais_version"
        case callSign = "callsign"
        case vesselName = "shipname"
        case shipType = "shiptype"
        case shipTypeText = "shiptype_text"
        case dimensionToBow = "to_bow"
        case dimensionToStern = "to_stern"
        case dimensionToPort = "to_port"
        case dimensionToStarboard = "to_starboard"
        case fixType = "epfd"
        case fixTypeText = "epfd_text"
        case eta = "eta" // month...minute combined into one partial ISO 8601 string
        case draught = "draught"
        case destination = "destination"
        case dte = "dte"
    }
}

