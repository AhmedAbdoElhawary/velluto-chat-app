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
extension Binding where Value == Bool {
    /// an alert has no item version like a sheet has
    init<Item: Sendable>(presenting item: Binding<Item?>) {
        self.init { item.wrappedValue != nil } set: { if !$0 { item.wrappedValue = nil } }
    }
}