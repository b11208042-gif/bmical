//
//  ContentView.swift
//  bmical
//
//  Created by 蘇昱齊 on 2025/12/29.
//  Refined by Gemini
//

import SwiftUI

struct ContentView: View {
    @State private var heightCm: String = ""
    @State private var weightKg: String = ""
    @FocusState private var focusedField: Field?

    enum Field {
        case height, weight
    }

    // MARK: - 計算邏輯
    private var bmi: Double? {
        guard
            let h = Double(heightCm),
            let w = Double(weightKg),
            h > 0, w > 0
        else { return nil }

        let hm = h / 100.0
        return w / (hm * hm)
    }

    private var category: String {
        guard let b = bmi else { return "等待輸入..." }
        switch b {
        case ..<18.5: return "體重偏輕"
        case 18.5..<24.0: return "標準身材"
        case 24.0..<27.0: return "過重"
        case 27.0..<30.0: return "輕度肥胖"
        case 30.0..<35.0: return "中度肥胖"
        default: return "重度肥胖"
        }
    }

    // 根據 BMI 狀態回傳對應顏色
    private var statusColor: Color {
        guard let b = bmi else { return .gray.opacity(0.3) }
        switch b {
        case ..<18.5: return .blue        // 偏瘦
        case 18.5..<24.0: return .green   // 正常
        case 24.0..<27.0: return .orange  // 過重
        default: return .red              // 肥胖
        }
    }

    var body: some View {
        NavigationStack {
            ZStack {
                // 背景色
                Color(uiColor: .systemGroupedBackground)
                    .ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 24) {
                        
                        // 1. 結果顯示卡片 (Result Card)
                        VStack(spacing: 10) {
                            Text(bmi != nil ? String(format: "%.1f", bmi!) : "BMI")
                                .font(.system(size: 70, weight: .bold, design: .rounded))
                                .contentTransition(.numericText()) // iOS 16+ 數字滾動效果
                            
                            Text(category)
                                .font(.title3.bold())
                                .foregroundStyle(.white.opacity(0.9))
                                .padding(.horizontal, 16)
                                .padding(.vertical, 6)
                                .background(.white.opacity(0.2))
                                .clipShape(Capsule())
                        }
                        .frame(maxWidth: .infinity)
                        .frame(height: 220)
                        .background(
                            RoundedRectangle(cornerRadius: 24)
                                .fill(statusColor.gradient) // 使用漸層
                                .shadow(color: statusColor.opacity(0.4), radius: 10, x: 0, y: 10)
                        )
                        .animation(.spring(response: 0.5, dampingFraction: 0.7), value: bmi) // 加入彈性動畫
                        .padding(.horizontal)

                        // 2. 輸入區塊 (Input Section)
                        VStack(spacing: 20) {
                            inputRow(title: "身高", icon: "ruler", unit: "cm", text: $heightCm, field: .height)
                            
                            Divider()
                            
                            inputRow(title: "體重", icon: "scalemass", unit: "kg", text: $weightKg, field: .weight)
                        }
                        .padding(24)
                        .background(.white)
                        .clipShape(RoundedRectangle(cornerRadius: 20))
                        .shadow(color: .black.opacity(0.05), radius: 5, x: 0, y: 2)
                        .padding(.horizontal)

                        // 3. 按鈕區 (Action Buttons)
                        HStack(spacing: 16) {
                            Button(role: .destructive) {
                                withAnimation {
                                    heightCm = ""
                                    weightKg = ""
                                    focusedField = nil
                                }
                            } label: {
                                HStack {
                                    Image(systemName: "trash")
                                    Text("清除")
                                }
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(Color.red.opacity(0.1))
                                .foregroundStyle(.red)
                                .clipShape(RoundedRectangle(cornerRadius: 12))
                            }

                            Button {
                                focusedField = nil
                            } label: {
                                HStack {
                                    Image(systemName: "keyboard.chevron.compact.down")
                                    Text("完成")
                                }
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(Color.blue)
                                .foregroundStyle(.white)
                                .clipShape(RoundedRectangle(cornerRadius: 12))
                                .shadow(color: .blue.opacity(0.3), radius: 5, y: 3)
                            }
                        }
                        .padding(.horizontal)
                        
                        Text("公式：BMI = 體重(kg) / 身高(m)²")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                            .padding(.top)

                    } // End VStack
                    .padding(.top, 10)
                }
            }
            .navigationTitle("BMI 計算器")
            .navigationBarTitleDisplayMode(.inline)
            // 點擊空白處收鍵盤
            .onTapGesture {
                focusedField = nil
            }
        }
    }
    
    // 抽離輸入列組件，讓程式碼更乾淨
    @ViewBuilder
    private func inputRow(title: String, icon: String, unit: String, text: Binding<String>, field: Field) -> some View {
        HStack(spacing: 15) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundStyle(.secondary)
                .frame(width: 30)
            
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                
                TextField("0", text: text)
                    .font(.title3)
                    .keyboardType(.decimalPad)
                    .focused($focusedField, equals: field)
            }
            
            Text(unit)
                .font(.headline)
                .foregroundStyle(.secondary)
        }
    }
}

#Preview {
    ContentView()
}
