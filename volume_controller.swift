#!/usr/bin/env swift

import Foundation
import CoreAudio

func getDefaultOutputDevice() -> AudioDeviceID? {
    var deviceID = AudioDeviceID()
    var size = UInt32(MemoryLayout<AudioDeviceID>.size)
    var address = AudioObjectPropertyAddress(
        mSelector: kAudioHardwarePropertyDefaultOutputDevice,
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

func setOutputVolume(volume: Float32) -> Bool {
    guard let deviceID = getDefaultOutputDevice() else {
        print("Could not get default output device.")
        return false
    }

    var successCount = 0
    let channels = [0, 1, 2]
    
    for channel in channels {
        var address = AudioObjectPropertyAddress(
            mSelector: kAudioDevicePropertyVolumeScalar,
            mScope: kAudioDevicePropertyScopeOutput,
            mElement: UInt32(channel)
        )
        
        if AudioObjectHasProperty(deviceID, &address) {
            var vol = min(max(volume, 0.0), 1.0)
            let status = AudioObjectSetPropertyData(
                deviceID,
                &address,
                0,
                nil,
                UInt32(MemoryLayout<Float32>.size),
                &vol
            )
            
            if status == noErr {
                successCount += 1
            }
        }
    }
    
    if successCount > 0 {
        print("Output volume set to \(Int(volume * 100))%")
        return true
    } else {
        print("Failed to set output volume.")
        return false
    }
}

func setInputVolume(volume: Int) -> Bool {
    let script = "set volume input volume \(volume)"
    let task = Process()
    task.launchPath = "/usr/bin/osascript"
    task.arguments = ["-e", script]
    
    task.launch()
    task.waitUntilExit()
    
    if task.terminationStatus == 0 {
        print("Input volume set to \(volume)%")
        return true
    } else {
        print("Failed to set input volume")
        return false
    }
}

func resetVolumes() {
    print("Resetting volumes to default...")
    let outputSuccess = setOutputVolume(volume: 0.56)
    let inputSuccess = setInputVolume(volume: 50)
    
    if outputSuccess && inputSuccess {
        print("Successfully reset volumes: Output=56%, Input=50%")
    } else if outputSuccess && !inputSuccess {
        print("Output volume reset to 56%, but failed to reset input volume")
    } else if !outputSuccess && inputSuccess {
        print("Input volume reset to 50%, but failed to reset output volume")
    } else {
        print("Failed to reset both volumes")
    }
}

func showUsage() {
    print("""
    macOS Volume Controller
    
    Usage:
      volume_controller reset               - Reset to default (output=56%, input=50%)
      volume_controller set <output> <input> - Set custom volumes (0-100)
      volume_controller output <value>       - Set only output volume (0-100)
      volume_controller input <value>        - Set only input volume (0-100)
      volume_controller help                - Show this help message
    
    Examples:
      volume_controller reset
      volume_controller set 70 60
      volume_controller output 80
      volume_controller input 40
    """)
}

let args = CommandLine.arguments

if args.count < 2 {
    showUsage()
    exit(1)
}

switch args[1].lowercased() {
case "reset":
    resetVolumes()
    
case "set":
    if args.count != 4 {
        print("Error: 'set' requires two values (output and input)")
        showUsage()
        exit(1)
    }
    
    guard let outputPercent = Float32(args[2]),
          let inputPercent = Int(args[3]) else {
        print("Error: Invalid volume values. Please use numbers between 0-100")
        exit(1)
    }
    
    if outputPercent < 0 || outputPercent > 100 || inputPercent < 0 || inputPercent > 100 {
        print("Error: Volume values must be between 0 and 100")
        exit(1)
    }
    
    _ = setOutputVolume(volume: outputPercent / 100.0)
    _ = setInputVolume(volume: inputPercent)
    
case "output":
    if args.count != 3 {
        print("Error: 'output' requires one value")
        showUsage()
        exit(1)
    }
    
    guard let percent = Float32(args[2]) else {
        print("Error: Invalid volume value. Please use a number between 0-100")
        exit(1)
    }
    
    if percent < 0 || percent > 100 {
        print("Error: Volume value must be between 0 and 100")
        exit(1)
    }
    
    _ = setOutputVolume(volume: percent / 100.0)
    
case "input":
    if args.count != 3 {
        print("Error: 'input' requires one value")
        showUsage()
        exit(1)
    }
    
    guard let percent = Int(args[2]) else {
        print("Error: Invalid volume value. Please use a number between 0-100")
        exit(1)
    }
    
    if percent < 0 || percent > 100 {
        print("Error: Volume value must be between 0 and 100")
        exit(1)
    }
    
    _ = setInputVolume(volume: percent)
    
case "help", "-h", "--help":
    showUsage()
    
default:
    print("Error: Unknown command '\(args[1])'")
    showUsage()
    exit(1)
}