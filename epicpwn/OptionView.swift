//
//  MainView.swift
//  epicpwn
//
//  Created by 블슈 on 11/30/26.
//
import SwiftUI

struct OptionView: View {
    @State private var Jailbreaked: Bool = false
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Spacer().frame(height: 24)
            Button("Jailbreak") {
                Jailbreaked = true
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
                            .navigationTitle("options")
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .padding()
    }
}
