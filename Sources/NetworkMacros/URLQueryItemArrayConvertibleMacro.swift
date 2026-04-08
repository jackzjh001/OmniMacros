//
//  URLQueryItemArrayConvertibleMacro.swift
//  OmniMacros
//
//  Created by 赵家辉 on 2026/4/9.
//

import Foundation
@attached(extension, conformances: URLQueryItemArrayConvertible, names: named(toQueryItems))
public macro URLQueryItemArrayConvertible() = #externalMacro(
	module: "URLQueryItemArrayConvertibleMacro",
	type: "URLQueryItemArrayConvertibleMacro"
)

public protocol URLQueryItemArrayConvertible{
	var toQueryItems: [URLQueryItem] { get }
}

public typealias URLQueryItem = Foundation.URLQueryItem
