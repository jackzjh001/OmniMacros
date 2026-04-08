// swift-tools-version: 6.3
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription
import CompilerPluginSupport

let package = Package(
    name: "OmniMacros",
	platforms: [.macOS(.v13), .iOS(.v13), .tvOS(.v13), .watchOS(.v6), .macCatalyst(.v13)],
	products: [
		.library(name: "OmniMacros", targets: ["OmniMacros"]),
	],
	dependencies: [
		.package(url: "https://github.com/swiftlang/swift-syntax.git", from: "603.0.0"),
	],
	targets: [
		.testTarget(
			name: "OmniMacrosTests",
			dependencies: [
				"OmniMacros",
			]
		),
		.target(
			name: "OmniMacros",
			dependencies: [
				"NetworkMacros",
			]
		),
		.target(
			name: "NetworkMacros",
			dependencies: [
				"URLQueryItemArrayConvertibleMacro",
			]
		),
		.macro(
			name: "URLQueryItemArrayConvertibleMacro",
			dependencies: [
				.product(name: "SwiftSyntaxMacros", package: "swift-syntax"),
				.product(name: "SwiftCompilerPlugin", package: "swift-syntax"),
			]
		),
	],
    swiftLanguageModes: [.v6]
)
