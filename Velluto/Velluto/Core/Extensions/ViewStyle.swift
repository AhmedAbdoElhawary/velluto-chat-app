//
//  ViewStyle.swift
//  Velluto
//
//  Created by ahmed elhawary on 15/12/2026.
//

import SwiftUI
import VellutoKit

extension View {
    func sheetStyle() -> some View {
        tint(.vAccent)
            .presentationDetents([.large])
            .presentationDragIndicator(.visible)
            .presentationCornerRadius(VRadius.sheet)
            .presentationBackground(.vSurface)
    }

    func plainRow() -> some View {
        listRowSeparator(.hidden)
            .listRowInsets(EdgeInsets())
            .listRowBackground(Color.clear)
    }
}
