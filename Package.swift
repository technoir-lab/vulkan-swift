// swift-tools-version: 6.3

import Foundation
import PackageDescription

// Binary targets resolve either to the locally staged XCFrameworks or to the
// released binary URLs below. Local mode is activated ONLY by
// VULKAN_SWIFT_ARTIFACTS (the Makefile exports it as "Artifacts"): the value
// is used directly as a package-root-relative path, so it must point inside
// the package — absolute/outside-package paths are not supported. Unset,
// empty, or "off" selects the remote URLs and checksums.
func localArtifactsDirectory() -> String? {
    guard let env = ProcessInfo.processInfo.environment["VULKAN_SWIFT_ARTIFACTS"],
        !env.isEmpty, env != "off"
    else { return nil }
    var dir = env
    while dir.hasSuffix("/") { dir.removeLast() }
    return dir
}

let artifactsDirectory = localArtifactsDirectory()

// SwiftPM package version, kept in sync with the release git tag by
// Scripts/release.sh. sdkVersion mirrors the SDK version from the central
// configuration so both values appear exactly once per binary URL.
let packageVersion = "1.1.0"
let sdkVersion = "1.4.370.0"
let repository = "https://github.com/technoir-lab/vulkan-swift"

func binaryTarget(
    name: String,
    localPath: String,
    checksum: String
) -> Target {
    let url = "\(repository)/releases/download/\(packageVersion)/\(name)-\(sdkVersion).zip"
    if let dir = artifactsDirectory {
        return .binaryTarget(name: name, path: "\(dir)/\(localPath)")
    }
    return .binaryTarget(name: name, url: url, checksum: checksum)
}

let package = Package(
    name: "vulkan-swift",
    platforms: [
        .macOS("26.0"),
        .iOS("26.0"),
    ],
    products: [
        .library(
            name: "VulkanDriver",
            type: .static,
            targets: ["VulkanDriver"]
        ),
        .library(
            name: "VulkanValidation",
            type: .static,
            targets: ["VulkanValidation"]
        ),
    ],
    targets: [
        binaryTarget(
            name: "VulkanLoaderMacOS",
            localPath: "VulkanLoader-macos.xcframework",
            checksum: "435ec50301e9129e51edd3903673c9a01509821de240c0eee34b99f151e7cb97"
        ),
        binaryTarget(
            name: "VulkanLoaderIOS",
            localPath: "VulkanLoader-ios.xcframework",
            checksum: "2ba2e1848201f9d18e2a2f35f88e2b5e72e2ceb2e46453d13b6af5e1d0d3b93e"
        ),
        binaryTarget(
            name: "KosmicKrisp",
            localPath: "KosmicKrisp.xcframework",
            checksum: "53e73b019365d70d83e980b1ed9febff2a7e61af9a6d868bb1ea775ad9bf10ef"
        ),
        binaryTarget(
            name: "MoltenVK",
            localPath: "MoltenVK.xcframework",
            checksum: "ace826aa9f4b46e0fa18d0bdcb9e42cece8e55115733a3487988be3d9cd64b82"
        ),
        binaryTarget(
            name: "VulkanValidationIOS",
            localPath: "VulkanValidation-ios.xcframework",
            checksum: "a45e912534826698fd22c81ffacb96ecc9353bc30b5af081841a569153c29ee5"
        ),
        binaryTarget(
            name: "VulkanValidationMacOS",
            localPath: "VulkanValidation-macos.xcframework",
            checksum: "1ffd5e51be93c4c3474e9631932a0ac41e11c46d89498f3f3b8826e3976e8df4"
        ),
        .target(
            name: "VulkanDriverMacOSResources",
            sources: ["Empty.swift"],
            resources: [.copy("vulkan")]
        ),
        .target(
            name: "VulkanDriverIOSResources",
            sources: ["Empty.swift"],
            resources: [.copy("vulkan")]
        ),
        .target(
            name: "VulkanValidationMacOSResources",
            sources: ["Empty.swift"],
            resources: [.copy("vulkan")]
        ),
        .target(
            name: "VulkanValidationIOSResources",
            sources: ["Empty.swift"],
            resources: [.copy("vulkan")]
        ),
        .target(
            name: "VulkanDriver",
            dependencies: [
                .target(
                    name: "VulkanLoaderMacOS",
                    condition: .when(platforms: [.macOS])
                ),
                .target(
                    name: "KosmicKrisp",
                    condition: .when(platforms: [.macOS])
                ),
                .target(
                    name: "VulkanDriverMacOSResources",
                    condition: .when(platforms: [.macOS])
                ),
                .target(
                    name: "VulkanLoaderIOS",
                    condition: .when(platforms: [.iOS])
                ),
                .target(
                    name: "MoltenVK",
                    condition: .when(platforms: [.iOS])
                ),
                .target(
                    name: "VulkanDriverIOSResources",
                    condition: .when(platforms: [.iOS])
                ),
            ],
            sources: ["Empty.swift"]
        ),
        .target(
            name: "VulkanValidation",
            dependencies: [
                .target(
                    name: "VulkanValidationMacOS",
                    condition: .when(platforms: [.macOS])
                ),
                .target(
                    name: "VulkanValidationMacOSResources",
                    condition: .when(platforms: [.macOS])
                ),
                .target(
                    name: "VulkanValidationIOS",
                    condition: .when(platforms: [.iOS])
                ),
                .target(
                    name: "VulkanValidationIOSResources",
                    condition: .when(platforms: [.iOS])
                ),
            ],
            sources: ["Empty.swift"]
        ),
        .testTarget(
            name: "ContractTests",
            dependencies: []
        ),
    ]
)
