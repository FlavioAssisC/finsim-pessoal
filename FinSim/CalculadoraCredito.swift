//
//  CalculadoraCredito.swift
//  FinSim
//
//  Simulador de crédito à habitação.
//

// Este ficheiro tem SÓ as contas. Não tem nada gráfico.
import Foundation

struct CalculadoraCredito {

    // Capital = valor do imóvel menos a entrada (o que se pede ao banco)
    static func capital(valorImovel: Double, percentagemEntrada: Double) -> Double {
        let entrada = valorImovel * percentagemEntrada / 100
        return valorImovel - entrada
    }

    // Prestação mensal (fórmula das prestações constantes)
    //   P = C * i / (1 - (1 + i)^-n)
    //   C = capital, i = taxa MENSAL, n = número de meses
    static func prestacaoMensal(capital: Double, taxaAnual: Double, anos: Int) -> Double {
        let meses = Double(anos * 12)
        let taxaMensal = taxaAnual / 100 / 12   // ex: 3.6% -> 0.003

        // Se a taxa for 0, a fórmula dividia por zero
        if taxaMensal == 0 {
            return capital / meses
        }

        return capital * taxaMensal / (1 - pow(1 + taxaMensal, -meses))
    }

    // MTIC (versão simplificada) = todas as prestações somadas
    static func mtic(prestacao: Double, anos: Int) -> Double {
        return prestacao * Double(anos * 12)
    }

    // Taxa de esforço = parte do rendimento que vai para a prestação (em %)
    static func taxaEsforco(prestacao: Double, rendimento: Double) -> Double {
        // Sem rendimento não há conta a fazer
        if rendimento <= 0 {
            return 0
        }
        return prestacao / rendimento * 100
    }
}
