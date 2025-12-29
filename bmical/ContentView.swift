//
//  ContentView.swift
//  MortgageCal
//
//  Created by 蘇昱齊 on 2025/12/29.
//  Refined by Gemini (Fintech Style)
//

import SwiftUI

struct ContentView: View {
    // MARK: - 狀態變數
    @State private var loanAmountWan: String = "1000" // 預設 1000 萬
    @State private var interestRate: String = "2.185" // 預設新青安或一般房貸利率
    @State private var years: Double = 30             // 預設 30 年
    @FocusState private var focusedField: Field?

    enum Field {
        case amount, rate
    }

    // MARK: - 計算邏輯 (本息平均攤還)
    // 每月應付本息金額之平均攤還率 ＝ {[(1＋月利率)^月數]×月利率}÷{[(1＋月利率)^月數]－1}
    
    private var calculationResult: (monthlyPay: Int, totalPay: Int, totalInterest: Int)? {
        guard
            let amountWan = Double(loanAmountWan),
            let ratePercent = Double(interestRate),
            amountWan > 0, ratePercent > 0
        else { return nil }

        let principal = amountWan * 10000 // 換算成元
        let monthlyRate = (ratePercent / 100) / 12
        let totalMonths = years * 12
        
        // 核心公式
        let x = pow(1 + monthlyRate, totalMonths)
        let monthlyPayment = (principal * x * monthlyRate) / (x - 1)
        
        let totalPayment = monthlyPayment * totalMonths
        let totalInterest = totalPayment - principal
        
        return (
            monthlyPay: Int(monthlyPayment),
            totalPay: Int(totalPayment),
            totalInterest: Int(totalInterest)
        )
    }

    // MARK: - 介面
    var body: some View {
        NavigationStack {
            ZStack {
                // 背景：深色金融質感或淺灰
                Color(uiColor: .systemGroupedBackground)
                    .ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 24) {
                        
                        // 1. 結果卡片 (Result Card)
                        resultCard
                        
                        // 2. 輸入區 (Input Section)
                        inputSection

                        // 3. 詳細數據 (Breakdown)
                        if let result = calculationResult {
                            breakdownView(result: result)
                        }
                        
                        Spacer()
                    }
                    .padding(.top)
                }
            }
            .navigationTitle("房貸試算")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItemGroup(placement: .keyboard) {
                    Spacer()
                    Button("完成") { focusedField = nil }
                }
            }
            .onTapGesture { focusedField = nil }
        }
    }
    
    // MARK: - Subviews (將畫面拆解，比較好管理)
    
    private var resultCard: some View {
        VStack(spacing: 12) {
            Text("每月應繳金額")
                .font(.headline)
                .foregroundStyle(.white.opacity(0.8))
            
            HStack(alignment: .firstTextBaseline, spacing: 4) {
                Text("$")
                    .font(.title2)
                    .foregroundStyle(.white.opacity(0.8))
                
                Text(calculationResult != nil ? "\(calculationResult!.monthlyPay.formatted())" : "---")
                    .font(.system(size: 48, weight: .bold, design: .rounded))
                    .contentTransition(.numericText()) // 滾動效果
                    .foregroundStyle(.white)
            }
            
            Text("本息平均攤還 (無寬限期)")
                .font(.caption)
                .foregroundStyle(.white.opacity(0.6))
                .padding(.horizontal, 12)
                .padding(.vertical, 4)
                .background(.white.opacity(0.1))
                .clipShape(Capsule())
        }
        .frame(maxWidth: .infinity)
        .frame(height: 200)
        .background(
            RoundedRectangle(cornerRadius: 24)
                .fill(LinearGradient(colors: [Color(hex: 0x11998e), Color(hex: 0x38ef7d)], startPoint: .topLeading, endPoint: .bottomTrailing)) // 漸層綠色 (代表金錢)
                .shadow(color: Color(hex: 0x11998e).opacity(0.4), radius: 10, y: 10)
        )
        .padding(.horizontal)
        .animation(.spring, value: calculationResult?.monthlyPay)
    }
    
    private var inputSection: some View {
        VStack(spacing: 20) {
            // 貸款金額
            inputRow(title: "貸款總額", unit: "萬元", text: $loanAmountWan, field: .amount, icon: "dollarsign.circle.fill", color: .green)
            
            Divider()
            
            // 年利率
            inputRow(title: "年利率", unit: "%", text: $interestRate, field: .rate, icon: "percent", color: .orange)
            
            Divider()
            
            // 貸款年限 (用 Slider 比較好操作)
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Label("貸款年限", systemImage: "calendar")
                        .font(.subheadline)
                        .foregroundStyle(.blue)
                    Spacer()
                    Text("\(Int(years)) 年")
                        .font(.headline)
                        .monospacedDigit()
                }
                
                Slider(value: $years, in: 10...40, step: 1) {
                    Text("Years")
                } minimumValueLabel: {
                    Text("10").font(.caption)
                } maximumValueLabel: {
                    Text("40").font(.caption)
                }
                .tint(.blue)
            }
        }
        .padding(24)
        .background(.white)
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .shadow(color: .black.opacity(0.05), radius: 5, y: 2)
        .padding(.horizontal)
    }
    
    private func breakdownView(result: (monthlyPay: Int, totalPay: Int, totalInterest: Int)) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("費用分析")
                .font(.headline)
                .foregroundStyle(.secondary)
            
            // 視覺化比例條 (Visual Bar)
            GeometryReader { geo in
                let total = Double(result.totalPay)
                let principalRatio = (Double(result.totalPay - result.totalInterest) / total)
                
                HStack(spacing: 0) {
                    // 本金部分
                    Rectangle()
                        .fill(Color.blue.gradient)
                        .frame(width: geo.size.width * principalRatio)
                    // 利息部分
                    Rectangle()
                        .fill(Color.red.gradient)
                        .frame(width: geo.size.width * (1 - principalRatio))
                }
                .clipShape(RoundedRectangle(cornerRadius: 8))
            }
            .frame(height: 12)
            
            // 數據列
            VStack(spacing: 12) {
                dataRow(label: "房屋本金", value: result.totalPay - result.totalInterest, color: .blue)
                dataRow(label: "總利息支出", value: result.totalInterest, color: .red)
                Divider()
                dataRow(label: "總還款金額", value: result.totalPay, color: .primary, isBold: true)
            }
        }
        .padding(24)
        .background(.white)
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .padding(.horizontal)
        .transition(.move(edge: .bottom).combined(with: .opacity))
    }
    
    // MARK: - Helper Views
    
    // 輸入列組件
    private func inputRow(title: String, unit: String, text: Binding<String>, field: Field, icon: String, color: Color) -> some View {
        HStack {
            Image(systemName: icon)
                .foregroundStyle(color)
                .font(.title2)
                .frame(width: 30)
            
            Text(title)
                .font(.subheadline)
                .foregroundStyle(.secondary)
            
            Spacer()
            
            TextField("0", text: text)
                .multilineTextAlignment(.trailing)
                .keyboardType(.decimalPad)
                .font(.title3.bold())
                .focused($focusedField, equals: field)
                .frame(width: 100)
            
            Text(unit)
                .font(.subheadline)
                .fontWeight(.medium)
        }
    }
    
    // 數據列組件
    private func dataRow(label: String, value: Int, color: Color, isBold: Bool = false) -> some View {
        HStack {
            Circle()
                .fill(color)
                .frame(width: 8, height: 8)
                .opacity(isBold ? 0 : 1) // 總金額不需要圓點
            
            Text(label)
                .font(isBold ? .headline : .subheadline)
                .foregroundStyle(.secondary)
            
            Spacer()
            
            Text("$\(value.formatted())")
                .font(isBold ? .title3.bold() : .body)
                .foregroundStyle(color)
        }
    }
}

// 擴充功能：方便使用 Hex 顏色
extension Color {
    init(hex: UInt, alpha: Double = 1) {
        self.init(
            .sRGB,
            red: Double((hex >> 16) & 0xff) / 255,
            green: Double((hex >> 08) & 0xff) / 255,
            blue: Double((hex >> 00) & 0xff) / 255,
            opacity: alpha
        )
    }
}

#Preview {
    ContentView()
}
