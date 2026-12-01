//
//  ContentView.swift
//  epicpwn
//
//  Created by 블슈 on 11/30/26.
//

import SwiftUI

struct ContentView: View {
    
    @State private var Jailbreaked: Bool = false
    @State private var Errored: Bool = false
    @State private var ResultText: String = ""
    var body: some View {
        NavigationView {
            VStack(alignment: .leading, spacing: 10) {
                Spacer().frame(height: 24)
                Button("Jailbreak") {
                    Jailbreaked = true
                    runJailbreak()
                }
                Spacer().frame(height: 24)
                Button("Respring") {
                    print("WIP")
                }
                Spacer().frame(height: 24)
                Button("Restart Userspace") {
                    print("WIP")
                }
                Spacer().frame(height: 24)
                Text(Jailbreaked ? "Already Jailbreaked!" : "Not Jailbreaked!")
                                .font(.headline)
                Text(Errored ? "Error!!" : ":)")
                                .font(.headline)
                Text(ResultText)
                    .font(.headline)
                Spacer().frame(height: 24)
                NavigationLink("Options") {
                    OptionView()
                }
                NavigationLink("Test") {
                    TestView()
                }
                
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            .padding()
            .navigationTitle("ep1cpwn") // 상단 타이틀
            .navigationBarTitleDisplayMode(.inline) // 타이틀 크기 고정 (선택)
        }
        .navigationViewStyle(.stack) // iOS 15에서 단일 화면 스택 유지를 위해 필수
    }
    private func runJailbreak() {
        Errored = false
        ResultText = "Jailbreaking as root..."
        
        DispatchQueue.global(qos: .userInitiated).async {
            guard let execPath = Bundle.main.executablePath else { return }
            // 자기 자신을 uid=0 + "--jailbreak" 인자로 실행!
            let exitCode = spawnRoot(execPath, ["--jailbreak"])
            
            DispatchQueue.main.async {
                Errored = false
                let log = (try? String(contentsOfFile: "/tmp/ep1cpwn_err.txt", encoding: .utf8)) ?? "로그 없음"
                if exitCode == 0 {
                    ResultText = "성공! \(log)"
                } else {
                    ResultText = "실패(\(exitCode)): \(log)"
                    Errored = true
                }
            }
        }
    }
}
