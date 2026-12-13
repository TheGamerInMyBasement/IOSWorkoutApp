import AVFoundation

enum Chime {
    static var players: [AVAudioPlayer] = []

    // (frequency in Hz, duration in seconds)
    static let setData = wav([(784, 0.13)])                          // one soft "do" when a set is done
    static let restData = wav([(880, 0.11), (1175, 0.17)])           // "do do" when rest is over
    static let finishData = wav([(659, 0.12), (784, 0.12), (988, 0.22)]) // little rising tune at the end

    static func wav(_ notes: [(Double, Double)]) -> Data {
        let sr = 44100.0
        var samples: [Int16] = []
        for (f, d) in notes {
            let n = Int(sr * d)
            for i in 0..<n {
                let t = Double(i) / sr
                let env = min(1.0, t / 0.008) * min(1.0, (d - t) / 0.04)
                samples.append(Int16(sin(2 * Double.pi * f * t) * env * 0.5 * 32767))
            }
            samples.append(contentsOf: [Int16](repeating: 0, count: Int(sr * 0.07)))
        }
        var data = Data()
        func u32(_ v: UInt32) { var x = v.littleEndian; data.append(Data(bytes: &x, count: 4)) }
        func u16(_ v: UInt16) { var x = v.littleEndian; data.append(Data(bytes: &x, count: 2)) }
        let byteCount = UInt32(samples.count * 2)
        data.append("RIFF".data(using: .ascii)!); u32(36 + byteCount)
        data.append("WAVE".data(using: .ascii)!)
        data.append("fmt ".data(using: .ascii)!); u32(16); u16(1); u16(1); u32(44100); u32(88200); u16(2); u16(16)
        data.append("data".data(using: .ascii)!); u32(byteCount)
        for s in samples { var x = s.littleEndian; data.append(Data(bytes: &x, count: 2)) }
        return data
    }

    static func play(_ d: Data) {
        do {
            let session = AVAudioSession.sharedInstance()
            try session.setCategory(.playback, options: [.mixWithOthers])
            try session.setActive(true)
            let p = try AVAudioPlayer(data: d)
            players = [p]
            p.volume = 1
            p.play()
        } catch {}
    }
}
