//
//  OmniMacrosTests.swift
//  OmniMacros
//
//  Created by 赵家辉 on 2026/4/9.
//

import Testing
@testable import OmniMacros

@URLQueryItemArrayConvertible
struct Foo{
	@URLQueryItemArrayConvertible
	struct Bar{

	}
}

@Suite
struct OmniMacroTests{
	@Test func test() async throws {

	}
}
