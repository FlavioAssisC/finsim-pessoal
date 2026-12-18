//
//  CreditoHabitacaoView.swift
//  FinSim
//

// Este ficheiro tem SÓ o ecrã. As contas estão em CalculadoraCredito.swift
import SwiftUI
import Charts   // para o gráfico circular

struct CreditoHabitacaoView: View {

    // MARK: - Dados escolhidos pelo utilizador
    // @State: quando o valor muda, o ecrã é desenhado outra vez
    @State private var valorImovel: Double = 250000
    @State private var entrada: Double = 20          // em %
    @State private var anos: Int = 30
    @State private var taxaVariavel: Bool = true     // true = variável, false = fixa
    @State private var tanFixa: Double = 3.5
    @State private var euribor: Double = 3.0
    @State private var spread: Double = 0.9
    @State private var rendimento: Double = 0        // opcional (0 = não preenchido)

    // Serve para saber se o teclado está aberto e poder fechá-lo
    @FocusState private var tecladoAberto: Bool

    // MARK: - Valores calculados
    // Não se guardam: são recalculados sempre que os dados mudam

    var taxaAnual: Double {
        if taxaVariavel {
            return euribor + spread
        } else {
            return tanFixa
        }
    }

    var capital: Double {
        CalculadoraCredito.capital(valorImovel: valorImovel, percentagemEntrada: entrada)
    }

    var prestacao: Double {
        CalculadoraCredito.prestacaoMensal(capital: capital, taxaAnual: taxaAnual, anos: anos)
    }

    var mtic: Double {
        CalculadoraCredito.mtic(prestacao: prestacao, anos: anos)
    }

    var totalJuros: Double {
        mtic - capital
    }

    var taxaEsforco: Double {
        CalculadoraCredito.taxaEsforco(prestacao: prestacao, rendimento: rendimento)
    }

    // Verde abaixo de 30, amarelo de 30 a 40, vermelho acima de 40
    var corEsforco: Color {
        if taxaEsforco < 30 {
            return .green
        } else if taxaEsforco <= 40 {
            return .yellow
        } else {
            return .red
        }
    }

    // MARK: - Ecrã
    // O body está dividido em secções para ser fácil encontrar cada parte
    var body: some View {
        Form {
            secaoDestaque
            secaoImovel
            secaoPrazo
            secaoTaxa
            secaoGrafico
            secaoResumo
            secaoEsforco
        }
        .navigationTitle("Crédito Habitação")
        .toolbar {
            // Botão OK por cima do teclado numérico (ele não tem "Enter")
            ToolbarItemGroup(placement: .keyboard) {
                Spacer()
                Button("OK") {
                    tecladoAberto = false
                }
            }
        }
    }

    // Cartão com a prestação em grande
    private var secaoDestaque: some View {
        Section {
            VStack(spacing: 8) {
                Text("Prestação mensal")
                    .font(.subheadline)
                Text(euros(prestacao))
                    .font(.system(size: 40, weight: .bold))
                Text("MTIC: \(euros(mtic))")
                    .font(.footnote)
            }
            .frame(maxWidth: .infinity)   // ocupa a largura toda (fica centrado)
            .padding(.vertical, 12)
            .foregroundStyle(.white)
        }
        .listRowBackground(Color.blue)
    }

    // Valor do imóvel e entrada
    private var secaoImovel: some View {
        Section("Imóvel") {
            HStack {
                Text("Valor (€)")
                // O $ liga o campo à variável nos dois sentidos (Binding)
                TextField("Valor", value: $valorImovel, format: .number)
                    .keyboardType(.decimalPad)
                    .multilineTextAlignment(.trailing)
                    .focused($tecladoAberto)
            }
            Slider(value: $valorImovel, in: 50000...1000000, step: 5000)

            Text("Entrada: \(Int(entrada))% - \(euros(valorImovel - capital))")
            Slider(value: $entrada, in: 10...80, step: 5)
            Text("A pedir ao banco: \(euros(capital))")
                .bold()
        }
    }

    private var secaoPrazo: some View {
        Section("Prazo") {
            Stepper("\(anos) anos", value: $anos, in: 5...40)
        }
    }

    private var secaoTaxa: some View {
        Section("Taxa de juro") {
            Picker("Tipo de taxa", selection: $taxaVariavel) {
                Text("Taxa Variável").tag(true)
                Text("Taxa Fixa").tag(false)
            }
            .pickerStyle(.segmented)

            // Mostra campos diferentes conforme o tipo de taxa
            if taxaVariavel {
                Text("Euribor: \(percentagem(euribor))")
                Slider(value: $euribor, in: 0...6, step: 0.05)
                Text("Spread: \(percentagem(spread))")
                Slider(value: $spread, in: 0...3, step: 0.05)
            } else {
                Text("TAN Fixa: \(percentagem(tanFixa))")
                Slider(value: $tanFixa, in: 0...8, step: 0.05)
            }

            Text("Taxa final: \(percentagem(taxaAnual))")
                .bold()
        }
    }

    // Gráfico circular: capital vs juros
    private var secaoGrafico: some View {
        Section("Para onde vai o dinheiro") {
            Chart {
                SectorMark(angle: .value("Euros", capital), innerRadius: .ratio(0.6))
                    .foregroundStyle(by: .value("Tipo", "Capital"))
                SectorMark(angle: .value("Euros", totalJuros), innerRadius: .ratio(0.6))
                    .foregroundStyle(by: .value("Tipo", "Juros"))
            }
            .frame(height: 220)
        }
    }

    private var secaoResumo: some View {
        Section("Resumo") {
            LabeledContent("Valor financiado", value: euros(capital))
            LabeledContent("Total de juros", value: euros(totalJuros))
            LabeledContent("Peso dos juros", value: percentagem(mtic > 0 ? totalJuros / mtic * 100 : 0))
        }
    }

    private var secaoEsforco: some View {
        Section("Taxa de esforço (opcional)") {
            HStack {
                Text("Rendimento mensal (€)")
                TextField("0", value: $rendimento, format: .number)
                    .keyboardType(.decimalPad)
                    .multilineTextAlignment(.trailing)
                    .focused($tecladoAberto)
            }

            // Só aparece se o utilizador escrever um rendimento
            if rendimento > 0 {
                HStack {
                    Circle()
                        .fill(corEsforco)
                        .frame(width: 16, height: 16)
                    Text("Taxa de esforço: \(percentagem(taxaEsforco))")
                }
            }
        }
    }

    // MARK: - Formatação de texto
    private func euros(_ valor: Double) -> String {
        valor.formatted(.currency(code: "EUR"))
    }

    private func percentagem(_ valor: Double) -> String {
        String(format: "%.2f%%", valor)
    }
}

// Pré-visualização no Xcode
#Preview {
    NavigationStack {
        CreditoHabitacaoView()
    }
}
