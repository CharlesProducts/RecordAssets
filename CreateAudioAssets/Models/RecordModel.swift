//
//  RecordModel.swift
//  CreateAudioAssets
//
//  Created by Charles de PLUVIÉ on 28/01/2024.
//

import Foundation
import AVFoundation
import Zip

final class RecordModel : NSObject, AVAudioPlayerDelegate, ObservableObject {
    
    @Published var isRecording : Bool = false
    @Published var isPlaying : Bool = false
    @Published var currentTextToRecord : String = ""
    @Published var isLoading : Bool = false
    
    
    public var audioFilenames: [String:URL] = [:]
    
    private var audioRecorder: AVAudioRecorder?
    private var audioPlayer: AVAudioPlayer?
    private var isSetupForRecord : Bool = false
    
    
    private let settings = [
        AVFormatIDKey: Int(kAudioFormatMPEG4AAC),
        AVSampleRateKey: 48000,
        AVNumberOfChannelsKey: 1,
        AVEncoderAudioQualityKey: AVAudioQuality.high.rawValue
    ]
    
    private let documentsDirectory = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
    
    // Record audio - - -
    
    /// Public functions
    public func currentTextToRecordIsDone() -> Bool {
        if self.audioFilenames[self.currentTextToRecord] != nil && self.isRecording == false {
            return true
        } else {
            return false
        }
    }
    
    public func deleteRecord() {
        if let fileURL = audioFilenames[currentTextToRecord] {
            if let index = audioFilenames.firstIndex(where: {$0.value == fileURL}) {
                do {
                    self.isLoading = true
                    try FileManager.default.removeItem(at: fileURL)
                    audioFilenames.remove(at: index)
                    print("Fichier supprimé avec succès.")
                    self.isLoading = false
                } catch {
                    self.isLoading = false
                    print("Erreur lors de la suppression du fichier: \(error)")
                }
            } else {
                print("Aucun fichier à supprimer")
            }
        }
    }
    
    public func recordButton(textToRecord: String) {
        if !self.isRecording && !self.isPlaying {
            self.startRecorder(textToRecord: textToRecord)
            self.currentTextToRecord = textToRecord
        } else {
            stopRecording()
        }
    }

    public func exportRecording(completed: @escaping (URL?) -> Void) {
        
        self.isLoading = true
        self.audioRecorder?.stop()
        self.isRecording = false
        
        do {
            let zipFilename = documentsDirectory.appendingPathComponent("TrainingData_\(UUID().uuidString).zip")
            try Zip.zipFiles(paths: Array(audioFilenames.values), zipFilePath: zipFilename, password: nil, progress: nil)
            self.isLoading = false
            completed(zipFilename) // Zip file is ready to be used.
        } catch {
            print("Error creating zip file: \(error)")
            self.isLoading = false
            completed(nil)
        }
        
    }
    
    /// Private functions
    private func setupRecorder() {
        self.isLoading = true
        let audioSession = AVAudioSession.sharedInstance()
        try? audioSession.setCategory(.record, mode: .measurement)
        try? audioSession.setActive(true, options: [.notifyOthersOnDeactivation])
        self.isSetupForRecord = true
        self.isLoading = false
    }

    private func startRecorder(textToRecord: String) {
        
        self.isLoading = true
        
        if !self.isSetupForRecord {
            self.setupRecorder()
        }
        
        let audioFilename = documentsDirectory.appendingPathComponent("\(textToRecord)_\(UUID().uuidString).m4a")
        audioFilenames[textToRecord] = audioFilename
        try? audioRecorder = AVAudioRecorder(url: audioFilename, settings: self.settings)
        self.audioRecorder?.record()
        
        self.isLoading = false
        self.isRecording = true
    }
    
    private func stopRecording() {
        self.isLoading = true
        self.audioRecorder?.stop()
        self.stopAudioSession()
        self.isLoading = false
        self.isRecording = false
    }
    
    // Listen audio - - -
    
    /// Public functions
    public func playPauseAudio() {
        if !self.isPlaying && !self.isRecording {
            if self.isSetupForRecord {
                self.setupPlayer()
            }
            self.listenAudio()
        } else {
            self.stopAudio()
        }
    }
    
    /// Private functions
    private func setupPlayer() {
        self.isLoading = true
        let audioSession = AVAudioSession.sharedInstance()
        try? audioSession.setCategory(.playback, mode: .default)
        try? audioSession.setActive(true, options: [.notifyOthersOnDeactivation])
        self.isSetupForRecord = false
        self.isLoading = false
    }
    
    internal func audioPlayerDidFinishPlaying(_ player: AVAudioPlayer, successfully flag: Bool) {
        self.stopAudio()
    }
    
    private func listenAudio() {
        self.isLoading = true
        if let url = audioFilenames[currentTextToRecord] {
            do {
                self.audioPlayer = try AVAudioPlayer(contentsOf: url)
                self.audioPlayer?.delegate = self
                self.audioPlayer?.play()
                self.isLoading = false
                self.isPlaying = true
            } catch {
                self.isLoading = false
                print("Erreur lors de la lecture du fichier audio: \(error.localizedDescription)")
            }
        }
    }
    
    private func stopAudio() {
        self.isLoading = true
        self.audioPlayer?.stop()
        self.stopAudioSession()
        self.isLoading = false
        self.isPlaying = false
    }
    
    // Both - - - - - - -
    
    /// Private functions
    private func stopAudioSession() {
        let audioSession = AVAudioSession.sharedInstance()
        try? audioSession.setActive(false)
    }
}
