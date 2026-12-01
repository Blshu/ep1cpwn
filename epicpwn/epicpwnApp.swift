import SwiftUI

@main
struct epicpwnApp: App {
    init() {
        // 루트 권한(--jailbreak 인자)으로 호출된 경우 UI를 띄우지 않고 백엔드 작업만 수행 후 종료
        if CommandLine.arguments.contains("--jailbreak") {
            // 현재 실제 UID 확인용
            let uid = getuid()
            let result = DaemonManager.installAndStartDaemon()
            switch result {
            case .success(let msg):
                try? "[UID:\(uid)] \(msg)".write(toFile: "/tmp/ep1cpwn_err.txt", atomically: true, encoding: .utf8)
                exit(0)
            case .failure(let err):
                try? "[UID:\(uid)] \(err.localizedDescription)".write(toFile: "/tmp/ep1cpwn_err.txt", atomically: true, encoding: .utf8)
                exit(1)
            }
        }
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}
