//
//  TextToRecord.swift
//  CreateAudioAssets
//
//  Created by Charles de PLUVIÉ on 29/01/2024.
//

import Foundation

final class TextToRecord : ObservableObject {
    
    // MARK: Data properties
    @Published var curentIndex : Int = 0
    @Published var currentText : String = ""
    
    private var audioNameListToSave : [String] {
        let rows = 1...8
        let columns = "ABCDEFGH"
        let rank = columns.flatMap { column -> [String] in
            rows.map { row -> String in
                "\(column)\(row)"
            }
        }
        
        let piece = ["pawn", "bishop", "horse", "knight", "rook", "reindeer", "king"]
        let extra = ["on", "takes", "eats", "toward"]
        
        return rank + piece + extra
    }
    
    init() {
        currentText = audioNameListToSave[0]
    }
    
    // MARK: Functions
    public func nextText() {
        if curentIndex < (audioNameListToSave.count - 1) {
            self.curentIndex += 1
        } else {
            self.curentIndex = 0
        }
        self.currentText = audioNameListToSave[curentIndex]
    }
    
    public func previousText() {
        if curentIndex == 0 {
            self.curentIndex = (audioNameListToSave.count - 1)
        } else {
            self.curentIndex -= 1
        }
        self.currentText = audioNameListToSave[curentIndex]
    }
    
}
