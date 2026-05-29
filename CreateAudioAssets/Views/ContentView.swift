//
//  ContentView.swift
//  CreateAudioAssets
//
//  Created by Charles de PLUVIÉ on 28/01/2024.
//

import SwiftUI

struct ContentView: View {
    
    // MARK: Data properties
    @StateObject var textToRecord = TextToRecord()
    @StateObject var recordModel = RecordModel()
    
    // MARK: View properties
    @State private var fileExporterIsPresented : Bool = false
    @State private var zipFilUrl : URL?
    
    var body: some View {
        VStack {
            header()
                .padding(.top, 10)
            
            Text(self.textToRecord.currentText)
                .font(.title)
                .fontWeight(.bold)
                .foregroundStyle(self.recordModel.currentTextToRecordIsDone() ? .green : .gray)
                .padding(.top, 150)
            
            if self.recordModel.audioFilenames.count > 0 {
                exportButton()
                    .padding(.top, 50)
            }
            
            Spacer()
        
            HStack (alignment: .center) {
                Button(action: {
                    if !self.recordModel.isPlaying && !self.recordModel.isRecording {
                        textToRecord.previousText()
                        self.recordModel.currentTextToRecord = self.textToRecord.currentText
                    }
                }, label: {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 25))
                        .foregroundStyle(Color.black)
                })
                
                Text("Liste d'éléments")
                    .padding(.horizontal, 40)
                
                Button(action: {
                    if !self.recordModel.isPlaying && !self.recordModel.isRecording {
                        textToRecord.nextText()
                        self.recordModel.currentTextToRecord = self.textToRecord.currentText
                    }
                }, label: {
                    Image(systemName: "chevron.right")
                        .font(.system(size: 25))
                        .foregroundStyle(Color.black)
                })
            }
            .padding(.bottom, 30)
            
            // Bottom bar
            HStack(alignment: .center) {
                playPauseButton()
                    .padding(.leading, 40)
                
                Spacer()
                
                recordButton()
                
                Spacer()
                
                deleteButton()
                    .padding(.trailing, 40)
            }
            .padding(.vertical, 10)
            .padding(.horizontal, 5)
            .frame(maxWidth: .infinity, alignment: .center)
            .background {
                RoundedRectangle(cornerRadius: 25.0)
                    .foregroundStyle(Color.black.opacity(0.05))
            }
        }
        .padding()
        .blur(radius: self.recordModel.isLoading ? 3.0 : 0)
        .overlay {
            if self.recordModel.isLoading {
                ZStack {
                    ProgressView()
                }
            }
        }
        .fileMover(isPresented: $fileExporterIsPresented, file: self.zipFilUrl) { result in
            switch result {
            case .success(let file):
                print(file.absoluteString)
            case .failure(let error):
                print(error.localizedDescription)
            }
        }
    }
    
    @ViewBuilder
    private func header() -> some View {
        HStack(alignment: .center) {
            Text("Enregistrer le texte écrit ci-dessous :")
                .font(.title2)
                .fontWeight(.bold)
                .multilineTextAlignment(.center)
        }
    }
    
    @ViewBuilder
    private func recordButton() -> some View {
        Button(action: {
            withAnimation(.easeInOut) {
                self.recordModel.recordButton(textToRecord: self.textToRecord.currentText)
            }
        }, label: {
            Image(systemName: self.recordModel.isRecording ? "stop.circle" : "record.circle")
                .font(.system(size: 50))
                .foregroundStyle(Color.red)
        })
        .disableWithOpacity(self.recordModel.currentTextToRecordIsDone())
    }
    
    @ViewBuilder
    private func playPauseButton() -> some View {
        Button(action: {
            withAnimation(.easeInOut) {
                self.recordModel.playPauseAudio()
            }
        }, label: {
            Image(systemName: self.recordModel.isPlaying ? "pause.circle" : "play.circle")
                .font(.system(size: 40))
                .foregroundStyle(Color.black)
        })
        .disableWithOpacity(!self.recordModel.currentTextToRecordIsDone())
    }
    
    @ViewBuilder
    private func deleteButton() -> some View {
        Button(action: {
            self.recordModel.deleteRecord()
        }, label: {
            Image(systemName: "delete.left")
                .font(.system(size: 35))
                .foregroundStyle(Color.black)
        })
        .disableWithOpacity(!self.recordModel.currentTextToRecordIsDone())
    }
    
    @ViewBuilder
    private func exportButton() -> some View {
        Button(action: {
            self.recordModel.exportRecording { url in
                if let url = url {
                    self.zipFilUrl = url
                    self.fileExporterIsPresented = true
                }
            }
        }, label: {
            Text("Exporter")
                .padding(.vertical, 10)
                .padding(.horizontal, 20)
                .foregroundStyle(Color.white)
                .font(.subheadline)
                .fontWeight(.bold)
                .background {
                    RoundedRectangle(cornerRadius: 25.0)
                        .foregroundStyle(Color.green)
                }
        })
        .disableWithOpacity(self.recordModel.isRecording)
    }
}

#Preview {
    ContentView()
}
