import Foundation

class DaemonManager {
    
    /// 번들 내 ep1cd 및 dylib 복사 -> .plist 생성 -> launchd XPC 등록을 순차 실행
    static func installAndStartDaemon() -> Result<String, Error> {
        let fm = FileManager.default
        let libexecDir = "/var/jb/usr/libexec"
        let targetBinPath = "\(libexecDir)/ep1cd"
        let plistPath = "/var/jb/Library/LaunchDaemons/com.blshu.ep1cd.plist"
        
        // 1. 앱 번들 내 ep1cd 경로 확인
        guard let bundleBinPath = Bundle.main.path(forResource: "ep1cd", ofType: nil) else {
            return .failure(NSError(domain: "ep1cpwn", code: 1, userInfo: [NSLocalizedDescriptionKey: "번들에서 ep1cd를 찾을 수 없음"]))
        }
        
        // 2. /var/jb/usr/libexec 생성 및 바이너리 복사 (기존 파일 덮어쓰기)
        do {
            try fm.createDirectory(atPath: libexecDir, withIntermediateDirectories: true)
            if fm.fileExists(atPath: targetBinPath) {
                try fm.removeItem(atPath: targetBinPath)
            }
            try fm.copyItem(atPath: bundleBinPath, toPath: targetBinPath)
        } catch {
            return .failure(NSError(domain: "ep1cpwn", code: 2, userInfo: [NSLocalizedDescriptionKey: "바이너리 복사 실패: \(error.localizedDescription)"]))
        }
        
        // 3. 바이너리 소유권(root:wheel = 0:0) 및 실행 권한(0755) 부여
        if chown(targetBinPath, 0, 0) != 0 || chmod(targetBinPath, 0o755) != 0 {
            return .failure(NSError(domain: "ep1cpwn", code: 3, userInfo: [NSLocalizedDescriptionKey: "바이너리 권한 설정 실패 (errno: \(errno))"]))
        }
        
        // 3.5. ElleKit 및 TestTweak 배포 (libellekit은 번들에 있을 때만 복사)
        let usrLibDir = "/var/jb/usr/lib"
        let tweakInjectDir = "\(usrLibDir)/TweakInject"
        let targetElleKit = "\(usrLibDir)/libellekit.dylib"
        let targetTweak = "\(tweakInjectDir)/TestTweak.dylib"
        
        do {
            try fm.createDirectory(atPath: usrLibDir, withIntermediateDirectories: true)
            try fm.createDirectory(atPath: tweakInjectDir, withIntermediateDirectories: true)
            
            if let bundleElleKitB64 = Bundle.main.path(forResource: "ellekit", ofType: "b64"),
               let b64String = try? String(contentsOfFile: bundleElleKitB64, encoding: .utf8),
               let dylibData = Data(base64Encoded: b64String, options: .ignoreUnknownCharacters) {
                if fm.fileExists(atPath: targetElleKit) { try fm.removeItem(atPath: targetElleKit) }
                try dylibData.write(to: URL(fileURLWithPath: targetElleKit))
                _ = chown(targetElleKit, 0, 0)
                _ = chmod(targetElleKit, 0o755)
            }
            
            if let bundleTweak = Bundle.main.path(forResource: "TestTweak", ofType: "dylib") {
                if fm.fileExists(atPath: targetTweak) { try fm.removeItem(atPath: targetTweak) }
                try fm.copyItem(atPath: bundleTweak, toPath: targetTweak)
                _ = chown(targetTweak, 0, 0)
                _ = chmod(targetTweak, 0o755)
            }
        } catch {
            return .failure(NSError(domain: "ep1cpwn", code: 7, userInfo: [NSLocalizedDescriptionKey: "dylib 복사 실패: \(error.localizedDescription)"]))
        }
        
        // 4. LaunchDaemon .plist 생성 및 권한(0644) 설정
        guard setupLaunchDaemon() else {
            return .failure(NSError(domain: "ep1cpwn", code: 4, userInfo: [NSLocalizedDescriptionKey: ".plist 생성 실패"]))
        }
        
        // 5. launchd XPC 루틴으로 데몬 직접 등록
        let xpcStatus = loadLaunchDaemonViaXPC(plistPath, true)
        
        if xpcStatus == 0 {
            return .success("ep1cd 데몬 및 트윅 배포 성공!")
        } else {
            return .failure(NSError(domain: "ep1cpwn", code: 5, userInfo: [NSLocalizedDescriptionKey: "launchd XPC 등록 실패 (에러 코드: \(xpcStatus))"]))
        }
    }
    
    private static func setupLaunchDaemon() -> Bool {
        let fm = FileManager.default
        let daemonDir = "/var/jb/Library/LaunchDaemons"
        let tmpDir = "/var/jb/tmp"
        let plistPath = "\(daemonDir)/com.blshu.ep1cd.plist"
        
        do {
            try fm.createDirectory(atPath: daemonDir, withIntermediateDirectories: true)
            try fm.createDirectory(atPath: tmpDir, withIntermediateDirectories: true)
        } catch {
            print("디렉터리 생성 실패: \(error)")
            return false
        }
        
        let plistDict: [String: Any] = [
            "Label": "com.blshu.ep1cd",
            "ProgramArguments": ["/var/jb/usr/libexec/ep1cd"],
            "RunAtLoad": true,
            "KeepAlive": false,
            "UserName": "root",
            "StandardOutPath": "/var/jb/tmp/ep1cd.log",
            "StandardErrorPath": "/var/jb/tmp/ep1cd.err"
        ]
        
        do {
            let data = try PropertyListSerialization.data(fromPropertyList: plistDict, format: .xml, options: 0)
            try data.write(to: URL(fileURLWithPath: plistPath))
        } catch {
            print(".plist 저장 실패: \(error)")
            return false
        }
        
        if chown(plistPath, 0, 0) != 0 || chmod(plistPath, 0o644) != 0 {
            print("권한 설정 실패 (errno: \(errno))")
            return false
        }
        
        return true
    }
}
