//
//  ContentView.swift
//  LiteNote
//
//  Created by Will Mortimer on 8/30/25.
//

import SwiftUI

struct ContentView: View {
    var body: some View {
        VStack {
            Text("LiteNote")
                .font(.title)
            Text("Use Option+/ to open the scratch pad")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .padding()
    }
}
