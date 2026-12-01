//
//  MainView.swift
//  epicpwn
//
//  Created by 블슈 on 11/30/26.
//
import SwiftUI

struct TestView: View {
    @State private var InjectTest: String = ""
    @State private var ViewFile: Bool = false
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Spacer().frame(height: 24)
            Button("Test Inject") {
                let injectResult = spawnWithInjection("/Applications/Preferences.app/Preferences", "/var/jb/usr/lib/libellekit.dylib:/var/jb/usr/lib/TweakInject/TestTweak.dylib")
            }
            Spacer().frame(height: 24)
            Button("View File") {
                ViewFile = true
            }
            Text(ViewFile ? checkJailbreakStatus() : "")
            .navigationTitle("test")
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .padding()
    }
    func checkJailbreakStatus() -> String {
        let fm = FileManager.default
        let pathsToCheck = [
            "/var/jb/usr/libexec/ep1cd",
            "/var/jb/usr/lib/libellekit.dylib",
            "/var/jb/usr/lib/TweakInject/TestTweak.dylib",
            "/var/jb/Library/LaunchDaemons/com.blshu.ep1cd.plist",
            "/var/jb/tmp/ep1cd.log",
            "/var/jb/tmp/ep1cd.err",
            "/var/jb/tmp/tweak_loaded.txt"
        ]
        
        var report: [String] = []
        for path in pathsToCheck {
            let exists = fm.fileExists(atPath: path)
            report.append("\(exists ? "✅" : "❌") \(path)")
        }
        
        if let logText = try? String(contentsOfFile: "/var/jb/tmp/tweak_loaded.txt", encoding: .utf8) {
            report.append("\n--- tweak_loaded.txt ---\n\(logText)")
        }
        if let daemonLog = try? String(contentsOfFile: "/var/jb/tmp/ep1cd.log", encoding: .utf8) {
            report.append("\n--- ep1cd.log ---\n\(daemonLog)")
        }
        return report.joined(separator: "\n")
    }
}
