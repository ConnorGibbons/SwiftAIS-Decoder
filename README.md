** Work in Progress ** 

SwiftAIS-Decoder decodes AIS NMEA 0183 sentences into meaningful vessel data. It supports all current AIS message types, 1-28. 

The repo is divided between a reusable library "SwiftAIS-Decoder", and a CLI utility using it, "SwiftAIS_DecoderCLI".

**SwiftAIS_DecoderCLI**
This is the command-line utility for decoding AIS NMEA 0183 sentences with SwiftAIS-Decoder.
It can be run with either live input, or offline from a file.

The offline path can be run as follows:
./SwiftAISDecoderCLI -od <filepath>

This path can be run with the '-n' argument, which will print the descriptions of decoded messages to stdout.
Upon reaching the end of the file, decoding statistics including message count, time (ms) per decoded message, and parsing errors. 

On an M5 MacBook Air, I was able to get a speed of ~4.8µs/message. Note that the timing only includes time spent decoding (validating and parsing the NMEA sentence), so time spent reading the line from the file does *not* count towards this.




Credit to the following sites/resources I used in the process:
* https://github.com/ukyg9e5r6k7gubiekd6/gpsd/blob/master/test/sample.aivdm -> Used this to get a lot of the sample data for message type parsing tests.
- https://www.maritec.co.za/aisvdmvdodecoding -> Compared decoder output for verification
- https://www.aggsoft.com/ais-decoder.htm -> Compared decoder output for verification
- https://gpsd.gitlab.io/gpsd/AIVDM.html#_type_9_standard_sar_aircraft_position_report -> Amazing resource containing a breakdown of each AIS message type.
