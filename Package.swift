// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "Cadence",
    platforms: [.macOS(.v14)],
    products: [
        .executable(name: "Cadence", targets: ["Cadence"])
    ],
    targets: [
        .executableTarget(
            name: "Cadence",
            path: "Sources/Cadence",
            exclude: ["Resources/Info.plist", "Resources/AppIcon.icns", "Resources/logo-mark.png"],
            linkerSettings: [
                .linkedFramework("AppKit"),
                .linkedFramework("SwiftUI"),
                .linkedFramework("UserNotifications"),
                .linkedFramework("ServiceManagement")
            ]
        )
    ]
)
