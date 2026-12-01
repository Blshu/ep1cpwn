import Foundation

// StandardOutPath(/var/jb/tmp/ep1cd.log)로 출력됨
print("[ep1cd] 데몬 시작됨! (UID: \(getuid()), PID: \(getpid()))")

// 생존 확인용 더미 파일 생성
let markerPath = "/var/jb/tmp/ep1cd_alive.txt"
let content = "ep1cd is running as root at \(Date())\n"
try? content.write(toFile: markerPath, atomically: true, encoding: .utf8)

// 바로 종료되지 않고 백그라운드 데몬처럼 대기 (테스트용)
RunLoop.main.run()
