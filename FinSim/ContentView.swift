//
//  ContentView.swift
//  FinSim
//

import SwiftUI

// Ecrã inicial: por agora só mostra o simulador de crédito.
// NavigationStack dá a barra de título ("Crédito Habitação").
struct ContentView: View {
    var body: some View {
        NavigationStack {
            CreditoHabitacaoView()
        }
    }
}

#Preview {
    ContentView()
}
