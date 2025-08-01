import Foundation
import CoreAudio

func getDefaultInputDevice() -> AudioDeviceID? {
    var deviceID = AudioDeviceID()
    var size = UInt32(MemoryLayout<AudioDeviceID>.size)
    var address = AudioObjectPropertyAddress(
        mSelector: kAudioHardwarePropertyDefaultInputDevice,
        mScope: kAudioObjectPropertyScopeGlobal,
        mElement: kAudioObjectPropertyElementMain
    )

    let status = AudioObjectGetPropertyData(
        AudioObjectID(kAudioObjectSystemObject),
        &address,
        0,
        nil,
        &size,
        &deviceID
    )
    return (status == noErr) ? deviceID : nil
}

func setInputVolume(volume: Float32) {
    guard let deviceID = getDefaultInputDevice() else {
        print("Could not get default input device.")
        return
    }

    var address = AudioObjectPropertyAddress(
        mSelector: kAudioDevicePropertyVolumeScalar,
        mScope: kAudioDevicePropertyScopeInput,
        mElement: kAudioObjectPropertyElementMain
    )

    var vol = min(max(volume, 0.0), 1.0) // Clamp volume between 0.0 and 1.0
    let status = AudioObjectSetPropertyData(
        deviceID,
        &address,
        0,
        nil,
        UInt32(MemoryLayout<Float32>.size),
        &vol
    )

    if status == noErr {
        print("Input volume set to \(Int(vol * 100))%")
    } else {
        print("Failed to set input volume.")
    }
}

// Read command-line argument
if CommandLine.arguments.count != 2 {
    print("Usage: set_input_volume.swift [0-100]")
    exit(1)
}

if let percent = Float32(CommandLine.arguments[1]) {
    setInputVolume(volume: percent / 100.0)
} else {
    print("Invalid number.")
}


