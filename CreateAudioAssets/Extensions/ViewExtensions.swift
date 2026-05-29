//
//  ViewExtensions.swift
//  CreateAudioAssets
//
//  Created by Charles de PLUVIÉ on 29/01/2024.
//

import SwiftUI

extension View {
    func disableWithOpacity(_ condition:Bool) -> some View {
        self
            .disabled(condition)
            .opacity(condition ? 0.4 : 1)
    }
}
